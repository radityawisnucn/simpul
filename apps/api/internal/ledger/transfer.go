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
}

// EnvelopeTransfer moves money from one cell of an account to another. The account balance does not change.
func (s *Service) EnvelopeTransfer(ctx context.Context, userID uuid.UUID, key idempotency.Key, in EnvelopeTransferInput) (TransferResult, error) {
	v, err := s.validate("TRANSFER", EntryInput{AmountMinor: in.AmountMinor, OccurredAt: in.OccurredAt, Note: in.Note})
	if err != nil {
		return TransferResult{}, err
	}
	in.Note = v.Note
	if in.FromEnvelopeID == in.ToEnvelopeID {
		return TransferResult{}, fmt.Errorf("ledger: envelope transfer: %w", ErrSameSourceAndTarget)
	}
	res, err := idempotency.Run(ctx, s.pool, userID, key, func(q *store.Queries) (TransferResult, error) {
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
