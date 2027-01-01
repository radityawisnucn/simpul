package ledger

import (
	"context"
	"fmt"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// EnvelopeTransferInput moves money between two envelopes of one budgeted account.
type EnvelopeTransferInput struct {
	AccountID, FromEnvelopeID, ToEnvelopeID uuid.UUID
	AmountMinor                             int64
	OccurredAt                              time.Time
	Note                                    *string
}

// TransferResult is stored as the idempotent response.
type TransferResult struct {
	Journal  Journal
	Accounts []AccountBalance // ascending account id
	Cells    []CellBalance    // posting order: source first
	Warnings []string
	// ReferenceRate is the rate the FX deviation was judged against; nil on other journals and when none is stored.
	ReferenceRate *string
}

// EnvelopeTransfer moves money from one cell of an account to another. The account balance does not change.
func (s *Service) EnvelopeTransfer(ctx context.Context, userID uuid.UUID, key idempotency.Key, in EnvelopeTransferInput) (TransferResult, error) {
	res, err := idempotency.Run(ctx, s.pool, userID, key, func(q *store.Queries) (TransferResult, error) {
		// Validated inside Run, so a stored key answers first: a replay must not fail on a moved clock.
		v, err := s.validate("TRANSFER", EntryInput{AmountMinor: in.AmountMinor, OccurredAt: in.OccurredAt, Note: in.Note})
		if err != nil {
			return TransferResult{}, err
		}
		in.Note = v.Note
		if in.FromEnvelopeID == in.ToEnvelopeID {
			return TransferResult{}, ErrSameSourceAndTarget
		}
		demo, err := begin(ctx, q, userID)
		if err != nil {
			return TransferResult{}, err
		}
		acct, err := lockLeaf(ctx, q, userID, in.AccountID)
		if err != nil {
			return TransferResult{}, err
		}
		lines, err := envelopeTransferLines(ctx, q, userID, acct, in)
		if err != nil {
			return TransferResult{}, err
		}
		j, err := insertJournal(ctx, q, demo, store.InsertJournalParams{UserID: userID, Type: "ENVELOPE_TRANSFER", OccurredAt: in.OccurredAt, Note: in.Note})
		if err != nil {
			return TransferResult{}, err
		}
		return write(ctx, q, userID, draft{j, lines})
	})
	if err != nil {
		return TransferResult{}, fmt.Errorf("ledger: envelope transfer: %w", err)
	}
	return res, nil
}

// AccountTransferInput moves money between two accounts of one currency. Without ToEnvelopeID the
// money keeps the source envelope when both accounts are budgeted (BR-14), else lands in Free Funds.
type AccountTransferInput struct {
	FromAccountID  uuid.UUID
	FromEnvelopeID *uuid.UUID
	ToAccountID    uuid.UUID
	ToEnvelopeID   *uuid.UUID
	AmountMinor    int64
	OccurredAt     time.Time
	Note           *string
	EnteredAt      *time.Time // set by the demo's sample data only (ADR-0038); nil is now
}

// AccountTransfer moves money between two accounts of the same currency.
func (s *Service) AccountTransfer(ctx context.Context, userID uuid.UUID, key idempotency.Key, in AccountTransferInput) (TransferResult, error) {
	res, err := idempotency.Run(ctx, s.pool, userID, key, func(q *store.Queries) (TransferResult, error) {
		return s.AccountTransferTx(ctx, q, userID, in)
	})
	if err != nil {
		return TransferResult{}, fmt.Errorf("ledger: account transfer: %w", err)
	}
	return res, nil
}

// AccountTransferTx is AccountTransfer inside the caller's transaction, which must roll back on any error and
// start with the idempotency key (idempotency.Run).
func (s *Service) AccountTransferTx(ctx context.Context, q *store.Queries, userID uuid.UUID, in AccountTransferInput) (TransferResult, error) {
	// Validated inside Run, so a stored key answers first: a replay must not fail on a moved clock.
	v, err := s.validate("TRANSFER", EntryInput{AmountMinor: in.AmountMinor, OccurredAt: in.OccurredAt, Note: in.Note})
	if err != nil {
		return TransferResult{}, err
	}
	in.Note = v.Note
	if in.FromAccountID == in.ToAccountID {
		return TransferResult{}, ErrSameSourceAndTarget
	}
	demo, err := begin(ctx, q, userID)
	if err != nil {
		return TransferResult{}, err
	}
	accts, err := lockLeaves(ctx, q, userID, in.FromAccountID, in.ToAccountID)
	if err != nil {
		return TransferResult{}, err
	}
	lines, err := accountTransferLines(ctx, q, userID, accts[0], accts[1], in)
	if err != nil {
		return TransferResult{}, err
	}
	j, err := insertJournal(ctx, q, demo, store.InsertJournalParams{UserID: userID, Type: "ACCOUNT_TRANSFER", OccurredAt: in.OccurredAt, Note: in.Note, CreatedAt: in.EnteredAt})
	if err != nil {
		return TransferResult{}, err
	}
	return write(ctx, q, userID, draft{j, lines})
}

// envelopeTransferLines takes from the source cell first (BR-04).
func envelopeTransferLines(ctx context.Context, q *store.Queries, userID uuid.UUID, acct store.Account, in EnvelopeTransferInput) ([]line, error) {
	if !acct.IsBudgeted {
		return nil, ErrEnvelopeNotAllowed
	}
	from, err := envelopeFor(ctx, q, userID, acct, &in.FromEnvelopeID)
	if err != nil {
		return nil, err
	}
	to, err := envelopeFor(ctx, q, userID, acct, &in.ToEnvelopeID)
	if err != nil {
		return nil, err
	}
	return []line{{acct, from, -in.AmountMinor}, {acct, to, in.AmountMinor}}, nil
}

// accountTransferLines takes from the source account first and picks the envelopes (BR-14).
func accountTransferLines(ctx context.Context, q *store.Queries, userID uuid.UUID, from, to store.Account, in AccountTransferInput) ([]line, error) {
	if from.Currency != to.Currency {
		return nil, ErrCurrencyMismatch
	}
	fromEnv, err := envelopeFor(ctx, q, userID, from, in.FromEnvelopeID)
	if err != nil {
		return nil, err
	}
	toEnv := fromEnv
	if in.ToEnvelopeID != nil || !from.IsBudgeted || !to.IsBudgeted {
		if toEnv, err = envelopeFor(ctx, q, userID, to, in.ToEnvelopeID); err != nil {
			return nil, err
		}
	}
	return []line{{from, fromEnv, -in.AmountMinor}, {to, toEnv, in.AmountMinor}}, nil
}
