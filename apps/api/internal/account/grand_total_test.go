package account_test

import (
	"context"
	"testing"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
)

// today is 2026-12-18 17:00 in Jakarta.
var today = time.Date(2026, 12, 18, 10, 0, 0, 0, time.UTC)

func seedRate(t *testing.T, pool *pgxpool.Pool, date, rate string) {
	t.Helper()
	sql(t, pool, `INSERT INTO fx_rates (base_currency, quote_currency, rate_date, rate, source) VALUES ('USD','IDR',$1,$2::numeric,'test')`, date, rate)
}

func setBalance(t *testing.T, pool *pgxpool.Pool, a account.Account, minor int64) {
	t.Helper()
	sql(t, pool, `UPDATE accounts SET balance_minor = $2 WHERE id = $1`, a.ID, minor)
}

func TestList_GrandTotalNeedsNoRateForOneCurrency(t *testing.T) {
	svc, pool := setup(t)
	svc = svc.WithClock(func() time.Time { return today })
	uid := newUser(t, pool, false, "IDR")
	setBalance(t, pool, mustWallet(t, svc, uid, "A", "BCA", "IDR"), 1_000_000)
	setBalance(t, pool, mustWallet(t, svc, uid, "B", "Jago", "IDR"), 250_000)

	l, err := svc.List(context.Background(), uid, false)
	if err != nil {
		t.Fatal(err)
	}
	if l.GrandTotal == nil || *l.GrandTotal != (account.Money{AmountMinor: 1_250_000, Currency: "IDR"}) {
		t.Errorf("grand total = %+v", l.GrandTotal)
	}
	if l.Fx != nil {
		t.Errorf("no conversion was needed, fx = %+v", l.Fx)
	}
}

func TestList_GrandTotalConvertsAtTheLatestRate(t *testing.T) {
	svc, pool := setup(t)
	svc = svc.WithClock(func() time.Time { return today })
	uid := newUser(t, pool, false, "IDR")
	seedRate(t, pool, "2026-12-16", "18000")
	seedRate(t, pool, "2026-12-17", "18500")
	setBalance(t, pool, mustWallet(t, svc, uid, "A", "BCA", "IDR"), 1_000_000)
	setBalance(t, pool, mustWallet(t, svc, uid, "B", "Bybit", "USD"), 1_234) // $12.34

	l, err := svc.List(context.Background(), uid, false)
	if err != nil {
		t.Fatal(err)
	}
	// 12.34 x 18500 = 228,290
	if l.GrandTotal == nil || *l.GrandTotal != (account.Money{AmountMinor: 1_228_290, Currency: "IDR"}) {
		t.Errorf("grand total = %+v", l.GrandTotal)
	}
	if l.Fx == nil || l.Fx.Rate != "18500" || !l.Fx.Date.Equal(time.Date(2026, 12, 17, 0, 0, 0, 0, time.UTC)) || l.Fx.Stale {
		t.Errorf("fx = %+v", l.Fx)
	}
	if len(l.Totals) != 2 {
		t.Errorf("totals per currency must stay: %+v", l.Totals)
	}
}

// BR-32: each account is converted and rounded, then the results are summed.
func TestList_GrandTotalRoundsEachWalletBeforeSumming(t *testing.T) {
	svc, pool := setup(t)
	svc = svc.WithClock(func() time.Time { return today })
	uid := newUser(t, pool, false, "IDR")
	seedRate(t, pool, "2026-12-17", "18450")
	setBalance(t, pool, mustWallet(t, svc, uid, "A", "Bybit", "USD"), 1) // 184.5 rounds to 184
	setBalance(t, pool, mustWallet(t, svc, uid, "B", "Wise", "USD"), 1)

	l, err := svc.List(context.Background(), uid, false)
	if err != nil {
		t.Fatal(err)
	}
	if l.GrandTotal == nil || l.GrandTotal.AmountMinor != 368 {
		t.Errorf("grand total = %+v, want 368 (two rounded 184), not 369", l.GrandTotal)
	}
}

func TestList_GrandTotalInUSDForAUSDUser(t *testing.T) {
	svc, pool := setup(t)
	svc = svc.WithClock(func() time.Time { return today })
	uid := newUser(t, pool, false, "USD")
	seedRate(t, pool, "2026-12-17", "18500")
	setBalance(t, pool, mustWallet(t, svc, uid, "A", "Bybit", "USD"), 1_000)
	setBalance(t, pool, mustWallet(t, svc, uid, "B", "BCA", "IDR"), 1_850_000) // $100.00

	l, err := svc.List(context.Background(), uid, false)
	if err != nil {
		t.Fatal(err)
	}
	if l.GrandTotal == nil || *l.GrandTotal != (account.Money{AmountMinor: 11_000, Currency: "USD"}) {
		t.Errorf("grand total = %+v", l.GrandTotal)
	}
}

func TestList_GrandTotalIsNullWithoutARateWhenOneIsNeeded(t *testing.T) {
	svc, pool := setup(t)
	svc = svc.WithClock(func() time.Time { return today })
	uid := newUser(t, pool, false, "IDR")
	setBalance(t, pool, mustWallet(t, svc, uid, "A", "BCA", "IDR"), 1_000_000)
	setBalance(t, pool, mustWallet(t, svc, uid, "B", "Bybit", "USD"), 1_234)

	l, err := svc.List(context.Background(), uid, false)
	if err != nil {
		t.Fatal(err)
	}
	if l.GrandTotal != nil || l.Fx != nil {
		t.Errorf("grand total = %+v fx = %+v, want neither: a guessed rate would be a wrong number", l.GrandTotal, l.Fx)
	}
	if len(l.Totals) != 2 || len(l.Groups) != 2 {
		t.Errorf("the rest of the list must stay: %+v", l)
	}
}

func TestList_GrandTotalSaysWhenTheRateIsStale(t *testing.T) {
	svc, pool := setup(t)
	svc = svc.WithClock(func() time.Time { return today })
	uid := newUser(t, pool, false, "IDR")
	seedRate(t, pool, "2026-12-10", "18000")
	setBalance(t, pool, mustWallet(t, svc, uid, "B", "Bybit", "USD"), 100)

	l, err := svc.List(context.Background(), uid, false)
	if err != nil {
		t.Fatal(err)
	}
	if l.Fx == nil || !l.Fx.Stale || l.GrandTotal == nil || l.GrandTotal.AmountMinor != 18_000 {
		t.Errorf("grand total = %+v fx = %+v", l.GrandTotal, l.Fx)
	}
}

func TestList_GrandTotalOfNoWalletsIsZero(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	l, err := svc.List(context.Background(), uid, false)
	if err != nil {
		t.Fatal(err)
	}
	if l.GrandTotal == nil || *l.GrandTotal != (account.Money{AmountMinor: 0, Currency: "IDR"}) || l.Fx != nil {
		t.Errorf("grand total = %+v fx = %+v", l.GrandTotal, l.Fx)
	}
}
