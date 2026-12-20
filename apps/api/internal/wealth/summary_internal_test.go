package wealth

import (
	"errors"
	"fmt"
	"math/rand"
	"testing"
	"time"

	"github.com/radityawisnucn/simpul/apps/api/internal/fx"
)

var rateDate = time.Date(2026, 12, 17, 0, 0, 0, 0, time.UTC)

func ref(t *testing.T, rate string, stale bool) func() (fx.Reference, error) {
	t.Helper()
	r, err := fx.ParseRate(rate)
	if err != nil {
		t.Fatal(err)
	}
	return func() (fx.Reference, error) {
		return fx.Reference{Rate: r, Date: rateDate, FetchedAt: rateDate.Add(17 * time.Hour), Stale: stale}, nil
	}
}

func noRate() (fx.Reference, error) { return fx.Reference{}, fx.ErrNoRate }

func idr(n int64) Money { return Money{AmountMinor: n, Currency: "IDR"} }
func usd(n int64) Money { return Money{AmountMinor: n, Currency: "USD"} }

func asset(class, name string, value Money, cost *Money, pnl *Money) Asset {
	a := Asset{Class: class, Name: name, QuoteCurrency: value.Currency, Value: value, Cost: cost, PnL: pnl}
	if cost != nil {
		_, pct := PnL(value.AmountMinor, cost.AmountMinor)
		a.PnLPct = nilIfEmpty(pct)
	}
	return a
}

func withCost(class, name string, value, cost Money) Asset {
	p := Money{AmountMinor: value.AmountMinor - cost.AmountMinor, Currency: value.Currency}
	return asset(class, name, value, &cost, &p)
}

func TestCompute_OneCurrencyNeedsNoRate(t *testing.T) {
	s, err := compute("IDR", []Money{idr(1_000_000)}, []Asset{
		withCost("STOCK", "BBCA", idr(1_127_625), idr(1_000_000)),
		asset("DEBT", "KPR", idr(500_000), nil, nil),
	}, noRate)
	if err != nil {
		t.Fatal(err)
	}
	if s.Fx != nil {
		t.Errorf("fx = %+v, want nil when nothing is converted", s.Fx)
	}
	if s.AccountsTotal != idr(1_000_000) || s.TotalInvestments != idr(1_127_625) || s.Debts != idr(500_000) || s.NetWorth != idr(1_627_625) {
		t.Errorf("summary = %+v", s)
	}
}

func TestCompute_ConvertsEachItemThenSums(t *testing.T) {
	s, err := compute("IDR", []Money{idr(1_000_000), usd(1_234)}, []Asset{
		withCost("STOCK", "BBCA", idr(1_127_625), idr(1_000_000)),
		asset("CRYPTO", "BTC", usd(5_001), nil, nil), // 50.01 USD
		asset("DEBT", "Loan", usd(100), nil, nil),    // 1.00 USD
	}, ref(t, "18500.5", true))
	if err != nil {
		t.Fatal(err)
	}
	// 12.34 x 18500.5 = 228,296.17 -> 228,296; 50.01 x 18500.5 = 925,210.005 -> 925,210; 1.00 x 18500.5 = 18,500.5 -> 18,500 (tie, even)
	if s.AccountsTotal != idr(1_228_296) || s.TotalInvestments != idr(1_127_625+925_210) || s.Debts != idr(18_500) {
		t.Errorf("summary = %+v", s)
	}
	if s.NetWorth != idr(1_228_296+1_127_625+925_210-18_500) {
		t.Errorf("net worth = %+v", s.NetWorth)
	}
	want := FxStamp{Rate: "18500.5", RateDate: rateDate, FetchedAt: rateDate.Add(17 * time.Hour), Stale: true}
	if s.Fx == nil || *s.Fx != want {
		t.Errorf("fx = %+v, want %+v", s.Fx, want)
	}
}

func TestCompute_DisplayInUSD(t *testing.T) {
	s, err := compute("USD", []Money{idr(1_850_000)}, []Asset{asset("GOLD", "Antam", idr(925_000), nil, nil)}, ref(t, "18500", false))
	if err != nil {
		t.Fatal(err)
	}
	if s.AccountsTotal != usd(10_000) || s.TotalInvestments != usd(5_000) || s.NetWorth != usd(15_000) {
		t.Errorf("summary = %+v", s)
	}
}

func TestCompute_NeedingARateWithoutOneFails(t *testing.T) {
	_, err := compute("IDR", nil, []Asset{asset("CRYPTO", "BTC", usd(100), nil, nil)}, noRate)
	if !errors.Is(err, fx.ErrNoRate) {
		t.Errorf("err = %v, want ErrNoRate", err)
	}
}

func TestCompute_PnLPerAssetAndTotal(t *testing.T) {
	s, err := compute("IDR", nil, []Asset{
		withCost("STOCK", "BBCA", idr(1_100_000), idr(1_000_000)), // +100,000
		withCost("CRYPTO", "BTC", usd(5_001), usd(5_000)),         // +0.01 USD = 185.005 -> 185
		asset("STOCK", "NoCost", idr(777), nil, nil),
		withCost("DEBT", "Loan", idr(900), idr(1_000)), // debts carry no PnL
	}, ref(t, "18500", false))
	if err != nil {
		t.Fatal(err)
	}
	byName := map[string]SummaryAsset{}
	for _, a := range s.Assets {
		byName[a.Name] = a
	}
	if p := byName["BBCA"]; p.PnL == nil || *p.PnL != idr(100_000) || *p.PnLPct != "10.0" {
		t.Errorf("BBCA = %+v", p)
	}
	if p := byName["BTC"]; p.PnL == nil || *p.PnL != idr(185) || *p.PnLPct != "0.0" {
		t.Errorf("BTC = %+v", p)
	}
	if p := byName["NoCost"]; p.PnL != nil || p.PnLPct != nil {
		t.Errorf("NoCost = %+v, want null PnL", p)
	}
	if p := byName["Loan"]; p.PnL != nil || p.PnLPct != nil {
		t.Errorf("Loan = %+v, a debt has no PnL", p)
	}
	// Total: 100,000 + 185 over a cost of 1,000,000 + 925,000.
	if s.PnL == nil || s.PnL.Amount != idr(100_185) || s.PnL.Pct == nil || *s.PnL.Pct != "5.2" {
		t.Errorf("total pnl = %+v", s.PnL)
	}

	none, err := compute("IDR", nil, []Asset{asset("STOCK", "x", idr(5), nil, nil)}, noRate)
	if err != nil || none.PnL != nil {
		t.Errorf("without any cost the total is null: %+v %v", none.PnL, err)
	}
}

func TestCompute_AllocationExcludesDebts(t *testing.T) {
	s, err := compute("IDR", nil, []Asset{
		asset("GOLD", "a", idr(250), nil, nil), asset("STOCK", "b", idr(500), nil, nil),
		asset("STOCK", "c", idr(250), nil, nil), asset("DEBT", "d", idr(100), nil, nil),
	}, noRate)
	if err != nil {
		t.Fatal(err)
	}
	want := []Allocation{{Class: "STOCK", Value: idr(750), SharePct: "75.0"}, {Class: "GOLD", Value: idr(250), SharePct: "25.0"}}
	if len(s.Allocation) != 2 || s.Allocation[0] != want[0] || s.Allocation[1] != want[1] {
		t.Errorf("allocation = %+v", s.Allocation)
	}
	if s.Debts != idr(100) || s.TotalInvestments != idr(1_000) {
		t.Errorf("summary = %+v", s)
	}
}

func TestCompute_EmptyIsZero(t *testing.T) {
	s, err := compute("USD", nil, nil, noRate)
	if err != nil || s.NetWorth != usd(0) || s.Fx != nil || s.Allocation == nil || s.Assets == nil {
		t.Errorf("empty = %+v %v", s, err)
	}
}

// Net worth must equal the independently converted parts: every item converted and rounded, then summed (BR-32).
func TestCompute_NetWorthEqualsSumOfConvertedParts(t *testing.T) {
	rng := rand.New(rand.NewSource(7))
	cur := func() string { return []string{"IDR", "USD"}[rng.Intn(2)] }
	amount := func(c string) Money {
		if c == "IDR" {
			return idr(rng.Int63n(5_000_000_000))
		}
		return usd(rng.Int63n(50_000_000))
	}
	classes := []string{"STOCK", "CRYPTO", "MUTUAL_FUND", "GOLD", "DEPOSIT", "DEBT"}
	for i := 0; i < 200; i++ {
		rate := fmt.Sprintf("%d.%04d", 14_000+rng.Intn(6_000), rng.Intn(10_000))
		display := cur()
		var wallets []Money
		var assets []Asset
		for n := rng.Intn(6); n > 0; n-- {
			wallets = append(wallets, amount(cur()))
		}
		for n := rng.Intn(10); n > 0; n-- {
			assets = append(assets, asset(classes[rng.Intn(len(classes))], "x", amount(cur()), nil, nil))
		}
		s, err := compute(display, wallets, assets, ref(t, rate, false))
		if err != nil {
			t.Fatal(err)
		}

		r, _ := fx.ParseRate(rate)
		conv := func(m Money) int64 {
			v, err := fx.Convert(m.AmountMinor, m.Currency, display, r)
			if err != nil {
				t.Fatal(err)
			}
			return v
		}
		var want int64
		for _, w := range wallets {
			want += conv(w)
		}
		for _, a := range assets {
			if a.Class == "DEBT" {
				want -= conv(a.Value)
			} else {
				want += conv(a.Value)
			}
		}
		if s.NetWorth.AmountMinor != want || s.NetWorth.Currency != display {
			t.Fatalf("iteration %d: net worth = %+v, want %d %s", i, s.NetWorth, want, display)
		}
		if s.NetWorth.AmountMinor != s.AccountsTotal.AmountMinor+s.TotalInvestments.AmountMinor-s.Debts.AmountMinor {
			t.Fatalf("iteration %d: parts do not add up: %+v", i, s)
		}
		var alloc int64
		for _, a := range s.Allocation {
			alloc += a.Value.AmountMinor
		}
		if alloc != s.TotalInvestments.AmountMinor {
			t.Fatalf("iteration %d: allocation %d != investments %d", i, alloc, s.TotalInvestments.AmountMinor)
		}
	}
}
