package ledger

import (
	"context"
	"fmt"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// OpenBalance posts the opening balance of an account that was just created and returns its new
// balance (BR-04): Free Funds on a budgeted account, no envelope on a tracking one. The caller's
// transaction holds the user lock when demo is true and owns the new row, so no account lock is needed.
func OpenBalance(ctx context.Context, q *store.Queries, userID uuid.UUID, demo bool, a store.Account, amount int64, at time.Time) (int64, error) {
	j, err := insertJournal(ctx, q, demo, store.InsertJournalParams{UserID: userID, Type: "OPENING_BALANCE", OccurredAt: at})
	if err != nil {
		return 0, err
	}
	envelopeID, err := envelopeFor(ctx, q, userID, a, nil)
	if err != nil {
		return 0, err
	}
	if _, _, err := post(ctx, q, j, a, envelopeID, amount); err != nil {
		return 0, err
	}
	return addBalance(ctx, q, userID, a.ID, amount)
}

// MoveToPocket moves a Wallet's balance and every non-zero cell into a new Pocket in one
// ACCOUNT_TRANSFER journal (ADR-0020, INV-9), and returns the Pocket's balance. It writes nothing
// when the Wallet holds nothing, as it does while it has active Pockets. The caller holds the Wallet's
// lock.
func MoveToPocket(ctx context.Context, q *store.Queries, userID uuid.UUID, demo bool, wallet, pocket store.Account, at time.Time) (int64, error) {
	cells, err := q.ListNonZeroCells(ctx, store.ListNonZeroCellsParams{UserID: userID, AccountID: wallet.ID})
	if err != nil {
		return 0, fmt.Errorf("list cells: %w", err)
	}
	if wallet.BalanceMinor == 0 && len(cells) == 0 {
		return pocket.BalanceMinor, nil
	}
	// Nobody recorded this move, so it is no streak day (BR-50).
	source := "SYSTEM"
	j, err := insertJournal(ctx, q, demo, store.InsertJournalParams{UserID: userID, Type: "ACCOUNT_TRANSFER", OccurredAt: at, Source: &source})
	if err != nil {
		return 0, err
	}
	// A tracking Wallet has no cells, so its whole balance moves as one envelope-less pair.
	lines := []store.ListNonZeroCellsRow{{BalanceMinor: wallet.BalanceMinor}}
	if wallet.IsBudgeted {
		lines = cells
	}
	for _, l := range lines {
		envelopeID := &l.EnvelopeID
		if !wallet.IsBudgeted {
			envelopeID = nil
		}
		for _, side := range []struct {
			acct   store.Account
			amount int64
		}{{wallet, -l.BalanceMinor}, {pocket, l.BalanceMinor}} {
			if _, _, err := post(ctx, q, j, side.acct, envelopeID, side.amount); err != nil {
				return 0, err
			}
		}
	}
	if wallet.BalanceMinor != 0 {
		if _, err := addBalance(ctx, q, userID, wallet.ID, -wallet.BalanceMinor); err != nil {
			return 0, err
		}
	}
	return addBalance(ctx, q, userID, pocket.ID, wallet.BalanceMinor)
}
