package report_test

import (
	"cmp"
	"context"
	"errors"
	"fmt"
	"slices"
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
	w.uid = newUser(t, pool)
	w.account = w.wallet(t, "Utama", "IDR", true)
	return w
}

func newUser(t *testing.T, pool *pgxpool.Pool) uuid.UUID {
	t.Helper()
	var id uuid.UUID
	err := pool.QueryRow(context.Background(), `INSERT INTO users
		(email, password_hash, display_name, is_onboarded, income_frequency, income_anchor, timezone, ratio_needs, ratio_wants, ratio_savings)
		VALUES ($1, 'x', 'User', true, 'MONTHLY', '2026-12-25', 'Asia/Jakarta', 50, 30, 20) RETURNING id`,
		fmt.Sprintf("u%s@example.com", uuid.NewString())).Scan(&id)
	if err != nil {
		t.Fatal(err)
	}
	return id
}

// another is a second user of the same database, with a funded Wallet.
func (w *world) another(t *testing.T) *world {
	t.Helper()
	b := *w
	b.uid = newUser(t, w.pool)
	b.account = b.wallet(t, "Lain", "IDR", true)
	return &b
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
	_, err := w.reports.Summary(context.Background(), w.uid, "EUR")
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

	cf, err := w.reports.Cashflow(ctx, w.uid, nil, day(t, "2026-11-30"), day(t, "2026-12-09"), "day")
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
	cf, err = w.reports.Cashflow(ctx, w.uid, nil, day(t, "2026-12-02"), day(t, "2026-12-09"), "week")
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

	cf, err = w.reports.Cashflow(ctx, w.uid, nil, day(t, "2026-10-15"), day(t, "2026-12-31"), "month")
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
	cf, err := w.reports.Cashflow(context.Background(), w.uid, nil, day(t, "2026-12-01"), day(t, "2026-12-03"), "day")
	if err != nil || len(cf.Series) != 3 || cf.Series[1].NetMinor != 0 {
		t.Fatalf("cashflow = %+v %v", cf, err)
	}
}

func TestCashflow_Validation(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	a, b := day(t, "2026-12-10"), day(t, "2026-12-01")
	_, err := w.reports.Cashflow(ctx, w.uid, nil, a, b, "day")
	wantFields(t, err, auth.FieldError{Field: "to", Code: "BEFORE_FROM"})
	_, err = w.reports.Cashflow(ctx, w.uid, nil, day(t, "2025-11-30"), day(t, "2026-12-01"), "day")
	wantFields(t, err, auth.FieldError{Field: "to", Code: "RANGE_TOO_LONG"})
	_, err = w.reports.Cashflow(ctx, w.uid, nil, b, a, "hour")
	wantFields(t, err, auth.FieldError{Field: "granularity", Code: "INVALID"})
	// 366 days is the longest range, both ends included.
	if _, err = w.reports.Cashflow(ctx, w.uid, nil, day(t, "2026-01-01"), day(t, "2027-01-02"), "day"); err == nil {
		t.Error("367 days must be refused")
	}
	if _, err = w.reports.Cashflow(ctx, w.uid, nil, day(t, "2026-01-01"), day(t, "2027-01-01"), "day"); err != nil {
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
	// The 1,000,000 moved into Darurat, whatever was bought from it since.
	for i, want := range []report.KindShare{
		{Kind: "NEEDS", SpentMinor: 500_000, ShareTenths: 294, TargetPercent: 50},
		{Kind: "WANTS", SpentMinor: 200_000, ShareTenths: 118, TargetPercent: 30},
		{Kind: "SAVINGS", SpentMinor: 1_000_000, ShareTenths: 588, TargetPercent: 20},
	} {
		if r.Kinds[i] != want {
			t.Errorf("kind %d = %+v, want %+v", i, r.Kinds[i], want)
		}
	}
}

// BR-39: the SAVINGS row is what was set aside, not what was spent.
func TestRatio_SavingsAreWhatWasSetAside(t *testing.T) {
	const when = "2026-12-02T09:00:00+07:00"
	allocate := func(t *testing.T, w *world, to uuid.UUID, amount int64, at time.Time) uuid.UUID {
		t.Helper()
		j, err := w.ledger.AllocateJournal(t.Context(), w.uid, idempotency.Key{}, ledger.AllocateInput{
			AccountID: w.account, OccurredAt: at, Lines: []ledger.AllocationLine{{EnvelopeID: to, AmountMinor: amount}}})
		if err != nil {
			t.Fatalf("allocate: %v", err)
		}
		return j.ID
	}
	shift := func(t *testing.T, w *world, from, to uuid.UUID, amount int64) {
		t.Helper()
		if _, err := w.ledger.EnvelopeTransfer(t.Context(), w.uid, idempotency.Key{}, ledger.EnvelopeTransferInput{
			AccountID: w.account, FromEnvelopeID: from, ToEnvelopeID: to, AmountMinor: amount, OccurredAt: at(t, when)}); err != nil {
			t.Fatalf("envelope transfer: %v", err)
		}
	}
	reverse := func(t *testing.T, w *world, id uuid.UUID) {
		t.Helper()
		if _, err := w.ledger.Reverse(t.Context(), w.uid, idempotency.Key{}, id); err != nil {
			t.Fatalf("reverse: %v", err)
		}
	}

	// Every case starts with 400,000 set aside in this period and 5,000,000 in the last one.
	for _, c := range []struct {
		name string
		do   func(t *testing.T, w *world, goal, other uuid.UUID)
		want int64
	}{
		{"an allocation counts", func(*testing.T, *world, uuid.UUID, uuid.UUID) {}, 400_000},
		{"a voided allocation does not", func(t *testing.T, w *world, goal, _ uuid.UUID) {
			reverse(t, w, allocate(t, w, goal, 90_000, at(t, when)))
		}, 400_000},
		{"a transfer from Free Funds counts", func(t *testing.T, w *world, goal, _ uuid.UUID) {
			shift(t, w, w.freeFunds(t), goal, 50_000)
		}, 450_000},
		{"goal to goal nets to zero", func(t *testing.T, w *world, goal, other uuid.UUID) {
			shift(t, w, goal, other, 300_000)
		}, 400_000},
		{"a goal carried to another Wallet nets to zero", func(t *testing.T, w *world, goal, _ uuid.UUID) {
			if _, err := w.ledger.AccountTransfer(t.Context(), w.uid, idempotency.Key{}, ledger.AccountTransferInput{
				FromAccountID: w.account, FromEnvelopeID: &goal, ToAccountID: w.wallet(t, "Kedua", "IDR", true),
				AmountMinor: 250_000, OccurredAt: at(t, when)}); err != nil {
				t.Fatal(err)
			}
		}, 400_000},
		{"taking money out lowers it", func(t *testing.T, w *world, goal, _ uuid.UUID) {
			shift(t, w, goal, w.freeFunds(t), 150_000)
		}, 250_000},
		{"never below zero", func(t *testing.T, w *world, goal, _ uuid.UUID) {
			shift(t, w, goal, w.freeFunds(t), 1_000_000)
		}, 0},
		{"an expense from a goal counts nowhere", func(t *testing.T, w *world, goal, _ uuid.UUID) {
			w.spend(t, w.account, goal, 120_000, when)
		}, 400_000},
		{"nor does a voided one", func(t *testing.T, w *world, goal, _ uuid.UUID) {
			reverse(t, w, w.spend(t, w.account, goal, 120_000, when))
		}, 400_000},
		{"another user's savings do not count", func(t *testing.T, w *world, _, _ uuid.UUID) {
			b := w.another(t)
			b.income(t, b.account, 1_000_000, when)
			allocate(t, b, b.budget(t, "Darurat", "SAVINGS"), 700_000, at(t, when))
		}, 400_000},
	} {
		t.Run(c.name, func(t *testing.T) {
			w := newWorld(t)
			food, goal, other := w.budget(t, "Makan", "NEEDS"), w.budget(t, "Darurat", "SAVINGS"), w.budget(t, "Liburan", "SAVINGS")
			w.income(t, w.account, 10_000_000, "2026-11-20T09:00:00+07:00")
			allocate(t, w, goal, 5_000_000, at(t, "2026-11-24T23:59:00+07:00")) // the last minute of the last period
			allocate(t, w, goal, 400_000, at(t, "2026-11-25T00:00:00+07:00"))
			w.spend(t, w.account, food, 100_000, when)
			c.do(t, w, goal, other)

			r, err := w.reports.Ratio(t.Context(), w.uid)
			if err != nil {
				t.Fatal(err)
			}
			if got := r.Kinds[2]; got.SpentMinor != c.want || got.ShareTenths != report.ShareTenths(c.want, c.want+100_000) {
				t.Errorf("SAVINGS = %+v, want %d", got, c.want)
			}
			if r.Kinds[0].SpentMinor != 100_000 || r.Kinds[1].SpentMinor != 0 || r.UnassignedMinor != 0 {
				t.Errorf("the rest = %+v, unassigned %d", r.Kinds[:2], r.UnassignedMinor)
			}
		})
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

// BR-35: voided income nets out, and transfers, allocations and opening balances are no flow, in summary and cashflow.
func TestFlow_VoidedIncomeAndNonFlowJournals(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	food := w.budget(t, "Makan", "NEEDS")
	w.income(t, w.account, 1_000_000, "2026-12-02T09:00:00+07:00")
	voided := w.income(t, w.account, 500_000, "2026-12-02T10:00:00+07:00")
	if _, err := w.ledger.Reverse(ctx, w.uid, idempotency.Key{}, voided); err != nil {
		t.Fatal(err)
	}
	tracking := w.wallet(t, "Bursa", "IDR", false)
	if _, err := w.ledger.AccountTransfer(ctx, w.uid, idempotency.Key{}, ledger.AccountTransferInput{
		FromAccountID: w.account, ToAccountID: tracking, AmountMinor: 200_000, OccurredAt: at(t, "2026-12-02T11:00:00+07:00")}); err != nil {
		t.Fatal(err)
	}
	if _, err := w.ledger.AllocateJournal(ctx, w.uid, idempotency.Key{}, ledger.AllocateInput{
		AccountID: w.account, OccurredAt: at(t, "2026-12-02T12:00:00+07:00"), Lines: []ledger.AllocationLine{{EnvelopeID: food, AmountMinor: 100_000}}}); err != nil {
		t.Fatal(err)
	}
	if _, err := account.NewService(w.pool).Create(ctx, w.uid, account.CreateInput{
		Name: "Baru", Type: "BANK", InstitutionName: "BCA", Currency: "IDR", IsBudgeted: ptr(true), OpeningBalanceMinor: 300_000}); err != nil {
		t.Fatal(err)
	}

	if s := w.summary(t); s.PeriodInflowMinor != 1_000_000 || s.PeriodOutflowMinor != 0 {
		t.Errorf("summary = %d in, %d out, want 1000000 in, 0 out", s.PeriodInflowMinor, s.PeriodOutflowMinor)
	}
	cf, err := w.reports.Cashflow(ctx, w.uid, nil, day(t, "2026-11-25"), day(t, "2026-12-24"), "month")
	if err != nil || len(cf.Series) != 2 {
		t.Fatalf("cashflow = %+v %v", cf, err)
	}
	// 25 to 30 November hold nothing; December holds the income.
	if cf.Series[0].InflowMinor != 0 || cf.Series[1].InflowMinor != 1_000_000 || cf.Series[1].OutflowMinor != 0 {
		t.Errorf("series = %+v", cf.Series)
	}
}

func ptr[T any](v T) *T { return &v }

// An amend is a reversal and a new journal: cashflow and ratio count the new amount once.
func TestAmend_CountsOnceInCashflowAndRatio(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	food := w.budget(t, "Makan", "NEEDS")
	w.income(t, w.account, 1_000_000, "2026-12-01T09:00:00+07:00")
	w.move(t, food, 500_000, "2026-12-01T10:00:00+07:00")
	id := w.spend(t, w.account, food, 100_000, "2026-12-05T12:00:00+07:00")
	if _, err := w.ledger.Amend(ctx, w.uid, idempotency.Key{}, id, ledger.AmendInput{
		AccountID: &w.account, EnvelopeID: &food, AmountMinor: 150_000, OccurredAt: at(t, "2026-12-06T12:00:00+07:00")}); err != nil {
		t.Fatal(err)
	}
	cf, err := w.reports.Cashflow(ctx, w.uid, nil, day(t, "2026-12-05"), day(t, "2026-12-06"), "day")
	if err != nil || cf.Series[0].OutflowMinor != 0 || cf.Series[1].OutflowMinor != 150_000 {
		t.Fatalf("cashflow = %+v %v", cf.Series, err)
	}
	r, err := w.reports.Ratio(ctx, w.uid)
	if err != nil || r.Kinds[0].SpentMinor != 150_000 || r.Kinds[0].ShareTenths != 1000 {
		t.Fatalf("ratio = %+v %v", r.Kinds, err)
	}
}

// D-81: a USD journal and a USD balance are flagged in every report that leaves them out.
func TestForeignFlag_AllReports(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	usd := w.wallet(t, "Dollar", "USD", false)
	w.income(t, usd, 5_000, "2026-12-02T09:00:00+07:00")
	w.spend(t, usd, uuid.Nil, 100, "2026-12-03T09:00:00+07:00")

	cf, err := w.reports.Cashflow(ctx, w.uid, nil, day(t, "2026-12-01"), day(t, "2026-12-05"), "day")
	if err != nil || !cf.ForeignCurrencyExcluded || cf.ExcludedJournalCount != 2 {
		t.Errorf("cashflow = %v %d %v", cf.ForeignCurrencyExcluded, cf.ExcludedJournalCount, err)
	}
	r, err := w.reports.Ratio(ctx, w.uid)
	if err != nil || !r.ForeignCurrencyExcluded || r.ExcludedJournalCount != 2 || r.UnassignedMinor != 0 {
		t.Errorf("ratio = %v %d %d %v", r.ForeignCurrencyExcluded, r.ExcludedJournalCount, r.UnassignedMinor, err)
	}
	// Outside the range the journals are not counted.
	cf, err = w.reports.Cashflow(ctx, w.uid, nil, day(t, "2026-12-10"), day(t, "2026-12-12"), "day")
	if err != nil || cf.ForeignCurrencyExcluded || cf.ExcludedJournalCount != 0 {
		t.Errorf("cashflow elsewhere = %v %d %v", cf.ForeignCurrencyExcluded, cf.ExcludedJournalCount, err)
	}
}

// A foreign account holding money is dropped from net worth, so the summary flags it even with no foreign journal in the period.
func TestSummary_ForeignBalanceWithoutJournalsIsFlagged(t *testing.T) {
	w := newWorld(t)
	if _, err := account.NewService(w.pool).Create(context.Background(), w.uid, account.CreateInput{
		Name: "Dollar", Type: "BANK", InstitutionName: "BCA", Currency: "USD", IsBudgeted: ptr(false), OpeningBalanceMinor: 5_000}); err != nil {
		t.Fatal(err)
	}
	s := w.summary(t)
	if !s.ForeignCurrencyExcluded || s.ExcludedJournalCount != 0 || s.NetWorthMinor != 0 {
		t.Errorf("summary = %+v", s)
	}
	if empty := newWorld(t).summary(t); empty.ForeignCurrencyExcluded {
		t.Error("an empty USD wallet or none must not set the flag")
	}
}

// A reversal dated in the period for an expense of an earlier one nets a kind below zero; it counts as zero.
func TestRatio_NegativeNetCountsAsZero(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	food := w.budget(t, "Makan", "NEEDS")
	w.income(t, w.account, 1_000_000, "2026-11-01T09:00:00+07:00")
	w.move(t, food, 500_000, "2026-11-01T10:00:00+07:00")
	old := w.spend(t, w.account, food, 100_000, "2026-11-02T12:00:00+07:00")
	oldFree := w.spend(t, w.account, uuid.Nil, 50_000, "2026-11-02T12:00:00+07:00")
	for _, c := range []struct {
		orig uuid.UUID
		env  *uuid.UUID
		amt  int64
	}{{old, &food, 100_000}, {oldFree, nil, 50_000}} {
		var rev uuid.UUID
		if err := w.pool.QueryRow(ctx, `INSERT INTO journal_entries (user_id, type, occurred_at, reversal_of)
			VALUES ($1, 'REVERSAL', $2, $3) RETURNING id`, w.uid, at(t, "2026-12-02T09:00:00+07:00"), c.orig).Scan(&rev); err != nil {
			t.Fatal(err)
		}
		env := c.env
		if env == nil {
			ff := w.freeFunds(t)
			env = &ff
		}
		if _, err := w.pool.Exec(ctx, `INSERT INTO postings (journal_id, user_id, account_id, envelope_id, amount_minor, currency, occurred_at)
			VALUES ($1, $2, $3, $4, $5, 'IDR', $6)`, rev, w.uid, w.account, env, c.amt, at(t, "2026-12-02T09:00:00+07:00")); err != nil {
			t.Fatal(err)
		}
	}
	r, err := w.reports.Ratio(ctx, w.uid)
	if err != nil {
		t.Fatal(err)
	}
	if r.Kinds[0].SpentMinor != 0 || r.Kinds[0].ShareTenths != 0 || r.UnassignedMinor != 0 {
		t.Errorf("ratio = %+v unassigned %d", r.Kinds, r.UnassignedMinor)
	}
}

// BR-20 with a timezone behind UTC: 04:30Z on 25 Nov is still 24 Nov in New York, 05:30Z is the 25th.
func TestSummary_TimezoneBehindUTC(t *testing.T) {
	w := newWorld(t)
	if _, err := w.pool.Exec(context.Background(), `UPDATE users SET timezone = 'America/New_York' WHERE id = $1`, w.uid); err != nil {
		t.Fatal(err)
	}
	w.income(t, w.account, 700_000, "2026-11-25T04:30:00Z")
	w.income(t, w.account, 30_000, "2026-11-25T05:30:00Z")
	s := w.summary(t)
	if s.Period.Start != day(t, "2026-11-25") || s.PeriodInflowMinor != 30_000 {
		t.Errorf("summary = %v %d, want the period from 25 Nov and 30000 inflow", s.Period, s.PeriodInflowMinor)
	}
	cf, err := w.reports.Cashflow(context.Background(), w.uid, nil, day(t, "2026-11-24"), day(t, "2026-11-25"), "day")
	if err != nil || cf.Series[0].InflowMinor != 700_000 || cf.Series[1].InflowMinor != 30_000 {
		t.Errorf("cashflow = %+v %v", cf.Series, err)
	}
}

// Every endpoint reads the user's own journals only.
func TestUserIsolation(t *testing.T) {
	a := newWorld(t)
	ctx := context.Background()
	b := a.another(t)
	food := b.budget(t, "Makan", "WANTS")
	b.income(t, b.account, 9_000_000, "2026-12-02T09:00:00+07:00")
	b.move(t, food, 1_000_000, "2026-12-02T10:00:00+07:00")
	b.spend(t, b.account, food, 400_000, "2026-12-03T09:00:00+07:00")
	b.spend(t, b.account, uuid.Nil, 70_000, "2026-12-03T09:00:00+07:00")
	usd := b.wallet(t, "Dollar", "USD", false)
	b.income(t, usd, 100, "2026-12-03T09:00:00+07:00")

	if s := a.summary(t); s.NetWorthMinor != 0 || s.PeriodInflowMinor != 0 || s.PeriodOutflowMinor != 0 || s.FreeFundsTotalMinor != 0 || s.ForeignCurrencyExcluded {
		t.Errorf("A summary = %+v", s)
	}
	cf, err := a.reports.Cashflow(ctx, a.uid, nil, day(t, "2026-12-01"), day(t, "2026-12-05"), "day")
	if err != nil || cf.ForeignCurrencyExcluded {
		t.Fatal(err)
	}
	for _, p := range cf.Series {
		if p.InflowMinor != 0 || p.OutflowMinor != 0 {
			t.Errorf("A cashflow = %+v", p)
		}
	}
	r, err := a.reports.Ratio(ctx, a.uid)
	if err != nil || r.UnassignedMinor != 0 || r.Kinds[1].SpentMinor != 0 || r.ForeignCurrencyExcluded {
		t.Errorf("A ratio = %+v %v", r, err)
	}
	// B sees its own.
	if s := b.summary(t); s.PeriodInflowMinor != 9_000_000 || s.PeriodOutflowMinor != 470_000 || !s.ForeignCurrencyExcluded {
		t.Errorf("B summary = %+v", s)
	}
	if r, _ := b.reports.Ratio(ctx, b.uid); r.Kinds[1].SpentMinor != 400_000 || r.UnassignedMinor != 70_000 {
		t.Errorf("B ratio = %+v", r)
	}
}

func (w *world) categorise(t *testing.T, journal uuid.UUID, code string) {
	t.Helper()
	if _, err := w.pool.Exec(context.Background(),
		`UPDATE journal_entries SET category_id = (SELECT id FROM categories WHERE code = $2) WHERE id = $1`, journal, code); err != nil {
		t.Fatal(err)
	}
}

// BR-49: spending per category, largest first, voided spending netted out under the category of its original.
func TestCategories(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	w.rate(t, "2026-12-01", "16000")
	w.income(t, w.account, 500_000, "2026-12-01T09:00:00+07:00")
	w.categorise(t, w.spend(t, w.account, uuid.Nil, 10_000, "2026-12-02T09:00:00+07:00"), "food_drinks")
	w.categorise(t, w.spend(t, w.account, uuid.Nil, 5_000, "2026-12-03T09:00:00+07:00"), "food_drinks.delivery") // a part counts under its whole
	w.categorise(t, w.spend(t, w.account, uuid.Nil, 40_000, "2026-12-03T10:00:00+07:00"), "transport")
	voided := w.spend(t, w.account, uuid.Nil, 90_000, "2026-12-03T11:00:00+07:00")
	w.categorise(t, voided, "health")
	if _, err := w.ledger.Reverse(ctx, w.uid, idempotency.Key{}, voided); err != nil {
		t.Fatal(err)
	}
	w.categorise(t, w.spend(t, w.usdWallet(t), uuid.Nil, 100, "2026-12-04T09:00:00+07:00"), "food_drinks.coffee_snacks") // US$1.00
	w.spend(t, w.account, uuid.Nil, 7_000, "2026-11-30T09:00:00+07:00")                                                  // outside the range
	b := w.another(t)
	b.income(t, b.account, 9_000, "2026-12-02T09:00:00+07:00")
	b.spend(t, b.account, uuid.Nil, 9_000, "2026-12-02T10:00:00+07:00")

	got, err := w.reports.Categories(ctx, w.uid, nil, false, day(t, "2026-12-01"), day(t, "2026-12-31"))
	if err != nil {
		t.Fatal(err)
	}
	if got.Currency != "IDR" || got.TotalMinor != 71_000 || len(got.Items) != 2 || got.ForeignCurrencyExcluded || got.Approximated {
		t.Fatalf("categories = %+v", got)
	}
	for i, want := range []struct {
		code  string
		spent int64
	}{{"transport", 40_000}, {"food_drinks", 31_000}} {
		if got.Items[i].Category != want.code || got.Items[i].SpentMinor != want.spent {
			t.Errorf("item %d = %+v, want %+v", i, got.Items[i], want)
		}
	}
	var ve *auth.ValidationError
	if _, err := w.reports.Categories(ctx, w.uid, nil, false, day(t, "2026-12-02"), day(t, "2026-12-01")); !errors.As(err, &ve) {
		t.Errorf("reversed range: %v", err)
	}
}

// enteredAt moves the moment a journal was recorded; the journal is append-only, so the guard steps aside for the test.
func (w *world) enteredAt(t *testing.T, journal uuid.UUID, when string) {
	t.Helper()
	ctx := context.Background()
	tx, err := w.pool.Begin(ctx)
	if err != nil {
		t.Fatal(err)
	}
	defer func() { _ = tx.Rollback(ctx) }()
	if _, err := tx.Exec(ctx, "SET LOCAL session_replication_role = replica"); err != nil {
		t.Fatal(err)
	}
	if _, err := tx.Exec(ctx, "UPDATE journal_entries SET created_at = $2 WHERE id = $1", journal, at(t, when)); err != nil {
		t.Fatal(err)
	}
	if err := tx.Commit(ctx); err != nil {
		t.Fatal(err)
	}
}

func TestStreakCountsTheDayOfEntry(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	w.enteredAt(t, w.income(t, w.account, 500_000, "2026-11-01T09:00:00+07:00"), "2026-12-02T09:00:00+07:00")
	// 23:30 and 00:30 in Jakarta are one UTC day and two local ones.
	edited := w.spend(t, w.account, uuid.Nil, 1_000, "2026-11-02T09:00:00+07:00")
	w.enteredAt(t, edited, "2026-12-04T23:30:00+07:00")
	// An edit is not a new entry: the day it was made stays empty, the day of the original counts.
	amended, err := w.ledger.Amend(ctx, w.uid, idempotency.Key{}, edited, ledger.AmendInput{
		AccountID: &w.account, AmountMinor: 2_000, OccurredAt: at(t, "2026-11-02T09:00:00+07:00"),
	})
	if err != nil {
		t.Fatal(err)
	}
	w.enteredAt(t, amended.Journal.ID, "2026-12-08T09:00:00+07:00")
	voided := w.spend(t, w.account, uuid.Nil, 1_000, "2026-11-02T09:00:00+07:00")
	w.enteredAt(t, voided, "2026-12-05T00:30:00+07:00")
	void, err := w.ledger.Reverse(ctx, w.uid, idempotency.Key{}, voided)
	if err != nil {
		t.Fatal(err)
	}
	w.enteredAt(t, void.Journal.ID, "2026-12-09T09:00:00+07:00")
	// Filling a Budget is planning, not recording; setup does it for everyone.
	filled, err := w.ledger.AllocateJournal(ctx, w.uid, idempotency.Key{}, ledger.AllocateInput{
		AccountID: w.account, Lines: []ledger.AllocationLine{{EnvelopeID: w.budget(t, "Makan", "NEEDS"), AmountMinor: 1_000}},
	})
	if err != nil {
		t.Fatal(err)
	}
	w.enteredAt(t, filled.ID, "2026-12-06T09:00:00+07:00")
	// The first Pocket takes the Wallet's money over by itself (ADR-0020); nobody recorded that.
	if _, err := account.NewService(w.pool).Create(ctx, w.uid, account.CreateInput{ParentID: &w.account, Name: "Harian"}); err != nil {
		t.Fatal(err)
	}
	var taken uuid.UUID
	if err := w.pool.QueryRow(ctx, "SELECT id FROM journal_entries WHERE user_id = $1 AND type = 'ACCOUNT_TRANSFER'", w.uid).Scan(&taken); err != nil {
		t.Fatal(err)
	}
	w.enteredAt(t, taken, "2026-12-07T09:00:00+07:00")
	b := w.another(t)
	b.enteredAt(t, b.income(t, b.account, 9_000, "2026-12-02T09:00:00+07:00"), "2026-12-03T09:00:00+07:00")

	got, err := w.reports.Streak(ctx, w.uid, day(t, "2026-12-03"), day(t, "2026-12-31"))
	if err != nil {
		t.Fatal(err)
	}
	if got.Total != 3 || got.Longest != 2 || len(got.Days) != 2 || !got.Days[0].Equal(day(t, "2026-12-04")) || !got.Days[1].Equal(day(t, "2026-12-05")) {
		t.Errorf("streak = %+v", got)
	}
	var ve *auth.ValidationError
	if _, err := w.reports.Streak(ctx, w.uid, day(t, "2026-12-02"), day(t, "2026-12-01")); !errors.As(err, &ve) {
		t.Errorf("reversed range: %v", err)
	}
}

// ADR-0042: one account with its Pockets.
func TestOneAccount(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	from, to := day(t, "2026-12-01"), day(t, "2026-12-31")
	other := w.wallet(t, "Lain", "IDR", true)
	pocket := w.wallet(t, "Harian", "IDR", true)
	w.income(t, w.account, 1_000_000, "2026-12-01T09:00:00+07:00")
	w.income(t, other, 500_000, "2026-12-01T09:00:00+07:00")
	w.income(t, pocket, 300_000, "2026-12-01T09:00:00+07:00")
	w.spend(t, w.account, w.freeFunds(t), 40_000, "2026-12-02T09:00:00+07:00")
	w.spend(t, other, w.freeFunds(t), 7_000, "2026-12-02T09:00:00+07:00")
	w.spend(t, pocket, w.freeFunds(t), 5_000, "2026-12-02T09:00:00+07:00")
	if _, err := w.pool.Exec(ctx, "UPDATE accounts SET parent_account_id = $1 WHERE id = $2", other, pocket); err != nil {
		t.Fatal(err)
	}

	for name, tc := range map[string]struct {
		account *uuid.UUID
		in, out int64
	}{
		"all":              {nil, 1_800_000, 52_000},
		"a Wallet":         {&w.account, 1_000_000, 40_000},
		"with its Pockets": {&other, 800_000, 12_000},
		"a Pocket":         {&pocket, 300_000, 5_000},
	} {
		cf, err := w.reports.Cashflow(ctx, w.uid, tc.account, from, to, "month")
		if err != nil || cf.Series[0].InflowMinor != tc.in || cf.Series[0].OutflowMinor != tc.out {
			t.Errorf("%s: cashflow %+v, %v", name, cf.Series, err)
		}
		c, err := w.reports.Categories(ctx, w.uid, tc.account, false, from, to)
		if err != nil || c.TotalMinor != tc.out {
			t.Errorf("%s: categories %+v, %v", name, c, err)
		}
	}

	stranger := w.another(t)
	if _, err := w.reports.Cashflow(ctx, w.uid, &stranger.account, from, to, "month"); !errors.Is(err, account.ErrNotFound) {
		t.Errorf("a stranger's account: %v", err)
	}
	if _, err := w.reports.Categories(ctx, w.uid, &stranger.account, false, from, to); !errors.Is(err, account.ErrNotFound) {
		t.Errorf("a stranger's account: %v", err)
	}
}

// ADR-0043: the journals listed for a category add up to its row in the report, for all accounts and for one.
func TestHistorySpentOn_AddsUpToTheReport(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	other := w.wallet(t, "Lain", "IDR", true)
	w.income(t, w.account, 900_000, "2026-12-01T09:00:00+07:00")
	w.income(t, other, 900_000, "2026-12-01T09:00:00+07:00")
	w.categorise(t, w.spend(t, w.account, uuid.Nil, 10_000, "2026-12-02T09:00:00+07:00"), "food_drinks")
	w.categorise(t, w.spend(t, other, uuid.Nil, 5_000, "2026-12-03T09:00:00+07:00"), "food_drinks")
	w.categorise(t, w.spend(t, w.account, uuid.Nil, 40_000, "2026-12-03T10:00:00+07:00"), "transport")
	w.spend(t, w.account, uuid.Nil, 7_000, "2026-12-04T09:00:00+07:00")
	w.move(t, w.budget(t, "Makan", "NEEDS"), 1_000, "2026-12-04T10:00:00+07:00") // no category, and no spending
	voided := w.spend(t, w.account, uuid.Nil, 90_000, "2026-12-05T11:00:00+07:00")
	w.categorise(t, voided, "transport")
	if _, err := w.ledger.Reverse(ctx, w.uid, idempotency.Key{}, voided); err != nil {
		t.Fatal(err)
	}
	w.categorise(t, voided, "food_drinks") // the reversal still says transport: it follows its original
	w.categorise(t, w.spend(t, w.account, uuid.Nil, 3_000, "2026-11-30T09:00:00+07:00"), "food_drinks")

	from, to := day(t, "2026-12-01"), day(t, "2026-12-31")
	for name, tc := range map[string]struct {
		account *uuid.UUID
		on      []string
		n       int
	}{
		"a category":             {nil, []string{"food_drinks"}, 4},
		"a category, one Wallet": {&w.account, []string{"food_drinks"}, 3},
		"none":                   {nil, []string{ledger.NoCategory}, 1},
		"several":                {nil, []string{"transport", ledger.NoCategory}, 2},
		"unknown":                {nil, []string{"nope"}, 0},
	} {
		page, err := w.ledger.List(ctx, w.uid, ledger.HistoryFilter{AccountID: tc.account, SpentOn: tc.on, From: &from, To: &to})
		if err != nil {
			t.Fatalf("%s: %v", name, err)
		}
		var listed, reported int64
		for _, it := range page.Items {
			for _, p := range it.Postings {
				listed -= p.AmountMinor
			}
		}
		r, err := w.reports.Categories(ctx, w.uid, tc.account, false, from, to)
		if err != nil {
			t.Fatal(err)
		}
		for _, it := range r.Items {
			if slices.Contains(tc.on, cmp.Or(it.Category, ledger.NoCategory)) {
				reported += it.SpentMinor
			}
		}
		if len(page.Items) != tc.n || listed != reported {
			t.Errorf("%s: %d journals of %d, the report says %d; want %d journals", name, len(page.Items), listed, reported, tc.n)
		}
	}
}

// ADR-0044: income by category, and the journals behind it.
func TestCategories_Income(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	var salary uuid.UUID
	if err := w.pool.QueryRow(ctx, "SELECT id FROM categories WHERE type = 'INCOME' ORDER BY code LIMIT 1").Scan(&salary); err != nil {
		t.Fatal(err)
	}
	in := func(amount int64, category *uuid.UUID) uuid.UUID {
		t.Helper()
		res, err := w.ledger.Income(ctx, w.uid, idempotency.Key{}, ledger.EntryInput{
			AccountID: w.account, AmountMinor: amount, CategoryID: category, OccurredAt: at(t, "2026-12-02T09:00:00+07:00"),
		})
		if err != nil {
			t.Fatal(err)
		}
		return res.Journal.ID
	}
	in(700_000, &salary)
	in(50_000, nil)
	voided := in(90_000, &salary)
	if _, err := w.ledger.Reverse(ctx, w.uid, idempotency.Key{}, voided); err != nil {
		t.Fatal(err)
	}
	w.spend(t, w.account, w.freeFunds(t), 40_000, "2026-12-02T10:00:00+07:00")

	c, err := w.reports.Categories(ctx, w.uid, nil, true, day(t, "2026-12-01"), day(t, "2026-12-31"))
	if err != nil || c.TotalMinor != 750_000 || len(c.Items) != 2 || c.Items[0].SpentMinor != 700_000 || c.Items[1].Category != "" {
		t.Fatalf("income: %+v, %v", c, err)
	}
	var sum int64
	page, err := w.ledger.List(ctx, w.uid, ledger.HistoryFilter{EarnedOn: []string{c.Items[0].Category}})
	if err != nil || len(page.Items) != 3 { // the one kept, the voided one and its reversal
		t.Fatalf("journals: %d, %v", len(page.Items), err)
	}
	for _, j := range page.Items {
		for _, p := range j.Postings {
			sum += p.AmountMinor
		}
	}
	if sum != c.Items[0].SpentMinor {
		t.Errorf("journals add up to %d, the report says %d", sum, c.Items[0].SpentMinor)
	}
	_, err = w.ledger.List(ctx, w.uid, ledger.HistoryFilter{EarnedOn: []string{"x"}, SpentOn: []string{"y"}})
	wantFields(t, err, auth.FieldError{Field: "earnedOn", Code: "INVALID"})
}
