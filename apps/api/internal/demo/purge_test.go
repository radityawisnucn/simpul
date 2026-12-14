package demo_test

import (
	"context"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func userCount(t *testing.T, pool *pgxpool.Pool, id uuid.UUID) int {
	t.Helper()
	var n int
	if err := pool.QueryRow(context.Background(), `SELECT count(*) FROM users WHERE id = $1`, id).Scan(&n); err != nil {
		t.Fatal(err)
	}
	return n
}

func mustPurge(t *testing.T, pool *pgxpool.Pool, at time.Time, want int) {
	t.Helper()
	got, err := newService(pool, at).PurgeExpired(context.Background())
	if err != nil {
		t.Fatal(err)
	}
	if got != want {
		t.Fatalf("PurgeExpired at %v = %d, want %d", at, got, want)
	}
}

func TestPurgeExpired_DeletesOnlyExpiredDemos(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	t0 := time.Date(2026, 12, 3, 10, 0, 0, 0, time.UTC)

	a, err := newService(pool, t0).StartDemo(ctx, auth.ClientWeb, "ua")
	if err != nil {
		t.Fatal(err)
	}
	b, err := newService(pool, t0.Add(12*time.Hour)).StartDemo(ctx, auth.ClientWeb, "ua")
	if err != nil {
		t.Fatal(err)
	}
	reg, err := auth.NewService(pool, testTokens(t0), func() time.Time { return t0 }).Register(ctx, auth.RegisterInput{
		Email: "user@mail.com", Password: "correct horse battery 42", DisplayName: "Rani", Client: auth.ClientWeb, UserAgent: "ua",
	})
	if err != nil {
		t.Fatal(err)
	}

	mustPurge(t, pool, t0.Add(24*time.Hour), 1)
	if userCount(t, pool, a.User.ID) != 0 || userCount(t, pool, b.User.ID) != 1 || userCount(t, pool, reg.User.ID) != 1 {
		t.Fatal("first purge removed the wrong users")
	}
	var tokens int
	if err := pool.QueryRow(ctx, `SELECT count(*) FROM refresh_tokens WHERE user_id = $1`, a.User.ID).Scan(&tokens); err != nil || tokens != 0 {
		t.Fatalf("refresh tokens of purged demo: n=%d err=%v", tokens, err)
	}

	mustPurge(t, pool, t0.Add(24*time.Hour), 0)
	mustPurge(t, pool, t0.Add(36*time.Hour), 1)
	if userCount(t, pool, b.User.ID) != 0 || userCount(t, pool, reg.User.ID) != 1 {
		t.Fatal("second purge removed the wrong users")
	}
}

func TestPurgeExpired_SkipsWhileAnotherRunHoldsTheLock(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	t0 := time.Date(2026, 12, 3, 10, 0, 0, 0, time.UTC)

	sess, err := newService(pool, t0).StartDemo(ctx, auth.ClientWeb, "ua")
	if err != nil {
		t.Fatal(err)
	}
	other, err := pool.Begin(ctx)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = other.Rollback(ctx) }) // pool.Close waits for this connection
	if _, err := other.Exec(ctx, `SELECT pg_advisory_xact_lock(hashtext('simpul.demo-purge'))`); err != nil {
		t.Fatal(err)
	}

	mustPurge(t, pool, t0.Add(24*time.Hour), 0)
	if userCount(t, pool, sess.User.ID) != 1 {
		t.Fatal("purge ran while another run held the lock")
	}

	if err := other.Rollback(ctx); err != nil {
		t.Fatal(err)
	}
	mustPurge(t, pool, t0.Add(24*time.Hour), 1)
}

func TestPurgeExpired_RemovesAllChildRows(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	t0 := time.Date(2026, 12, 3, 10, 0, 0, 0, time.UTC)

	sess, err := newService(pool, t0).StartDemo(ctx, auth.ClientAndroid, "ua")
	if err != nil {
		t.Fatal(err)
	}
	id := sess.User.ID
	if _, err := pool.Exec(ctx,
		`INSERT INTO password_reset_otps (user_id, code_hash, expires_at) VALUES ($1, repeat('a', 64), $2)`, id, t0.Add(time.Hour)); err != nil {
		t.Fatal(err)
	}
	if _, err := pool.Exec(ctx, `INSERT INTO audit_log (user_id, action) VALUES ($1, 'TEST')`, id); err != nil {
		t.Fatal(err)
	}

	mustPurge(t, pool, t0.Add(24*time.Hour), 1)

	for _, table := range []string{"refresh_tokens", "password_reset_otps", "audit_log"} {
		var n int
		if err := pool.QueryRow(ctx, `SELECT count(*) FROM `+table+` WHERE user_id = $1`, id).Scan(&n); err != nil || n != 0 {
			t.Fatalf("%s rows left: n=%d err=%v", table, n, err)
		}
	}
}

// A Pocket points at its Wallet (ADR-0020); the purge must still remove both through the users cascade.
func TestPurgeExpired_DeletesWalletsWithPockets(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	t0 := time.Date(2026, 12, 3, 10, 0, 0, 0, time.UTC)

	sess, err := newService(pool, t0).StartDemo(ctx, auth.ClientWeb, "ua")
	if err != nil {
		t.Fatal(err)
	}
	_, err = pool.Exec(ctx, `
		WITH wallet AS (
			INSERT INTO accounts (user_id, name, type, institution_name, currency, is_budgeted)
			VALUES ($1, 'Utama', 'BANK', 'Bank', 'IDR', true) RETURNING id
		)
		INSERT INTO accounts (user_id, parent_account_id, name, type, institution_name, currency, is_budgeted)
		SELECT $1, id, 'Saku', 'BANK', 'Bank', 'IDR', true FROM wallet`, sess.User.ID)
	if err != nil {
		t.Fatal(err)
	}

	mustPurge(t, pool, t0.Add(24*time.Hour), 1)
	var n int
	if err := pool.QueryRow(ctx, `SELECT count(*) FROM accounts WHERE user_id = $1`, sess.User.ID).Scan(&n); err != nil || n != 0 {
		t.Fatalf("accounts of purged demo: n=%d err=%v", n, err)
	}
}
