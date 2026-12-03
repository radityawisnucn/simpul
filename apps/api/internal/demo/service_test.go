package demo_test

import (
	"context"
	"testing"
	"time"

	"github.com/radityawisnucn/simpul/apps/api/internal/demo"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func TestStartDemo_CreatesDemoUser(t *testing.T) {
	pool := testdb.New(t)
	now := time.Date(2026, 12, 3, 10, 0, 0, 0, time.UTC)
	svc := demo.NewService(pool, func() time.Time { return now })

	p, err := svc.StartDemo(context.Background())
	if err != nil {
		t.Fatal(err)
	}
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
