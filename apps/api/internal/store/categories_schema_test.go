package store_test

import (
	"context"
	"testing"

	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func TestCategories_SeededSystemRows(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	for typ, want := range map[string]int{"EXPENSE": 13, "INCOME": 7} {
		var n int
		if err := pool.QueryRow(ctx, `SELECT count(*) FROM categories WHERE type = $1`, typ).Scan(&n); err != nil || n != want {
			t.Errorf("%s categories = %d (%v), want %d", typ, n, err, want)
		}
	}
	var code string
	if err := pool.QueryRow(ctx, `SELECT code FROM categories WHERE type = 'EXPENSE' ORDER BY sort LIMIT 1`).Scan(&code); err != nil || code != "food_drinks" {
		t.Errorf("first expense category = %q (%v)", code, err)
	}
}

// BR-09: category_id is the one column besides note that a journal may change; BR-10: only
// INCOME, EXPENSE and REVERSAL carry one.
func TestJournalGuard_AllowsCategoryChangeOnly(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	user, journal := seedJournal(t, pool)
	var cat string
	if err := pool.QueryRow(ctx, `SELECT id::text FROM categories WHERE code = 'salary'`).Scan(&cat); err != nil {
		t.Fatal(err)
	}

	if _, err := pool.Exec(ctx, `UPDATE journal_entries SET category_id = $2 WHERE id = $1`, journal, cat); err != nil {
		t.Fatalf("category change: %v", err)
	}
	if _, err := pool.Exec(ctx, `UPDATE journal_entries SET category_id = NULL WHERE id = $1`, journal); err != nil {
		t.Fatalf("category clear: %v", err)
	}
	_, err := pool.Exec(ctx, `UPDATE journal_entries SET type = 'EXPENSE', category_id = $2 WHERE id = $1`, journal, cat)
	wantPgErr(t, err, "P0001", "")
	_, err = pool.Exec(ctx, `UPDATE journal_entries SET occurred_at = now() - interval '1 day' WHERE id = $1`, journal)
	wantPgErr(t, err, "P0001", "")

	_, err = pool.Exec(ctx,
		`INSERT INTO journal_entries (user_id, type, occurred_at, category_id) VALUES ($1, 'ALLOCATION', now(), $2)`, user, cat)
	wantPgErr(t, err, "23514", "")
}

func TestEnvelopes_DefaultCategoryReferencesACategory(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	user := insertUser(t, pool, "cat@example.com")
	_, err := pool.Exec(ctx,
		`INSERT INTO envelopes (user_id, name, kind, default_category_id) VALUES ($1, 'Makan', 'NEEDS', gen_random_uuid())`, user)
	wantPgErr(t, err, "23503", "")
	if _, err := pool.Exec(ctx,
		`INSERT INTO envelopes (user_id, name, kind, default_category_id) SELECT $1, 'Makan', 'NEEDS', id FROM categories WHERE code = 'food_drinks'`, user); err != nil {
		t.Fatal(err)
	}
}
