package store_test

import (
	"context"
	"testing"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func seedItem(t *testing.T, pool *pgxpool.Pool, user uuid.UUID, kind string, envelope *uuid.UUID) uuid.UUID {
	t.Helper()
	acc := mustInsert(t, pool, newAcct(user, "Rek "+uuid.NewString()))
	var id uuid.UUID
	err := pool.QueryRow(context.Background(),
		`INSERT INTO recurring_items (user_id, kind, name, amount_minor, currency, account_id, envelope_id, cycle, anchor_date, next_due_date)
		 VALUES ($1, $2, 'Netflix', 54000, 'IDR', $3, $4, 'MONTHLY', '2026-12-31', '2026-12-31') RETURNING id`,
		user, kind, acc, envelope).Scan(&id)
	if err != nil {
		t.Fatalf("insert item: %v", err)
	}
	return id
}

// Spec 8.3: only an EXPENSE item may name an envelope; amounts are positive; cycle is one of five.
func TestRecurringSchema_Checks(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	user := insertUser(t, pool, "rec@example.com")
	var env uuid.UUID
	if err := pool.QueryRow(ctx, `SELECT id FROM envelopes WHERE user_id = $1 AND is_system`, user).Scan(&env); err != nil {
		t.Fatal(err)
	}
	seedItem(t, pool, user, "EXPENSE", &env)

	acc := mustInsert(t, pool, newAcct(user, "Lain"))
	ins := func(kind string, amount int64, cycle string, envelope *uuid.UUID) error {
		_, err := pool.Exec(ctx,
			`INSERT INTO recurring_items (user_id, kind, name, amount_minor, currency, account_id, envelope_id, cycle, anchor_date, next_due_date)
			 VALUES ($1, $2, 'x', $3, 'IDR', $4, $5, $6, '2026-12-01', '2026-12-01')`, user, kind, amount, acc, envelope, cycle)
		return err
	}
	wantPgErr(t, ins("INCOME", 1000, "MONTHLY", &env), "23514", "")
	wantPgErr(t, ins("EXPENSE", 0, "MONTHLY", nil), "23514", "")
	wantPgErr(t, ins("EXPENSE", 1000, "DAILY", nil), "23514", "")
}

// ON DELETE SET NULL on journal_entries.recurring_item_id is an UPDATE of an append-only table: the guard
// lets that one change through (to null) and nothing else on the row.
func TestJournalGuard_AllowsRecurringLinkToBeCleared(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	user, journal := seedJournal(t, pool)
	item := seedItem(t, pool, user, "EXPENSE", nil)
	if _, err := pool.Exec(ctx, `UPDATE journal_entries SET recurring_item_id = $2 WHERE id = $1`, journal, item); err == nil {
		t.Fatal("linking an existing journal to an item must be refused")
	}
	other := uuid.New()
	if err := pool.QueryRow(ctx,
		`INSERT INTO journal_entries (user_id, type, occurred_at, recurring_item_id) VALUES ($1, 'EXPENSE', now(), $2) RETURNING id`, user, item).Scan(&other); err != nil {
		t.Fatalf("insert linked journal: %v", err)
	}

	if _, err := pool.Exec(ctx, `DELETE FROM recurring_items WHERE id = $1`, item); err != nil {
		t.Fatalf("delete item with a settled journal: %v", err)
	}
	var link *uuid.UUID
	if err := pool.QueryRow(ctx, `SELECT recurring_item_id FROM journal_entries WHERE id = $1`, other).Scan(&link); err != nil || link != nil {
		t.Fatalf("link after delete = %v (%v), want null", link, err)
	}
	_, err := pool.Exec(ctx, `UPDATE journal_entries SET occurred_at = now() - interval '1 day' WHERE id = $1`, other)
	wantPgErr(t, err, "P0001", "")
}

// Deleting a user removes items and the journals that link to them in one statement.
func TestRecurringSchema_UserDeleteCascades(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	user := insertUser(t, pool, "gone@example.com")
	item := seedItem(t, pool, user, "EXPENSE", nil)
	if _, err := pool.Exec(ctx,
		`INSERT INTO journal_entries (user_id, type, occurred_at, recurring_item_id) VALUES ($1, 'EXPENSE', now(), $2)`, user, item); err != nil {
		t.Fatal(err)
	}
	tx, err := pool.Begin(ctx)
	if err != nil {
		t.Fatal(err)
	}
	defer func() { _ = tx.Rollback(ctx) }()
	if _, err := tx.Exec(ctx, `SET LOCAL simpul.allow_purge = 'on'`); err != nil {
		t.Fatal(err)
	}
	if _, err := tx.Exec(ctx, `DELETE FROM users WHERE id = $1`, user); err != nil {
		t.Fatalf("delete user: %v", err)
	}
}

func TestRecurringSchema_JournalLinkIsIndexed(t *testing.T) {
	pool := testdb.New(t)
	var n int
	if err := pool.QueryRow(context.Background(), `SELECT count(*) FROM pg_indexes WHERE tablename = 'journal_entries' AND indexdef LIKE '%(recurring_item_id)%'`).Scan(&n); err != nil || n != 1 {
		t.Errorf("indexes on recurring_item_id = %d (%v), want 1", n, err)
	}
}
