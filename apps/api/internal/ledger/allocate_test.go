package ledger_test

import (
	"context"
	"errors"
	"testing"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// allocate runs Allocate the way a caller does: inside one transaction, on a locked account.
func allocate(t *testing.T, pool *pgxpool.Pool, user, account uuid.UUID, lines ...ledger.AllocationLine) error {
	t.Helper()
	return platform.WithTx(context.Background(), pool, func(q *store.Queries) error {
		demo := mustScan[bool](t, pool, `SELECT is_demo FROM users WHERE id = $1`, user)
		rows, err := q.LockAccountsByID(context.Background(), store.LockAccountsByIDParams{UserID: user, Ids: []uuid.UUID{account}})
		if err != nil || len(rows) != 1 {
			t.Fatalf("lock account: %v", err)
		}
		return ledger.Allocate(context.Background(), q, user, demo, rows[0], lines, now)
	})
}

func line(envelope uuid.UUID, amount int64) ledger.AllocationLine {
	return ledger.AllocationLine{EnvelopeID: envelope, AmountMinor: amount}
}

func fundedAccount(t *testing.T, svc *ledger.Service, pool *pgxpool.Pool, user uuid.UUID, amount int64) uuid.UUID {
	t.Helper()
	acc := newAccount(t, pool, user, true)
	if _, err := svc.Income(context.Background(), user, noKey, entry(acc, amount)); err != nil {
		t.Fatal(err)
	}
	return acc
}

func TestAllocate_MovesFreeFundsIntoEnvelopesInOneJournal(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 1_000_000)
	food, savings, ff := newEnvelope(t, pool, user), newEnvelope(t, pool, user), freeFunds(t, pool, user)

	if err := allocate(t, pool, user, acc, line(food, 300_000), line(savings, 200_000)); err != nil {
		t.Fatal(err)
	}

	if cell(t, pool, acc, ff) != 500_000 || cell(t, pool, acc, food) != 300_000 || cell(t, pool, acc, savings) != 200_000 {
		t.Error("cells do not match")
	}
	if balance(t, pool, acc) != 1_000_000 {
		t.Errorf("balance = %d, want unchanged", balance(t, pool, acc))
	}
	var typ string
	var n int
	var sum int64
	if err := pool.QueryRow(context.Background(), `SELECT j.type, count(p.id), sum(p.amount_minor)::bigint FROM journal_entries j
		JOIN postings p ON p.journal_id = j.id WHERE j.user_id = $1 AND j.type = 'ALLOCATION' GROUP BY j.id, j.type`, user).Scan(&typ, &n, &sum); err != nil {
		t.Fatal(err)
	}
	if n != 3 || sum != 0 {
		t.Errorf("journal has %d postings summing to %d, want 3 and 0", n, sum)
	}
	wantClean(t, pool)
}

func TestAllocate_RefusesToOverdrawFreeFunds(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 1_000_000)
	food := newEnvelope(t, pool, user)
	before := journals(t, pool, user)

	err := allocate(t, pool, user, acc, line(food, 1_000_001))

	if !errors.Is(err, ledger.ErrInsufficientFunds) {
		t.Fatalf("err = %v, want ErrInsufficientFunds", err)
	}
	if journals(t, pool, user) != before || cell(t, pool, acc, food) != 0 || cell(t, pool, acc, freeFunds(t, pool, user)) != 1_000_000 {
		t.Error("a refused allocation wrote something")
	}
	wantClean(t, pool)
}

func TestAllocate_RefusesBadInput(t *testing.T) {
	svc, pool := setup(t)
	user, other := newUser(t, pool, false), newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 1_000_000)
	tracking := newAccount(t, pool, user, false)
	wallet := newAccount(t, pool, user, true)
	newPocket(t, pool, user, wallet)
	food, archived, foreign, ff := newEnvelope(t, pool, user), newEnvelope(t, pool, user), newEnvelope(t, pool, other), freeFunds(t, pool, user)
	mustExec(t, pool, `UPDATE envelopes SET is_archived = true WHERE id = $1`, archived)

	tests := []struct {
		name    string
		account uuid.UUID
		lines   []ledger.AllocationLine
		want    error
	}{
		{"archived envelope", acc, []ledger.AllocationLine{line(archived, 1)}, ledger.ErrArchived},
		{"foreign envelope", acc, []ledger.AllocationLine{line(foreign, 1)}, ledger.ErrNotFound},
		{"unknown envelope", acc, []ledger.AllocationLine{line(uuid.New(), 1)}, ledger.ErrNotFound},
		{"tracking account", tracking, []ledger.AllocationLine{line(food, 1)}, ledger.ErrEnvelopeNotAllowed},
		{"wallet with pockets", wallet, []ledger.AllocationLine{line(food, 1)}, ledger.ErrAccountHasPockets},
		{"zero amount", acc, []ledger.AllocationLine{line(food, 0)}, ledger.ErrInvalidAllocation},
		{"negative amount", acc, []ledger.AllocationLine{line(food, -5)}, ledger.ErrInvalidAllocation},
		{"above the cap", acc, []ledger.AllocationLine{line(food, ledger.MaxAmountMinor+1)}, ledger.ErrInvalidAllocation},
		{"free funds line", acc, []ledger.AllocationLine{line(ff, 1)}, ledger.ErrInvalidAllocation},
		{"duplicate envelope", acc, []ledger.AllocationLine{line(food, 1), line(food, 2)}, ledger.ErrInvalidAllocation},
		{"one bad line among good", acc, []ledger.AllocationLine{line(food, 1), line(archived, 1)}, ledger.ErrArchived},
	}
	before := journals(t, pool, user)
	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			if err := allocate(t, pool, user, tc.account, tc.lines...); !errors.Is(err, tc.want) {
				t.Errorf("err = %v, want %v", err, tc.want)
			}
		})
	}
	if journals(t, pool, user) != before {
		t.Error("a refused allocation left a journal")
	}
	wantClean(t, pool)
}

func TestAllocate_EmptyLinesWriteNothing(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 1_000)
	before := journals(t, pool, user)

	if err := allocate(t, pool, user, acc); err != nil {
		t.Fatal(err)
	}
	if journals(t, pool, user) != before {
		t.Error("an empty allocation wrote a journal")
	}
}

func TestAllocate_DemoUserStopsAtTheJournalLimit(t *testing.T) {
	_, pool := setup(t)
	user := newUser(t, pool, true)
	acc := newAccount(t, pool, user, true)
	food := newEnvelope(t, pool, user)
	mustExec(t, pool, `INSERT INTO journal_entries (user_id, type, occurred_at) SELECT $1, 'INCOME', now() FROM generate_series(1, $2)`, user, ledger.DemoJournalLimit)

	if err := allocate(t, pool, user, acc, line(food, 1)); !errors.Is(err, ledger.ErrLimitReached) {
		t.Errorf("err = %v, want ErrLimitReached", err)
	}
}
