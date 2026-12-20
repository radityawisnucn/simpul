package wealth_test

import (
	"context"
	"errors"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/fx"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
	"github.com/radityawisnucn/simpul/apps/api/internal/wealth"
)

// now is 2026-12-18 17:00 in Jakarta.
var now = time.Date(2026, 12, 18, 10, 0, 0, 0, time.UTC)

type env struct {
	wealth   *wealth.Service
	accounts *account.Service
	pool     *pgxpool.Pool
}

func summaryEnv(t *testing.T) env {
	t.Helper()
	pool := testdb.New(t)
	accts := account.NewService(pool).WithClock(func() time.Time { return now })
	return env{wealth: wealth.NewService(pool, accts, func() time.Time { return now }), accounts: accts, pool: pool}
}

func (e env) exec(t *testing.T, q string, args ...any) {
	t.Helper()
	if _, err := e.pool.Exec(context.Background(), q, args...); err != nil {
		t.Fatalf("exec %q: %v", q, err)
	}
}

func (e env) rate(t *testing.T, date, rate string, fetchedAt time.Time) {
	t.Helper()
	e.exec(t, `INSERT INTO fx_rates (base_currency, quote_currency, rate_date, rate, source, fetched_at) VALUES ('USD','IDR',$1,$2::numeric,'test',$3)`,
		date, rate, fetchedAt)
}

func (e env) wallet(t *testing.T, uid uuid.UUID, name, cur string, balance int64) account.Account {
	t.Helper()
	w, err := e.accounts.Create(context.Background(), uid, account.CreateInput{
		Name: name, Type: "BANK", InstitutionName: name, Currency: cur, IsBudgeted: ptr(false)})
	if err != nil {
		t.Fatal(err)
	}
	e.exec(t, `UPDATE accounts SET balance_minor = $2 WHERE id = $1`, w.ID, balance)
	return w
}

func (e env) asset(t *testing.T, uid uuid.UUID, in wealth.CreateInput) wealth.Asset {
	t.Helper()
	a, err := e.wealth.Create(context.Background(), uid, in)
	if err != nil {
		t.Fatal(err)
	}
	return a
}

func TestSummary_StatesTheRateDateAndWhenItWasStored(t *testing.T) {
	e := summaryEnv(t)
	uid := newUser(t, e.pool, false, "IDR")
	fetched := time.Date(2026, 12, 17, 17, 30, 2, 0, time.UTC)
	e.rate(t, "2026-12-16", "18000", fetched.Add(-24*time.Hour))
	e.rate(t, "2026-12-17", "18500", fetched)
	e.wallet(t, uid, "Jago", "IDR", 1_000_000)
	e.wallet(t, uid, "Bybit", "USD", 1_234)
	e.asset(t, uid, wealth.CreateInput{Class: "CRYPTO", Name: "BTC", Quantity: "0.5", CurrentPrice: "100", AvgBuyPrice: ptr("80"), QuoteCurrency: "USD"})
	e.asset(t, uid, wealth.CreateInput{Class: "DEBT", Name: "Pinjaman", CurrentPrice: "200000", QuoteCurrency: "IDR"})

	s, err := e.wealth.Summary(context.Background(), uid, "IDR")
	if err != nil {
		t.Fatal(err)
	}
	// Wallets: 1,000,000 + 12.34 x 18500 = 228,290. BTC: 0.5 x 100 = 50.00 USD = 925,000; PnL 10.00 USD = 185,000.
	if s.AccountsTotal.AmountMinor != 1_228_290 || s.TotalInvestments.AmountMinor != 925_000 || s.Debts.AmountMinor != 200_000 ||
		s.NetWorth.AmountMinor != 1_953_290 {
		t.Errorf("summary = %+v", s)
	}
	if s.Fx == nil || s.Fx.Rate != "18500" || !s.Fx.RateDate.Equal(time.Date(2026, 12, 17, 0, 0, 0, 0, time.UTC)) ||
		!s.Fx.FetchedAt.Equal(fetched) || s.Fx.Stale {
		t.Errorf("fx = %+v", s.Fx)
	}
	if s.PnL == nil || s.PnL.Amount.AmountMinor != 185_000 || *s.PnL.Pct != "25.0" {
		t.Errorf("pnl = %+v", s.PnL)
	}
}

func TestSummary_FlagsAStaleRate(t *testing.T) {
	e := summaryEnv(t)
	uid := newUser(t, e.pool, false, "IDR")
	e.rate(t, "2026-12-13", "18000", now) // 5 days before 2026-12-18 in Jakarta
	e.asset(t, uid, wealth.CreateInput{Class: "GOLD", Name: "x", Quantity: "1", CurrentPrice: "1", QuoteCurrency: "USD"})
	s, err := e.wealth.Summary(context.Background(), uid, "IDR")
	if err != nil || s.Fx == nil || !s.Fx.Stale {
		t.Fatalf("fx = %+v, err %v", s.Fx, err)
	}
}

func TestSummary_NoRateOnlyMattersWhenAConversionIsNeeded(t *testing.T) {
	e := summaryEnv(t)
	uid := newUser(t, e.pool, false, "IDR")
	ctx := context.Background()
	e.wallet(t, uid, "Jago", "IDR", 500)
	e.asset(t, uid, wealth.CreateInput{Class: "GOLD", Name: "Antam", Quantity: "1", CurrentPrice: "1000", QuoteCurrency: "IDR"})
	s, err := e.wealth.Summary(ctx, uid, "IDR")
	if err != nil || s.NetWorth.AmountMinor != 1_500 || s.Fx != nil {
		t.Fatalf("one currency: %+v %v", s, err)
	}
	if _, err := e.wealth.Summary(ctx, uid, "USD"); !errors.Is(err, fx.ErrNoRate) {
		t.Errorf("display USD without a rate: %v, want ErrNoRate", err)
	}
	e.asset(t, uid, wealth.CreateInput{Class: "CRYPTO", Name: "BTC", Quantity: "1", CurrentPrice: "1", QuoteCurrency: "USD"})
	if _, err := e.wealth.Summary(ctx, uid, "IDR"); !errors.Is(err, fx.ErrNoRate) {
		t.Errorf("USD asset without a rate: %v, want ErrNoRate", err)
	}
}

func TestSummary_DefaultsToBaseCurrencyAndRejectsOthers(t *testing.T) {
	e := summaryEnv(t)
	uid := newUser(t, e.pool, false, "USD")
	s, err := e.wealth.Summary(context.Background(), uid, "")
	if err != nil || s.DisplayCurrency != "USD" {
		t.Fatalf("default = %+v %v", s, err)
	}
	_, err = e.wealth.Summary(context.Background(), uid, "EUR")
	var ve *auth.ValidationError
	if !errors.As(err, &ve) || ve.Fields[0] != (auth.FieldError{Field: "displayCurrency", Code: "INVALID"}) {
		t.Errorf("EUR: %v", err)
	}
}

func TestSummary_IgnoresArchivedAndOtherUsers(t *testing.T) {
	e := summaryEnv(t)
	ctx := context.Background()
	uid, other := newUser(t, e.pool, false, "IDR"), newUser(t, e.pool, false, "IDR")
	keep := wealth.CreateInput{Class: "GOLD", Name: "keep", Quantity: "1", CurrentPrice: "1000", QuoteCurrency: "IDR"}
	e.asset(t, uid, keep)
	gone := e.asset(t, uid, keep)
	e.asset(t, other, keep)
	e.wallet(t, other, "Theirs", "IDR", 9_999)
	if err := e.wealth.Archive(ctx, uid, gone.ID); err != nil {
		t.Fatal(err)
	}
	s, err := e.wealth.Summary(ctx, uid, "IDR")
	if err != nil || s.NetWorth.AmountMinor != 1_000 || len(s.Assets) != 1 {
		t.Fatalf("summary = %+v %v", s, err)
	}
}

// The account part of net worth must equal what GET /accounts reports, Pockets counted once and archived left out.
func TestSummary_AccountPartMatchesTheAccountList(t *testing.T) {
	e := summaryEnv(t)
	ctx := context.Background()
	uid := newUser(t, e.pool, false, "IDR")
	e.rate(t, "2026-12-17", "18412.5", now)

	e.wallet(t, uid, "Plain", "IDR", 1_000_001)
	usd := e.wallet(t, uid, "Bybit", "USD", 98_765)
	_ = usd
	w := e.wallet(t, uid, "Parent", "IDR", 0)
	for i, bal := range []int64{250_000, 125_000} {
		p, err := e.accounts.Create(ctx, uid, account.CreateInput{Name: []string{"P1", "P2"}[i], ParentID: &w.ID})
		if err != nil {
			t.Fatal(err)
		}
		e.exec(t, `UPDATE accounts SET balance_minor = $2 WHERE id = $1`, p.ID, bal)
	}
	e.wallet(t, uid, "Old", "IDR", 0)
	e.exec(t, `UPDATE accounts SET is_archived = true WHERE name = 'Old'`)

	list, err := e.accounts.List(ctx, uid, false)
	if err != nil || list.GrandTotal == nil {
		t.Fatalf("list = %+v %v", list, err)
	}
	s, err := e.wealth.Summary(ctx, uid, "IDR")
	if err != nil {
		t.Fatal(err)
	}
	if s.AccountsTotal != (wealth.Money{AmountMinor: list.GrandTotal.AmountMinor, Currency: "IDR"}) {
		t.Errorf("accounts part = %+v, GET /accounts grand total = %+v", s.AccountsTotal, *list.GrandTotal)
	}
	// 1,000,001 + 375,000 (Pockets, not the Wallet twice) + 987.65 x 18412.5 = 18,185,... converted on its own.
	r, _ := fx.ParseRate("18412.5")
	usdIDR, _ := fx.Convert(98_765, "USD", "IDR", r)
	if want := 1_000_001 + 375_000 + usdIDR; s.AccountsTotal.AmountMinor != want {
		t.Errorf("accounts part = %d, want %d", s.AccountsTotal.AmountMinor, want)
	}
}
