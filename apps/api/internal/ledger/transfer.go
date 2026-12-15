package ledger

import (
	"bytes"
	"context"
	"fmt"
	"slices"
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
		if !acct.IsBudgeted {
			return TransferResult{}, ErrEnvelopeNotAllowed
		}
		from, err := envelopeFor(ctx, q, userID, acct, &in.FromEnvelopeID)
		if err != nil {
			return TransferResult{}, err
		}
		to, err := envelopeFor(ctx, q, userID, acct, &in.ToEnvelopeID)
		if err != nil {
			return TransferResult{}, err
		}
		j, err := insertJournal(ctx, q, userID, demo, "ENVELOPE_TRANSFER", in.OccurredAt, in.Note)
		if err != nil {
			return TransferResult{}, err
		}
		out, fromBal, err := post(ctx, q, j, acct, from, -in.AmountMinor)
		if err != nil {
			return TransferResult{}, err
		}
		inn, toBal, err := post(ctx, q, j, acct, to, in.AmountMinor)
		if err != nil {
			return TransferResult{}, err
		}
		res := TransferResult{
			Journal:  Journal{ID: j.ID, Type: j.Type, OccurredAt: j.OccurredAt, Note: j.Note, Postings: []Posting{out, inn}},
			Accounts: []AccountBalance{{ID: acct.ID, BalanceMinor: acct.BalanceMinor}},
			Cells: []CellBalance{
				{AccountID: acct.ID, EnvelopeID: *from, BalanceMinor: *fromBal},
				{AccountID: acct.ID, EnvelopeID: *to, BalanceMinor: *toBal},
			},
			Warnings: []string{},
		}
		if *fromBal < 0 {
			res.Warnings = append(res.Warnings, WarningCellOverspent)
		}
		return res, nil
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
}

// AccountTransfer moves money between two accounts of the same currency.
func (s *Service) AccountTransfer(ctx context.Context, userID uuid.UUID, key idempotency.Key, in AccountTransferInput) (TransferResult, error) {
	res, err := idempotency.Run(ctx, s.pool, userID, key, func(q *store.Queries) (TransferResult, error) {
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
		from, to := accts[0], accts[1]
		if from.Currency != to.Currency {
			return TransferResult{}, ErrCurrencyMismatch
		}
		fromEnv, err := envelopeFor(ctx, q, userID, from, in.FromEnvelopeID)
		if err != nil {
			return TransferResult{}, err
		}
		toEnv := fromEnv
		if in.ToEnvelopeID != nil || !from.IsBudgeted || !to.IsBudgeted {
			if toEnv, err = envelopeFor(ctx, q, userID, to, in.ToEnvelopeID); err != nil {
				return TransferResult{}, err
			}
		}
		j, err := insertJournal(ctx, q, userID, demo, "ACCOUNT_TRANSFER", in.OccurredAt, in.Note)
		if err != nil {
			return TransferResult{}, err
		}
		out, fromCell, err := post(ctx, q, j, from, fromEnv, -in.AmountMinor)
		if err != nil {
			return TransferResult{}, err
		}
		inn, toCell, err := post(ctx, q, j, to, toEnv, in.AmountMinor)
		if err != nil {
			return TransferResult{}, err
		}
		fromBal, err := addBalance(ctx, q, userID, from.ID, -in.AmountMinor)
		if err != nil {
			return TransferResult{}, err
		}
		toBal, err := addBalance(ctx, q, userID, to.ID, in.AmountMinor)
		if err != nil {
			return TransferResult{}, err
		}
		res := TransferResult{
			Journal:  Journal{ID: j.ID, Type: j.Type, OccurredAt: j.OccurredAt, Note: j.Note, Postings: []Posting{out, inn}},
			Accounts: []AccountBalance{{ID: from.ID, BalanceMinor: fromBal}, {ID: to.ID, BalanceMinor: toBal}},
			Warnings: []string{},
		}
		slices.SortFunc(res.Accounts, func(a, b AccountBalance) int { return bytes.Compare(a.ID[:], b.ID[:]) })
		if fromCell != nil {
			res.Cells = append(res.Cells, CellBalance{AccountID: from.ID, EnvelopeID: *fromEnv, BalanceMinor: *fromCell})
			if *fromCell < 0 {
				res.Warnings = append(res.Warnings, WarningCellOverspent)
			}
		}
		if toCell != nil {
			res.Cells = append(res.Cells, CellBalance{AccountID: to.ID, EnvelopeID: *toEnv, BalanceMinor: *toCell})
		}
		return res, nil
	})
	if err != nil {
		return TransferResult{}, fmt.Errorf("ledger: account transfer: %w", err)
	}
	return res, nil
}
