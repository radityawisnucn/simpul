package ledger

import (
	"bytes"
	"context"
	"errors"
	"fmt"
	"slices"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// DemoJournalLimit is BR-41 for demo users.
const DemoJournalLimit = 500

// begin locks a demo user's row before any account row (ADR-0006), so the journal limit holds under
// concurrent requests. Other users take no user lock.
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

func insertJournal(ctx context.Context, q *store.Queries, demo bool, arg store.InsertJournalParams) (store.JournalEntry, error) {
	if demo {
		n, err := q.CountJournals(ctx, arg.UserID)
		if err != nil {
			return store.JournalEntry{}, fmt.Errorf("count journals: %w", err)
		}
		if n >= DemoJournalLimit {
			return store.JournalEntry{}, ErrLimitReached
		}
	}
	j, err := q.InsertJournal(ctx, arg)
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

// line is one posting to write: a locked account, a cell of it (nil on a tracking account) and a
// signed amount.
type line struct {
	acct       store.Account
	envelopeID *uuid.UUID
	amount     int64
}

// draft is an inserted journal and the lines it still has to post.
type draft struct {
	journal store.JournalEntry
	lines   []line
}

// write posts the lines of every draft and then moves each account once by its net amount, so that a
// correction is judged on where it ends and not on the reversal halfway (BR-03, BR-07). The result
// describes the last draft: accounts in ascending id order, cells in posting order.
func write(ctx context.Context, q *store.Queries, userID uuid.UUID, drafts ...draft) (TransferResult, error) {
	type cellKey struct{ account, envelope uuid.UUID }
	res := TransferResult{Warnings: []string{}}
	var accounts []store.Account
	delta := map[uuid.UUID]int64{}
	cellAt := map[cellKey]int{} // index in res.Cells, cellNet and taken
	var cellNet []int64
	var taken []bool // the described journal takes money from the cell
	for n, d := range drafts {
		described := n == len(drafts)-1
		postings := make([]Posting, len(d.lines))
		for i, l := range d.lines {
			p, cell, err := post(ctx, q, d.journal, l.acct, l.envelopeID, l.amount)
			if err != nil {
				return TransferResult{}, err
			}
			postings[i] = p
			if _, seen := delta[l.acct.ID]; !seen {
				accounts = append(accounts, l.acct)
			}
			delta[l.acct.ID] += l.amount
			if cell == nil {
				continue
			}
			k := cellKey{l.acct.ID, *l.envelopeID}
			at, seen := cellAt[k]
			if !seen {
				at = len(res.Cells)
				cellAt[k] = at
				res.Cells = append(res.Cells, CellBalance{AccountID: k.account, EnvelopeID: k.envelope})
				cellNet, taken = append(cellNet, 0), append(taken, false)
			}
			res.Cells[at].BalanceMinor = *cell
			cellNet[at] += l.amount
			taken[at] = taken[at] || (described && l.amount < 0)
		}
		if described {
			j := d.journal
			res.Journal = Journal{ID: j.ID, Type: j.Type, OccurredAt: j.OccurredAt, Note: j.Note, Postings: postings}
		}
	}
	slices.SortFunc(accounts, func(a, b store.Account) int { return bytes.Compare(a.ID[:], b.ID[:]) })
	for _, a := range accounts {
		balance := a.BalanceMinor
		if delta[a.ID] != 0 {
			var err error
			if balance, err = addBalance(ctx, q, userID, a.ID, delta[a.ID]); err != nil {
				return TransferResult{}, err
			}
		}
		res.Accounts = append(res.Accounts, AccountBalance{ID: a.ID, BalanceMinor: balance})
	}
	for at, c := range res.Cells {
		if c.BalanceMinor < 0 && (cellNet[at] < 0 || taken[at]) {
			res.Warnings = []string{WarningCellOverspent}
		}
	}
	return res, nil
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
