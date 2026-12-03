package platform_test

import (
	"context"
	"errors"
	"testing"
	"time"

	"github.com/jackc/pgx/v5/pgconn"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func TestMigrate_CreatesUsersTable(t *testing.T) {
	pool := testdb.New(t)
	var n int
	err := pool.QueryRow(context.Background(),
		`SELECT count(*) FROM information_schema.columns WHERE table_name = 'users'`).Scan(&n)
	if err != nil {
		t.Fatal(err)
	}
	if n != 20 {
		t.Fatalf("users has %d columns, want 20 (spec 8.3)", n)
	}
}

func TestUsers_RejectsBadRatio(t *testing.T) {
	pool := testdb.New(t)
	_, err := pool.Exec(context.Background(),
		`INSERT INTO users (display_name, is_demo, demo_expires_at, ratio_needs) VALUES ('x', true, now(), 55)`)
	var pgErr *pgconn.PgError
	if !errors.As(err, &pgErr) || pgErr.Code != "23514" {
		t.Fatalf("want check violation 23514, got %v", err)
	}
}

func TestWithTx_RollsBackOnError(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	boom := errors.New("boom")
	exp := time.Now().Add(time.Hour)

	err := platform.WithTx(ctx, pool, func(q *store.Queries) error {
		if _, err := q.CreateDemoUser(ctx, store.CreateDemoUserParams{DisplayName: "Demo", DemoExpiresAt: &exp}); err != nil {
			return err
		}
		return boom
	})
	if !errors.Is(err, boom) {
		t.Fatalf("WithTx error = %v, want boom", err)
	}
	var n int
	if err := pool.QueryRow(ctx, `SELECT count(*) FROM users`).Scan(&n); err != nil {
		t.Fatal(err)
	}
	if n != 0 {
		t.Fatalf("users = %d after rollback, want 0", n)
	}
}

func TestWithTx_CommitsOnSuccess(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	exp := time.Now().Add(time.Hour)

	var id string
	err := platform.WithTx(ctx, pool, func(q *store.Queries) error {
		u, err := q.CreateDemoUser(ctx, store.CreateDemoUserParams{DisplayName: "Demo", DemoExpiresAt: &exp})
		id = u.ID.String()
		return err
	})
	if err != nil {
		t.Fatal(err)
	}
	var n int
	if err := pool.QueryRow(ctx, `SELECT count(*) FROM users WHERE id = $1`, id).Scan(&n); err != nil || n != 1 {
		t.Fatalf("committed user not found: n=%d err=%v", n, err)
	}
}
