package report_test

import (
	"context"
	"testing"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
)

// rate stores one USD to IDR reference rate.
func (w *world) rate(t *testing.T, date, rate string) {
	t.Helper()
	if _, err := w.pool.Exec(context.Background(),
		`INSERT INTO fx_rates (base_currency, quote_currency, rate_date, rate, source) VALUES ('USD','IDR',$1,$2::numeric,'test')`, date, rate); err != nil {
		t.Fatal(err)
	}
}

// usdWallet is a tracking Wallet in dollars holding US$50.00, so expenses can be recorded; the opening balance is no flow.
func (w *world) usdWallet(t *testing.T) uuid.UUID {
	t.Helper()
	a, err := account.NewService(w.pool).Create(context.Background(), w.uid, account.CreateInput{
		Name: "Dollar", Type: "BANK", InstitutionName: "BCA", Currency: "USD", IsBudgeted: ptr(false), OpeningBalanceMinor: 5_000})
	if err != nil {
		t.Fatal(err)
	}
	return a.ID
}

// BR-35: a foreign journal takes the rate of the latest rate date on or before its local date, else the oldest rate.
func TestSummary_ForeignJournalRateByDate(t *testing.T) {
	cases := []struct {
		name, when   string
		approximated bool
		want         int64
	}{
		{"exact date", "2026-12-03T09:00:00+07:00", false, 165_000},
		{"nearest earlier", "2026-12-02T09:00:00+07:00", false, 160_000},
		{"later than the newest rate", "2026-12-10T09:00:00+07:00", false, 165_000},
		{"only a later rate", "2026-11-30T09:00:00+07:00", true, 160_000},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			w := newWorld(t)
			w.rate(t, "2026-12-01", "16000")
			w.rate(t, "2026-12-03", "16500")
			usd := w.wallet(t, "Dollar", "USD", false)
			w.income(t, usd, 1_000, c.when) // US$10.00
			s, err := w.reports.Summary(context.Background(), w.uid, "")
			if err != nil {
				t.Fatal(err)
			}
			if s.PeriodInflowMinor != c.want || s.Approximated != c.approximated || s.ForeignCurrencyExcluded || s.ExcludedJournalCount != 0 {
				t.Errorf("summary = %+v, want inflow %d approximated %v", s, c.want, c.approximated)
			}
		})
	}
}

// BR-35: with no rate at all the journal stays out and is counted, as before TKT-19.
func TestSummary_ForeignJournalNoRatesStaysExcluded(t *testing.T) {
	w := newWorld(t)
	usd := w.wallet(t, "Dollar", "USD", false)
	w.income(t, usd, 1_000, "2026-12-03T09:00:00+07:00")
	w.income(t, w.account, 50_000, "2026-12-03T09:00:00+07:00")
	s := w.summary(t)
	if s.PeriodInflowMinor != 50_000 || !s.ForeignCurrencyExcluded || s.ExcludedJournalCount != 1 || s.Approximated {
		t.Errorf("summary = %+v", s)
	}
}

// Each journal is converted and rounded on its own (BR-28), then summed: 2 x round(167.5) is 336, not round(335).
func TestCashflow_RoundsPerJournal(t *testing.T) {
	w := newWorld(t)
	w.rate(t, "2026-12-01", "16750")
	usd := w.usdWallet(t)
	w.income(t, usd, 1, "2026-12-02T09:00:00+07:00")
	w.income(t, usd, 1, "2026-12-02T10:00:00+07:00")
	w.spend(t, usd, uuid.Nil, 3, "2026-12-02T11:00:00+07:00") // 502.5 rounds half to even: 502
	cf, err := w.reports.Cashflow(context.Background(), w.uid, nil, day(t, "2026-12-01"), day(t, "2026-12-03"), "day")
	if err != nil {
		t.Fatal(err)
	}
	p := cf.Series[1]
	if p.InflowMinor != 336 || p.OutflowMinor != 502 || p.NetMinor != -166 || cf.Approximated || cf.ForeignCurrencyExcluded {
		t.Errorf("series = %+v", cf)
	}
}

// BR-24: a reversal counts by its original's type and date, so a voided foreign expense nets to zero.
func TestCashflow_ReversalOfForeignJournal(t *testing.T) {
	w := newWorld(t)
	w.rate(t, "2026-12-01", "16500")
	usd := w.usdWallet(t)
	gone := w.spend(t, usd, uuid.Nil, 500, "2026-12-03T09:00:00+07:00")
	w.spend(t, usd, uuid.Nil, 200, "2026-12-04T09:00:00+07:00")
	if _, err := w.ledger.Reverse(context.Background(), w.uid, idempotency.Key{}, gone); err != nil {
		t.Fatal(err)
	}
	s := w.summary(t)
	if s.PeriodOutflowMinor != 33_000 || s.ForeignCurrencyExcluded || s.ExcludedJournalCount != 0 {
		t.Errorf("summary = %+v", s)
	}
}

// With no rate a voided journal is not counted as excluded, the live one is (the count of D-81).
func TestSummary_ReversedForeignJournalNoRatesCountsLiveOnly(t *testing.T) {
	w := newWorld(t)
	usd := w.usdWallet(t)
	gone := w.spend(t, usd, uuid.Nil, 500, "2026-12-03T09:00:00+07:00")
	w.spend(t, usd, uuid.Nil, 200, "2026-12-04T09:00:00+07:00")
	if _, err := w.ledger.Reverse(context.Background(), w.uid, idempotency.Key{}, gone); err != nil {
		t.Fatal(err)
	}
	if s := w.summary(t); !s.ForeignCurrencyExcluded || s.ExcludedJournalCount != 1 {
		t.Errorf("summary = %+v", s)
	}
}

// displayCurrency USD: an IDR journal converts to dollars (1.650.000 / 16.500 = US$100,00), a USD one stays, and net worth follows.
func TestSummary_DisplayCurrencyUSD(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	w.rate(t, "2026-12-03", "16500")
	usd := w.wallet(t, "Dollar", "USD", false)
	w.income(t, w.account, 1_650_000, "2026-12-03T09:00:00+07:00")
	w.income(t, usd, 2_500, "2026-12-04T09:00:00+07:00")
	s, err := w.reports.Summary(ctx, w.uid, "USD")
	if err != nil {
		t.Fatal(err)
	}
	// Net worth: Rp 1.650.000 is US$100,00 and the Dollar wallet holds US$25,00.
	if s.Currency != "USD" || s.PeriodInflowMinor != 12_500 || s.NetWorthMinor != 12_500 || s.Approximated || s.ForeignCurrencyExcluded {
		t.Errorf("summary = %+v", s)
	}
	_, err = w.reports.Summary(ctx, w.uid, "EUR")
	wantFields(t, err, auth.FieldError{Field: "displayCurrency", Code: "UNSUPPORTED"})
}

// Net worth adds a foreign account at the latest rate (BR-32); with no rate it is left out and flagged.
func TestSummary_ForeignBalanceConvertedAtLatestRate(t *testing.T) {
	w := newWorld(t)
	w.rate(t, "2026-12-01", "16000")
	w.rate(t, "2026-12-10", "16500")
	w.income(t, w.account, 100_000, "2026-12-03T09:00:00+07:00")
	if _, err := account.NewService(w.pool).Create(context.Background(), w.uid, account.CreateInput{
		Name: "Dollar", Type: "BANK", InstitutionName: "BCA", Currency: "USD", IsBudgeted: ptr(false), OpeningBalanceMinor: 5_000}); err != nil {
		t.Fatal(err)
	}
	s := w.summary(t)
	if s.NetWorthMinor != 100_000+825_000 || s.ForeignCurrencyExcluded {
		t.Errorf("summary = %+v", s)
	}
}

// BR-35, BR-39: a foreign expense has no Budget, so it is "Unassigned" in the ratio.
func TestRatio_ForeignExpenseIsUnassigned(t *testing.T) {
	w := newWorld(t)
	w.rate(t, "2026-12-01", "16000")
	usd := w.usdWallet(t)
	food := w.budget(t, "Makan", "NEEDS")
	w.income(t, w.account, 1_000_000, "2026-12-02T09:00:00+07:00")
	w.move(t, food, 500_000, "2026-12-02T10:00:00+07:00")
	w.spend(t, w.account, food, 100_000, "2026-12-03T09:00:00+07:00")
	w.spend(t, usd, uuid.Nil, 1_000, "2026-12-03T09:00:00+07:00") // US$10 = 160.000
	r, err := w.reports.Ratio(context.Background(), w.uid)
	if err != nil {
		t.Fatal(err)
	}
	if r.UnassignedMinor != 160_000 || r.Kinds[0].SpentMinor != 100_000 || r.Kinds[0].ShareTenths != 1000 || r.ForeignCurrencyExcluded || r.Approximated {
		t.Errorf("ratio = %+v", r)
	}
}

// Another user's foreign journals and rates of use never reach this user's figures.
func TestForeignConversion_UserIsolation(t *testing.T) {
	a := newWorld(t)
	b := a.another(t)
	a.rate(t, "2026-12-01", "16000")
	usd := b.wallet(t, "Dollar", "USD", false)
	b.income(t, usd, 1_000, "2026-12-03T09:00:00+07:00")
	if s := a.summary(t); s.PeriodInflowMinor != 0 || s.ExcludedJournalCount != 0 || s.Approximated {
		t.Errorf("A summary = %+v", s)
	}
	if s := b.summary(t); s.PeriodInflowMinor != 160_000 || s.Approximated {
		t.Errorf("B summary = %+v", s)
	}
}

// approximated counts only journals that enter the figures: a voided foreign pair dated before the oldest rate nets to
// zero and does not set it.
func TestApproximated_VoidedPairDoesNotSetIt(t *testing.T) {
	w := newWorld(t)
	w.rate(t, "2026-12-01", "16500")
	usd := w.usdWallet(t)
	gone := w.spend(t, usd, uuid.Nil, 500, "2026-11-30T09:00:00+07:00")
	if _, err := w.ledger.Reverse(context.Background(), w.uid, idempotency.Key{}, gone); err != nil {
		t.Fatal(err)
	}
	w.spend(t, usd, uuid.Nil, 200, "2026-12-04T09:00:00+07:00")
	s := w.summary(t)
	if s.Approximated || s.PeriodOutflowMinor != 33_000 {
		t.Errorf("summary = %+v", s)
	}
}

// The cashflow sets approximated from a live journal that used the oldest rate.
func TestCashflow_ApproximatedFromOldestRate(t *testing.T) {
	w := newWorld(t)
	w.rate(t, "2026-12-01", "16000")
	usd := w.wallet(t, "Dollar", "USD", false)
	w.income(t, usd, 1_000, "2026-11-30T09:00:00+07:00")
	cf, err := w.reports.Cashflow(context.Background(), w.uid, nil, day(t, "2026-11-28"), day(t, "2026-12-02"), "day")
	if err != nil {
		t.Fatal(err)
	}
	if !cf.Approximated || cf.Series[2].InflowMinor != 160_000 {
		t.Errorf("cashflow = %+v", cf)
	}
}

// The ratio counts spending only: a foreign income on the oldest rate does not set approximated, a foreign expense does.
func TestRatio_ApproximatedOnlyFromExpenses(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	w.rate(t, "2026-12-01", "16000")
	usd := w.usdWallet(t)
	w.income(t, usd, 1_000, "2026-11-30T09:00:00+07:00")
	r, err := w.reports.Ratio(ctx, w.uid)
	if err != nil || r.Approximated {
		t.Fatalf("income only: %+v %v", r, err)
	}
	w.spend(t, usd, uuid.Nil, 1_000, "2026-11-30T10:00:00+07:00")
	r, err = w.reports.Ratio(ctx, w.uid)
	if err != nil || !r.Approximated || r.UnassignedMinor != 160_000 {
		t.Errorf("with expense: %+v %v", r, err)
	}
}

// INV-9: cells and Free Funds live on leaf accounts, so counting leaves only drops nothing when a Wallet has Pockets.
func TestSummary_FreeFundsOfPocketsEqualsWalletBefore(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	w.income(t, w.account, 1_000_000, "2026-12-01T09:00:00+07:00")
	before := w.summary(t).FreeFundsTotalMinor
	for _, name := range []string{"Liburan", "Darurat"} {
		if _, err := account.NewService(w.pool).Create(ctx, w.uid, account.CreateInput{Name: name, ParentID: &w.account}); err != nil {
			t.Fatal(err)
		}
	}
	var held int64
	err := w.pool.QueryRow(ctx, `SELECT COALESCE(sum(abs(c.balance_minor)), 0) FROM account_envelope_balances c
		WHERE c.user_id = $1 AND c.account_id = $2`, w.uid, w.account).Scan(&held)
	if err != nil || held != 0 {
		t.Fatalf("the Wallet still holds cells: %d %v", held, err)
	}
	if after := w.summary(t).FreeFundsTotalMinor; before != 1_000_000 || after != before {
		t.Errorf("free funds before %d, after %d, want 1000000 both", before, after)
	}
}

// A user with no foreign journal or account, and rates stored, gets the figures of base-currency data alone.
func TestSummary_NoForeignDataUnchangedWithRates(t *testing.T) {
	w := newWorld(t)
	w.rate(t, "2026-12-01", "16000")
	food := w.budget(t, "Makan", "NEEDS")
	w.income(t, w.account, 1_000_000, "2026-12-01T09:00:00+07:00")
	w.move(t, food, 300_000, "2026-12-01T10:00:00+07:00")
	w.spend(t, w.account, food, 100_000, "2026-12-02T09:00:00+07:00")
	w.spend(t, w.account, uuid.Nil, 50_000, "2026-12-03T09:00:00+07:00")
	s := w.summary(t)
	if s.NetWorthMinor != 850_000 || s.FreeFundsTotalMinor != 650_000 || s.PeriodInflowMinor != 1_000_000 || s.PeriodOutflowMinor != 150_000 ||
		s.Approximated || s.ForeignCurrencyExcluded || s.ExcludedJournalCount != 0 || s.Currency != "IDR" {
		t.Errorf("summary = %+v", s)
	}
	cf, err := w.reports.Cashflow(context.Background(), w.uid, nil, day(t, "2026-12-01"), day(t, "2026-12-03"), "day")
	if err != nil || cf.Approximated || cf.Series[0].InflowMinor != 1_000_000 || cf.Series[1].OutflowMinor != 100_000 || cf.Series[2].OutflowMinor != 50_000 {
		t.Errorf("cashflow = %+v %v", cf, err)
	}
	r, err := w.reports.Ratio(context.Background(), w.uid)
	if err != nil || r.Approximated || r.Kinds[0].SpentMinor != 100_000 || r.UnassignedMinor != 50_000 {
		t.Errorf("ratio = %+v %v", r, err)
	}
}
