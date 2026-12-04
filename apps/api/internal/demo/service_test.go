package demo_test

import (
	"context"
	"testing"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/demo"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func testTokens(now time.Time) *auth.Tokens {
	return auth.NewTokens([]byte("test-secret-test-secret-test-secret"), func() time.Time { return now })
}

func newService(pool *pgxpool.Pool, now time.Time) *demo.Service {
	clock := func() time.Time { return now }
	return demo.NewService(pool, auth.NewService(pool, testTokens(now), clock), clock)
}

func TestStartDemo_CreatesDemoUser(t *testing.T) {
	pool := testdb.New(t)
	now := time.Date(2026, 12, 3, 10, 0, 0, 0, time.UTC)
	svc := newService(pool, now)

	sess, err := svc.StartDemo(context.Background(), auth.ClientAndroid, "ua")
	if err != nil {
		t.Fatal(err)
	}
	p := sess.User
	if p.Role != "DEMO" || !p.IsDemo || p.IsOnboarded || p.DisplayName != "Demo" {
		t.Fatalf("identity fields: %+v", p)
	}
	if p.Locale != "id" || p.BaseCurrency != "IDR" || p.Timezone != "Asia/Jakarta" {
		t.Fatalf("defaults: %+v", p)
	}
	if p.RatioNeeds != 50 || p.RatioWants != 30 || p.RatioSavings != 20 {
		t.Fatalf("ratio: %+v", p)
	}
	if p.HasPassword || p.HasGoogle || p.Email != nil || p.IncomeFrequency != nil || p.IncomeAnchor != nil {
		t.Fatalf("credentials or income set: %+v", p)
	}
	if want := now.Add(24 * time.Hour); p.DemoExpiresAt == nil || !p.DemoExpiresAt.Equal(want) {
		t.Fatalf("DemoExpiresAt = %v, want %v", p.DemoExpiresAt, want)
	}

	var n int
	if err := pool.QueryRow(context.Background(),
		`SELECT count(*) FROM users WHERE id = $1 AND role = 'DEMO' AND is_demo`, p.ID).Scan(&n); err != nil || n != 1 {
		t.Fatalf("row not stored: n=%d err=%v", n, err)
	}
}

func TestStartDemo_ReturnsSession(t *testing.T) {
	pool := testdb.New(t)
	now := time.Now()
	sess, err := newService(pool, now).StartDemo(context.Background(), auth.ClientWeb, "ua")
	if err != nil {
		t.Fatal(err)
	}
	if !sess.User.IsDemo {
		t.Fatalf("not a demo user: %+v", sess.User)
	}
	id, err := testTokens(now).ParseAccess(sess.AccessToken)
	if err != nil || id != sess.User.ID {
		t.Fatalf("access token: id=%v err=%v", id, err)
	}
	var n int
	if err := pool.QueryRow(context.Background(),
		`SELECT count(*) FROM refresh_tokens WHERE user_id = $1 AND token_hash = $2 AND client = 'web'`,
		id, auth.HashRefreshToken(sess.RefreshToken)).Scan(&n); err != nil || n != 1 {
		t.Fatalf("refresh row: n=%d err=%v", n, err)
	}
}
