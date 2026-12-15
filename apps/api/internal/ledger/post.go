package ledger

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// DemoJournalLimit is BR-41 for demo users.
const DemoJournalLimit = 500

// begin locks a demo user's row, which has to come before any account row (ADR-0006), so that the
// journal limit holds under concurrent requests. Other users take no user lock: their journals
// only contend on their accounts.
func begin(ctx context.Context, q *store.Queries, userID uuid.UUID) (demo bool, err error) {
	u, err := q.GetUserByID(ctx, userID)
	if err != nil {
		return false, fmt.Errorf("get user: %w", err)
	}
	if u.IsDemo {
		if err := q.LockUserForAccountLimit(ctx, userID); err != nil {
			return false, fmt.Errorf("lock user: %w", err)
		}
	}
	return u.IsDemo, nil
}

func insertJournal(ctx context.Context, q *store.Queries, userID uuid.UUID, demo bool, typ string, at time.Time, note *string) (store.JournalEntry, error) {
	if demo {
		n, err := q.CountJournals(ctx, userID)
		if err != nil {
			return store.JournalEntry{}, fmt.Errorf("count journals: %w", err)
		}
		if n >= DemoJournalLimit {
			return store.JournalEntry{}, ErrLimitReached
		}
	}
	j, err := q.InsertJournal(ctx, store.InsertJournalParams{UserID: userID, Type: typ, OccurredAt: at, Note: note})
	if err != nil {
		return store.JournalEntry{}, fmt.Errorf("insert journal: %w", err)
	}
	return j, nil
}

// post records one posting and moves its cell. The account balance moves separately (addBalance),
// once per account, so a journal that touches several cells of one account stays one balance update.
// The returned cell balance is nil for a tracking account.
func post(ctx context.Context, q *store.Queries, j store.JournalEntry, a store.Account, envelopeID *uuid.UUID, amount int64) (Posting, *int64, error) {
	_, err := q.InsertPosting(ctx, store.InsertPostingParams{
		JournalID: j.ID, UserID: j.UserID, AccountID: a.ID, EnvelopeID: envelopeID,
		AmountMinor: amount, Currency: a.Currency, OccurredAt: j.OccurredAt,
	})
	if err != nil {
		return Posting{}, nil, fmt.Errorf("insert posting: %w", err)
	}
	p := Posting{AccountID: a.ID, EnvelopeID: envelopeID, AmountMinor: amount, Currency: a.Currency}
	if envelopeID == nil {
		return p, nil, nil
	}
	b, err := q.AddCellBalance(ctx, store.AddCellBalanceParams{AccountID: a.ID, EnvelopeID: *envelopeID, UserID: j.UserID, Delta: amount})
	if err != nil {
		return Posting{}, nil, fmt.Errorf("add cell balance: %w", err)
	}
	return p, &b, nil
}

// addBalance moves an account balance and refuses to take it below zero (BR-03, INV-3).
func addBalance(ctx context.Context, q *store.Queries, userID, accountID uuid.UUID, delta int64) (int64, error) {
	b, err := q.AddAccountBalance(ctx, store.AddAccountBalanceParams{ID: accountID, UserID: userID, Delta: delta})
	if errors.Is(err, pgx.ErrNoRows) {
		return 0, ErrInsufficientFunds
	}
	if err != nil {
		return 0, fmt.Errorf("add account balance: %w", err)
	}
	return b, nil
}
