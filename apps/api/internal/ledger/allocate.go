package ledger

import (
	"context"
	"fmt"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

type AllocationLine struct {
	EnvelopeID  uuid.UUID
	AmountMinor int64
}

// Allocate moves money from Free Funds into envelopes on one account in a single ALLOCATION journal
// (BR-04): one negative Free Funds posting for the total and one positive posting per line. The
// account balance does not change. The caller's transaction holds the account's lock (or owns the
// row) and holds the user lock when demo is true (insertJournal's demo count relies on it), as for
// OpenBalance; this helper opens no transaction. The caller must roll back on any error:
// ErrInsufficientFunds is found after the journal and the Free Funds posting are written.
// Free Funds may not go below zero here, although BR-03 lets a cell go negative in general.
func Allocate(ctx context.Context, q *store.Queries, userID uuid.UUID, demo bool, a store.Account, lines []AllocationLine, at time.Time) error {
	if len(lines) == 0 {
		return nil
	}
	if a.IsArchived {
		return ErrArchived
	}
	ff, err := q.GetFreeFundsID(ctx, userID)
	if err != nil {
		return fmt.Errorf("get free funds: %w", err)
	}
	seen := make(map[uuid.UUID]bool, len(lines))
	for _, l := range lines {
		if l.AmountMinor < 1 || l.AmountMinor > MaxAmountMinor || l.EnvelopeID == ff || seen[l.EnvelopeID] {
			return ErrInvalidAllocation
		}
		seen[l.EnvelopeID] = true
	}
	has, err := q.AccountHasActivePockets(ctx, store.AccountHasActivePocketsParams{UserID: userID, ParentAccountID: &a.ID})
	if err != nil {
		return fmt.Errorf("check pockets: %w", err)
	}
	if has {
		return ErrAccountHasPockets
	}
	var total int64
	for i := range lines {
		if _, err := envelopeFor(ctx, q, userID, a, &lines[i].EnvelopeID); err != nil {
			return err
		}
		// Cannot overflow: every line passed envelopeFor, so the lines are distinct live Budgets (at most 30 per user).
		total += lines[i].AmountMinor
	}
	j, err := insertJournal(ctx, q, demo, store.InsertJournalParams{UserID: userID, Type: "ALLOCATION", OccurredAt: at})
	if err != nil {
		return err
	}
	_, cell, err := post(ctx, q, j, a, &ff, -total)
	if err != nil {
		return err
	}
	if cell != nil && *cell < 0 {
		return ErrInsufficientFunds
	}
	for i := range lines {
		if _, _, err := post(ctx, q, j, a, &lines[i].EnvelopeID, lines[i].AmountMinor); err != nil {
			return err
		}
	}
	return nil
}
