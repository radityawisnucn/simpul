package store_test

import (
	"context"
	"testing"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

// seedJournal gives a user one account with one INCOME journal and one posting.
func seedJournal(t *testing.T, pool *pgxpool.Pool) (user, journal uuid.UUID) {
	t.Helper()
	ctx := context.Background()
	user = insertUser(t, pool, "ledger@example.com")
	acc := mustInsert(t, pool, newAcct(user, "Utama"))
	if err := pool.QueryRow(ctx,
		`INSERT INTO journal_entries (user_id, type, occurred_at) VALUES ($1, 'INCOME', now()) RETURNING id`, user).Scan(&journal); err != nil {
		t.Fatalf("insert journal: %v", err)
	}
	if _, err := pool.Exec(ctx,
		`INSERT INTO postings (journal_id, user_id, account_id, amount_minor, currency, occurred_at)
		 VALUES ($1, $2, $3, 1000, 'IDR', now())`, journal, user, acc); err != nil {
		t.Fatalf("insert posting: %v", err)
	}
	return user, journal
}

// TC-API-023, INV-6.
func TestLedgerSchema_PostingsAreImmutable(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	seedJournal(t, pool)

	_, err := pool.Exec(ctx, `UPDATE postings SET amount_minor = 5`)
	wantPgErr(t, err, "P0001", "")
	_, err = pool.Exec(ctx, `DELETE FROM postings`)
	wantPgErr(t, err, "P0001", "")
}

func TestLedgerSchema_JournalKeepsMoneyFieldsImmutable(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	user, journal := seedJournal(t, pool)
	// No postings reference this one, so only the guard can refuse a new id.
	var bare uuid.UUID
	if err := pool.QueryRow(ctx,
		`INSERT INTO journal_entries (user_id, type, occurred_at) VALUES ($1, 'INCOME', now()) RETURNING id`, user).Scan(&bare); err != nil {
		t.Fatal(err)
	}

	if _, err := pool.Exec(ctx, `UPDATE journal_entries SET note = 'kopi' WHERE id = $1`, journal); err != nil {
		t.Fatalf("note must stay editable: %v", err)
	}
	// Only note and reversed_at may change; created_at orders history (BR-45).
	// id is last: once it changed, the statements after it would match no row.
	for _, set := range []string{
		"created_at = now() - interval '1 day'", "type = 'EXPENSE'",
		"occurred_at = now() - interval '1 day'", "source = 'SYSTEM'", "id = gen_random_uuid()",
	} {
		_, err := pool.Exec(ctx, `UPDATE journal_entries SET `+set+` WHERE id = $1`, bare)
		if err == nil {
			t.Errorf("UPDATE SET %s succeeded", set)
			continue
		}
		wantPgErr(t, err, "P0001", "")
	}
	_, err := pool.Exec(ctx, `DELETE FROM journal_entries WHERE id = $1`, journal)
	wantPgErr(t, err, "P0001", "")
}

// A first reversed_at is allowed, a second change is not (BR-06).
func TestLedgerSchema_ReversedAtIsSetOnce(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	_, journal := seedJournal(t, pool)

	if _, err := pool.Exec(ctx, `UPDATE journal_entries SET reversed_at = now() WHERE id = $1`, journal); err != nil {
		t.Fatalf("first reversed_at: %v", err)
	}
	_, err := pool.Exec(ctx, `UPDATE journal_entries SET reversed_at = now() + interval '1 hour' WHERE id = $1`, journal)
	wantPgErr(t, err, "P0001", "")
}

// Deleting a user and everything they own is the only way rows leave the ledger (user deletion, demo purge).
func TestLedgerSchema_PurgeTransactionMayDelete(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	user, _ := seedJournal(t, pool)

	tx, err := pool.Begin(ctx)
	if err != nil {
		t.Fatal(err)
	}
	defer func() { _ = tx.Rollback(ctx) }()
	if _, err := tx.Exec(ctx, `SELECT set_config('simpul.allow_purge', 'on', true)`); err != nil {
		t.Fatal(err)
	}
	if _, err := tx.Exec(ctx, `DELETE FROM users WHERE id = $1`, user); err != nil {
		t.Fatalf("purge delete: %v", err)
	}
	if err := tx.Commit(ctx); err != nil {
		t.Fatal(err)
	}
	for _, table := range []string{"journal_entries", "postings", "accounts"} {
		var n int
		if err := pool.QueryRow(ctx, `SELECT count(*) FROM `+table).Scan(&n); err != nil || n != 0 {
			t.Errorf("%s rows left: n=%d err=%v", table, n, err)
		}
	}
}

func TestLedgerSchema_Constraints(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	user, journal := seedJournal(t, pool)
	var acc uuid.UUID
	if err := pool.QueryRow(ctx, `SELECT id FROM accounts WHERE user_id = $1`, user).Scan(&acc); err != nil {
		t.Fatal(err)
	}

	_, err := pool.Exec(ctx,
		`INSERT INTO postings (journal_id, user_id, account_id, amount_minor, currency, occurred_at)
		 VALUES ($1, $2, $3, 0, 'IDR', now())`, journal, user, acc)
	wantPgErr(t, err, "23514", "") // a posting of zero carries no money

	_, err = pool.Exec(ctx, `INSERT INTO journal_entries (user_id, type, occurred_at) VALUES ($1, 'REVERSAL', now())`, user)
	wantPgErr(t, err, "23514", "") // a REVERSAL names the journal it reverses

	_, err = pool.Exec(ctx, `INSERT INTO journal_entries (user_id, type, occurred_at) VALUES ($1, 'LOAN', now())`, user)
	wantPgErr(t, err, "23514", "")
}
