package platform_test

import (
	"context"
	"errors"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"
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

func TestMigrate_ConcurrentInstancesBothSucceed(t *testing.T) {
	pool := testdb.NewEmpty(t)
	ctx := context.Background()
	errs := make(chan error, 2)
	for range 2 {
		go func() { errs <- platform.Migrate(ctx, pool) }()
	}
	for range 2 {
		if err := <-errs; err != nil {
			t.Fatalf("concurrent Migrate: %v", err)
		}
	}
}

func TestWithTx_RollbackSurvivesCanceledContext(t *testing.T) {
	pool := testdb.New(t)
	ctx, cancel := context.WithCancel(context.Background())
	boom := errors.New("boom")
	exp := time.Now().Add(time.Hour)

	err := platform.WithTx(ctx, pool, func(q *store.Queries) error {
		if _, err := q.CreateDemoUser(ctx, store.CreateDemoUserParams{DisplayName: "Demo", DemoExpiresAt: &exp}); err != nil {
			return err
		}
		cancel()
		return boom
	})
	if !errors.Is(err, boom) || strings.Contains(err.Error(), "rollback") {
		t.Fatalf("WithTx error = %v, want only boom", err)
	}
	var n int
	if err := pool.QueryRow(context.Background(), `SELECT count(*) FROM users`).Scan(&n); err != nil || n != 0 {
		t.Fatalf("users = %d (err %v) after rollback, want 0", n, err)
	}
}

func TestOTPAndAuditQueries(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	exp := time.Now().Add(10 * time.Minute)
	q := store.New(pool)
	u, err := q.CreateUser(ctx, store.CreateUserParams{Email: ptr("a@b.test"), PasswordHash: ptr("h"), DisplayName: "A"})
	if err != nil {
		t.Fatal(err)
	}
	otp, err := q.CreateOTP(ctx, store.CreateOTPParams{UserID: u.ID, CodeHash: strings.Repeat("a", 64), ExpiresAt: exp, CreatedAt: time.Now()})
	if err != nil {
		t.Fatal(err)
	}
	if err := q.IncrementOTPAttempts(ctx, store.IncrementOTPAttemptsParams{ID: otp.ID, UserID: u.ID}); err != nil {
		t.Fatal(err)
	}
	got, err := q.GetLatestOTPForUpdate(ctx, u.ID)
	if err != nil || got.ID != otp.ID || got.Attempts != 1 {
		t.Fatalf("latest = %+v, %v", got, err)
	}
	n, err := q.CountOTPsSince(ctx, store.CountOTPsSinceParams{UserID: u.ID, CreatedAt: time.Now().Add(-time.Hour)})
	if err != nil || n != 1 {
		t.Fatalf("count = %d, %v", n, err)
	}
	if err := q.MarkOTPUsed(ctx, store.MarkOTPUsedParams{ID: otp.ID, UserID: u.ID, UsedAt: ptr(time.Now())}); err != nil {
		t.Fatal(err)
	}
	if err := q.InsertAudit(ctx, store.InsertAuditParams{UserID: &u.ID, Action: "PASSWORD_RESET", RequestID: ptr("r1")}); err != nil {
		t.Fatal(err)
	}
	if _, err := q.DeleteExpiredOTPs(ctx, time.Now().Add(time.Hour)); err != nil {
		t.Fatal(err)
	}
	if _, err := q.GetLatestOTPForUpdate(ctx, u.ID); err == nil {
		t.Fatal("otp should be deleted")
	}
	// User deletion cascades the user's audit rows; a NULL-user audit row survives.
	if err := q.InsertAudit(ctx, store.InsertAuditParams{Action: "ACCOUNT_DELETED", Entity: ptr("user"), EntityID: &u.ID}); err != nil {
		t.Fatal(err)
	}
	if _, err := q.DeleteUser(ctx, u.ID); err != nil {
		t.Fatal(err)
	}
	var rows int
	if err := pool.QueryRow(ctx, `SELECT count(*) FROM audit_log`).Scan(&rows); err != nil || rows != 1 {
		t.Fatalf("audit rows = %d, %v", rows, err)
	}
}

func TestRevokeAllUserRefresh_OnlyOpenRows(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	q := store.New(pool)
	u, err := q.CreateUser(ctx, store.CreateUserParams{Email: ptr("a@b.test"), PasswordHash: ptr("h"), DisplayName: "A"})
	if err != nil {
		t.Fatal(err)
	}
	first := time.Now().Add(-time.Hour).UTC().Truncate(time.Microsecond)
	for i, hash := range []string{strings.Repeat("1", 64), strings.Repeat("2", 64)} {
		if err := q.CreateRefreshToken(ctx, store.CreateRefreshTokenParams{UserID: u.ID, FamilyID: uuid.New(), TokenHash: hash,
			Client: "web", IssuedAt: first, ExpiresAt: first.Add(24 * time.Hour)}); err != nil {
			t.Fatal(err)
		}
		if i == 0 {
			if err := q.RevokeAllUserRefresh(ctx, store.RevokeAllUserRefreshParams{UserID: u.ID, RevokedAt: &first}); err != nil {
				t.Fatal(err)
			}
		}
	}
	later := time.Now().UTC().Truncate(time.Microsecond)
	if err := q.RevokeAllUserRefresh(ctx, store.RevokeAllUserRefreshParams{UserID: u.ID, RevokedAt: &later}); err != nil {
		t.Fatal(err)
	}
	var kept, total int
	if err := pool.QueryRow(ctx, `SELECT count(*) FILTER (WHERE revoked_at = $1), count(*) FROM refresh_tokens`, first).Scan(&kept, &total); err != nil {
		t.Fatal(err)
	}
	if total != 2 || kept != 1 {
		t.Fatalf("kept=%d total=%d", kept, total)
	}
}

func ptr[T any](v T) *T { return &v }
