package report_test

import (
	"context"
	"errors"
	"fmt"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/envelope"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/report"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

// world is one user in Jakarta (UTC+7), paid monthly on the 25th, on Wednesday 2026-12-16 10:00 local:
// the income period is 2026-11-25 to 2026-12-24.
type world struct {
	pool    *pgxpool.Pool
	ledger  *ledger.Service
	budgets *envelope.Service
	reports *report.Service
	uid     uuid.UUID
	account uuid.UUID
}

func at(t *testing.T, s string) time.Time {
	t.Helper()
	v, err := time.Parse(time.RFC3339, s)
	if err != nil {
		t.Fatal(err)
	}
	return v
}

func day(t *testing.T, s string) time.Time {
	t.Helper()
	v, err := time.Parse(time.DateOnly, s)
	if err != nil {
		t.Fatal(err)
	}
	return v
}

func newWorld(t *testing.T) *world {
	t.Helper()
	pool := testdb.New(t)
	now := at(t, "2026-12-16T10:00:00+07:00")
	clock := func() time.Time { return now }
	w := &world{pool: pool, ledger: ledger.NewService(pool, clock), budgets: envelope.NewService(pool, clock), reports: report.NewService(pool, clock)}
	err := pool.QueryRow(context.Background(), `INSERT INTO users
		(email, password_hash, display_name, is_onboarded, income_frequency, income_anchor, timezone, ratio_needs, ratio_wants, ratio_savings)
		VALUES ($1, 'x', 'User', true, 'MONTHLY', '2026-12-25', 'Asia/Jakarta', 50, 30, 20) RETURNING id`,
		fmt.Sprintf("u%s@example.com", uuid.NewString())).Scan(&w.uid)
	if err != nil {
		t.Fatal(err)
	}
	w.account = w.wallet(t, "Utama", "IDR", true)
	return w
}

func (w *world) wallet(t *testing.T, name, currency string, budgeted bool) uuid.UUID {
	t.Helper()
	a, err := account.NewService(w.pool).Create(context.Background(), w.uid, account.CreateInput{
		Name: name, Type: "BANK", InstitutionName: "BCA", Currency: currency, IsBudgeted: &budgeted,
	})
	if err != nil {
		t.Fatal(err)
	}
	return a.ID
}

func (w *world) budget(t *testing.T, name, kind string) uuid.UUID {
	t.Helper()
	e, err := w.budgets.Create(context.Background(), w.uid, envelope.CreateInput{Name: name, Kind: kind, Period: "NONE"})
	if err != nil {
		t.Fatal(err)
	}
	return e.ID
}

func (w *world) freeFunds(t *testing.T) uuid.UUID {
	t.Helper()
	l, err := w.budgets.List(context.Background(), w.uid, false)
	if err != nil || len(l.Items) == 0 {
		t.Fatalf("list: %v", err)
	}
	return l.Items[0].ID
}

func (w *world) income(t *testing.T, acc uuid.UUID, amount int64, when string) uuid.UUID {
	t.Helper()
	r, err := w.ledger.Income(context.Background(), w.uid, idempotency.Key{}, ledger.EntryInput{AccountID: acc, AmountMinor: amount, OccurredAt: at(t, when)})
	if err != nil {
		t.Fatalf("income: %v", err)
	}
	return r.Journal.ID
}

// spend is an expense from a Budget, or from Free Funds when env is uuid.Nil.
func (w *world) spend(t *testing.T, acc, env uuid.UUID, amount int64, when string) uuid.UUID {
	t.Helper()
	in := ledger.EntryInput{AccountID: acc, AmountMinor: amount, OccurredAt: at(t, when)}
	if env != uuid.Nil {
		in.EnvelopeID = &env
	}
	r, err := w.ledger.Expense(context.Background(), w.uid, idempotency.Key{}, in)
	if err != nil {
		t.Fatalf("expense: %v", err)
	}
	return r.Journal.ID
}

func (w *world) move(t *testing.T, to uuid.UUID, amount int64, when string) {
	t.Helper()
	_, err := w.ledger.EnvelopeTransfer(context.Background(), w.uid, idempotency.Key{}, ledger.EnvelopeTransferInput{
		AccountID: w.account, FromEnvelopeID: w.freeFunds(t), ToEnvelopeID: to, AmountMinor: amount, OccurredAt: at(t, when)})
	if err != nil {
		t.Fatalf("move: %v", err)
	}
}

func (w *world) summary(t *testing.T) report.Summary {
	t.Helper()
	s, err := w.reports.Summary(context.Background(), w.uid, "")
	if err != nil {
		t.Fatalf("summary: %v", err)
	}
	return s
}

func wantFields(t *testing.T, err error, want ...auth.FieldError) {
	t.Helper()
	var ve *auth.ValidationError
	if !errors.As(err, &ve) {
		t.Fatalf("want ValidationError, got %v", err)
	}
	if fmt.Sprint(ve.Fields) != fmt.Sprint(want) {
		t.Errorf("fields = %+v, want %+v", ve.Fields, want)
	}
}

// FR-RPT-01, BR-20, BR-21, BR-24, BR-35.
func TestSummary(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	food := w.budget(t, "Makan", "NEEDS")

	w.income(t, w.account, 10_000_000, "2026-12-01T09:00:00+07:00")
	w.move(t, food, 2_000_000, "2026-12-02T09:00:00+07:00")
	w.spend(t, w.account, food, 300_000, "2026-12-03T12:00:00+07:00")
	voided := w.spend(t, w.account, food, 400_000, "2026-12-04T12:00:00+07:00")
	if _, err := w.ledger.Reverse(ctx, w.uid, idempotency.Key{}, voided); err != nil {
		t.Fatal(err)
	}
	// An amend is a reversal plus a new journal: it counts once, at the new amount.
	edited := w.spend(t, w.account, food, 100_000, "2026-12-05T12:00:00+07:00")
	if _, err := w.ledger.Amend(ctx, w.uid, idempotency.Key{}, edited, ledger.AmendInput{
		AccountID: &w.account, EnvelopeID: &food, AmountMinor: 150_000, OccurredAt: at(t, "2026-12-05T12:00:00+07:00")}); err != nil {
		t.Fatal(err)
	}
	// Money inside the period but not flow: an adjustment.
	if _, err := w.ledger.Adjust(ctx, w.uid, idempotency.Key{}, w.account, ledger.AdjustInput{BalanceMinor: 9_000_000}); err != nil {
		t.Fatal(err)
	}
	// The last local minute before the period (23:59 on 24 Nov) is out, the first one (00:01 on 25 Nov) is in.
	w.income(t, w.account, 5_000_000, "2026-11-24T16:59:00Z")
	w.spend(t, w.account, uuid.Nil, 11_000, "2026-11-24T17:01:00Z")
	// A tracking account counts toward net worth and flow.
	tracking := w.wallet(t, "Bursa", "IDR", false)
	w.income(t, tracking, 1_000_000, "2026-12-10T09:00:00+07:00")

	s := w.summary(t)
	if s.Currency != "IDR" || s.Period.Start != day(t, "2026-11-25") || s.Period.End != day(t, "2026-12-24") {
		t.Errorf("currency/period = %s %v", s.Currency, s.Period)
	}
	// 10,000,000 and the 1,000,000 on the tracking account; the 5,000,000 of 24 Nov is before the period.
	if s.PeriodInflowMinor != 11_000_000 {
		t.Errorf("inflow = %d, want 11000000", s.PeriodInflowMinor)
	}
	// 300,000 + 150,000 + 11,000; the voided 400,000 and the amended 100,000 are gone.
	if s.PeriodOutflowMinor != 461_000 {
		t.Errorf("outflow = %d, want 461000", s.PeriodOutflowMinor)
	}
	var balances int64
	if err := w.pool.QueryRow(ctx, `SELECT sum(balance_minor) FROM accounts WHERE user_id = $1`, w.uid).Scan(&balances); err != nil {
		t.Fatal(err)
	}
	if s.NetWorthMinor != balances || s.NetWorthMinor <= 0 {
		t.Errorf("net worth = %d, want the account balances %d", s.NetWorthMinor, balances)
	}
	ff, _ := w.budgets.Current(ctx, w.uid)
	if s.FreeFundsTotalMinor != ff.FreeFundsTotalMinor {
		t.Errorf("free funds = %d, want %d", s.FreeFundsTotalMinor, ff.FreeFundsTotalMinor)
	}
	if s.ForeignCurrencyExcluded || s.ExcludedJournalCount != 0 {
		t.Errorf("foreign flags = %v %d", s.ForeignCurrencyExcluded, s.ExcludedJournalCount)
	}
}

func TestSummary_EmptyHistory(t *testing.T) {
	s := newWorld(t).summary(t)
	if s.NetWorthMinor != 0 || s.PeriodInflowMinor != 0 || s.PeriodOutflowMinor != 0 || s.FreeFundsTotalMinor != 0 {
		t.Errorf("summary = %+v", s)
	}
}

// A Pocket is counted, its Wallet (which holds nothing once it has one) is not counted twice.
func TestSummary_PocketsNotDoubleCounted(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	w.income(t, w.account, 1_000_000, "2026-12-01T09:00:00+07:00")
	if _, err := account.NewService(w.pool).Create(ctx, w.uid, account.CreateInput{Name: "Liburan", ParentID: &w.account}); err != nil {
		t.Fatal(err)
	}
	if got := w.summary(t).NetWorthMinor; got != 1_000_000 {
		t.Errorf("net worth = %d, want 1000000", got)
	}
}

// BR-35 until TKT-19: a USD journal is left out and flagged, an archived USD wallet adds nothing, and USD balances stay out of net worth.
func TestSummary_ForeignCurrencyExcluded(t *testing.T) {
	w := newWorld(t)
	usd := w.wallet(t, "Dollar", "USD", false)
	w.income(t, w.account, 1_000_000, "2026-12-01T09:00:00+07:00")
	w.income(t, usd, 5_000, "2026-12-02T09:00:00+07:00")
	gone := w.spend(t, usd, uuid.Nil, 100, "2026-12-03T09:00:00+07:00")
	w.spend(t, usd, uuid.Nil, 200, "2026-12-04T09:00:00+07:00")
	if _, err := w.ledger.Reverse(context.Background(), w.uid, idempotency.Key{}, gone); err != nil {
		t.Fatal(err)
	}
	s := w.summary(t)
	if s.PeriodInflowMinor != 1_000_000 || s.PeriodOutflowMinor != 0 || s.NetWorthMinor != 1_000_000 {
		t.Errorf("summary = %+v", s)
	}
	// The income and the 200 expense; the voided 100 is not counted.
	if !s.ForeignCurrencyExcluded || s.ExcludedJournalCount != 2 {
		t.Errorf("foreign = %v %d, want true 2", s.ForeignCurrencyExcluded, s.ExcludedJournalCount)
	}
}

func TestSummary_DisplayCurrency(t *testing.T) {
	w := newWorld(t)
	for _, c := range []string{"IDR", ""} {
		if s, err := w.reports.Summary(context.Background(), w.uid, c); err != nil || s.Currency != "IDR" {
			t.Errorf("%q: %v %v", c, s.Currency, err)
		}
	}
	_, err := w.reports.Summary(context.Background(), w.uid, "USD")
	wantFields(t, err, auth.FieldError{Field: "displayCurrency", Code: "UNSUPPORTED"})
}

func TestCashflow(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	food := w.budget(t, "Makan", "NEEDS")
	w.income(t, w.account, 10_000_000, "2026-12-01T09:00:00+07:00") // Tuesday
	w.move(t, food, 1_000_000, "2026-12-01T10:00:00+07:00")
	w.spend(t, w.account, food, 20_000, "2026-12-02T09:00:00+07:00")
	w.spend(t, w.account, food, 30_000, "2026-12-07T23:30:00+07:00") // Monday, late evening
	w.spend(t, w.account, food, 40_000, "2026-12-07T16:30:00Z")      // 23:30 in Jakarta: still the 7th
	w.spend(t, w.account, food, 50_000, "2026-12-07T17:30:00Z")      // 00:30 on the 8th
	voided := w.spend(t, w.account, food, 60_000, "2026-12-09T09:00:00+07:00")
	if _, err := w.ledger.Reverse(ctx, w.uid, idempotency.Key{}, voided); err != nil {
		t.Fatal(err)
	}

	cf, err := w.reports.Cashflow(ctx, w.uid, day(t, "2026-11-30"), day(t, "2026-12-09"), "day")
	if err != nil {
		t.Fatal(err)
	}
	if len(cf.Series) != 10 || cf.Series[0].Start != day(t, "2026-11-30") || cf.Series[9].Start != day(t, "2026-12-09") {
		t.Fatalf("series = %+v", cf.Series)
	}
	want := map[string][2]int64{"2026-12-01": {10_000_000, 0}, "2026-12-02": {0, 20_000}, "2026-12-07": {0, 70_000}, "2026-12-08": {0, 50_000}}
	for _, p := range cf.Series {
		k := p.Start.Format(time.DateOnly)
		if p.InflowMinor != want[k][0] || p.OutflowMinor != want[k][1] || p.NetMinor != p.InflowMinor-p.OutflowMinor {
			t.Errorf("%s = %+v, want %v", k, p, want[k])
		}
	}

	// Weeks start on Monday and the first bucket may begin before `from`.
	cf, err = w.reports.Cashflow(ctx, w.uid, day(t, "2026-12-02"), day(t, "2026-12-09"), "week")
	if err != nil {
		t.Fatal(err)
	}
	if len(cf.Series) != 2 || cf.Series[0].Start != day(t, "2026-11-30") || cf.Series[1].Start != day(t, "2026-12-07") {
		t.Fatalf("weeks = %+v", cf.Series)
	}
	// The 1st is before `from`, so the first week holds the 2nd only.
	if cf.Series[0].InflowMinor != 0 || cf.Series[0].OutflowMinor != 20_000 || cf.Series[1].OutflowMinor != 120_000 {
		t.Errorf("weeks = %+v", cf.Series)
	}

	cf, err = w.reports.Cashflow(ctx, w.uid, day(t, "2026-10-15"), day(t, "2026-12-31"), "month")
	if err != nil {
		t.Fatal(err)
	}
	if len(cf.Series) != 3 || cf.Series[0].Start != day(t, "2026-10-01") || cf.Series[2].Start != day(t, "2026-12-01") ||
		cf.Series[1].InflowMinor != 0 || cf.Series[2].InflowMinor != 10_000_000 || cf.Series[2].OutflowMinor != 140_000 {
		t.Errorf("months = %+v", cf.Series)
	}
}

func TestCashflow_EmptyHistoryIsZerosNotNull(t *testing.T) {
	w := newWorld(t)
	cf, err := w.reports.Cashflow(context.Background(), w.uid, day(t, "2026-12-01"), day(t, "2026-12-03"), "day")
	if err != nil || len(cf.Series) != 3 || cf.Series[1].NetMinor != 0 {
		t.Fatalf("cashflow = %+v %v", cf, err)
	}
}

func TestCashflow_Validation(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	a, b := day(t, "2026-12-10"), day(t, "2026-12-01")
	_, err := w.reports.Cashflow(ctx, w.uid, a, b, "day")
	wantFields(t, err, auth.FieldError{Field: "to", Code: "BEFORE_FROM"})
	_, err = w.reports.Cashflow(ctx, w.uid, day(t, "2025-11-30"), day(t, "2026-12-01"), "day")
	wantFields(t, err, auth.FieldError{Field: "to", Code: "RANGE_TOO_LONG"})
	_, err = w.reports.Cashflow(ctx, w.uid, b, a, "hour")
	wantFields(t, err, auth.FieldError{Field: "granularity", Code: "INVALID"})
	// 366 days is the longest range, both ends included.
	if _, err = w.reports.Cashflow(ctx, w.uid, day(t, "2026-01-01"), day(t, "2027-01-02"), "day"); err == nil {
		t.Error("367 days must be refused")
	}
	if _, err = w.reports.Cashflow(ctx, w.uid, day(t, "2026-01-01"), day(t, "2027-01-01"), "day"); err != nil {
		t.Errorf("366 days: %v", err)
	}
}

// BR-39.
func TestRatio(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	needs, wants, save := w.budget(t, "Makan", "NEEDS"), w.budget(t, "Hobi", "WANTS"), w.budget(t, "Darurat", "SAVINGS")
	w.income(t, w.account, 10_000_000, "2026-12-01T09:00:00+07:00")
	for _, e := range []uuid.UUID{needs, wants, save} {
		w.move(t, e, 1_000_000, "2026-12-01T10:00:00+07:00")
	}
	w.spend(t, w.account, needs, 500_000, "2026-12-02T09:00:00+07:00")
	w.spend(t, w.account, wants, 200_000, "2026-12-02T09:00:00+07:00")
	w.spend(t, w.account, save, 300_000, "2026-12-02T09:00:00+07:00")
	w.spend(t, w.account, uuid.Nil, 5_000_000, "2026-12-03T09:00:00+07:00") // Free Funds: unassigned, not in the shares
	voided := w.spend(t, w.account, wants, 700_000, "2026-12-04T09:00:00+07:00")
	if _, err := w.ledger.Reverse(ctx, w.uid, idempotency.Key{}, voided); err != nil {
		t.Fatal(err)
	}
	w.spend(t, w.account, needs, 1_000, "2026-11-20T09:00:00+07:00") // before the period

	r, err := w.reports.Ratio(ctx, w.uid)
	if err != nil {
		t.Fatal(err)
	}
	if r.UnassignedMinor != 5_000_000 || r.Period.Start != day(t, "2026-11-25") || len(r.Kinds) != 3 {
		t.Fatalf("ratio = %+v", r)
	}
	for i, want := range []report.KindShare{
		{Kind: "NEEDS", SpentMinor: 500_000, ShareTenths: 500, TargetPercent: 50},
		{Kind: "WANTS", SpentMinor: 200_000, ShareTenths: 200, TargetPercent: 30},
		{Kind: "SAVINGS", SpentMinor: 300_000, ShareTenths: 300, TargetPercent: 20},
	} {
		if r.Kinds[i] != want {
			t.Errorf("kind %d = %+v, want %+v", i, r.Kinds[i], want)
		}
	}
}

func TestRatio_RoundsHalfEvenInIntegers(t *testing.T) {
	w := newWorld(t)
	food, fun := w.budget(t, "Makan", "NEEDS"), w.budget(t, "Hobi", "WANTS")
	w.income(t, w.account, 10_000_000, "2026-12-01T09:00:00+07:00")
	w.move(t, food, 1_000_000, "2026-12-01T10:00:00+07:00")
	w.move(t, fun, 1_000_000, "2026-12-01T10:00:00+07:00")
	// 1 of 3: 333.33 tenths -> 333; 2 of 3: 666.67 -> 667.
	w.spend(t, w.account, food, 100, "2026-12-02T09:00:00+07:00")
	w.spend(t, w.account, fun, 200, "2026-12-02T09:00:00+07:00")
	r, err := w.reports.Ratio(context.Background(), w.uid)
	if err != nil || r.Kinds[0].ShareTenths != 333 || r.Kinds[1].ShareTenths != 667 || r.Kinds[2].ShareTenths != 0 {
		t.Fatalf("ratio = %+v %v", r.Kinds, err)
	}
	// Exact halves go to the even tenth: 0.5 -> 0, 1.5 -> 2, 2.5 -> 2, 3.5 -> 4.
	for _, c := range []struct{ part, total, want int64 }{{1, 2000, 0}, {3, 2000, 2}, {5, 2000, 2}, {7, 2000, 4}, {0, 0, 0}} {
		if got := report.ShareTenths(c.part, c.total); got != c.want {
			t.Errorf("ShareTenths(%d, %d) = %d, want %d", c.part, c.total, got, c.want)
		}
	}
}

func TestRatio_NoSpendingIsZeroShares(t *testing.T) {
	w := newWorld(t)
	r, err := w.reports.Ratio(context.Background(), w.uid)
	if err != nil || len(r.Kinds) != 3 || r.UnassignedMinor != 0 {
		t.Fatalf("ratio = %+v %v", r, err)
	}
	for _, k := range r.Kinds {
		if k.SpentMinor != 0 || k.ShareTenths != 0 {
			t.Errorf("kind = %+v", k)
		}
	}
}
