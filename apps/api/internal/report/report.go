// Package report holds the read-only figures of /reports (FR-RPT-01, FR-RPT-02, BR-39). Nothing here writes.
package report

import (
	"context"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/budget"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// MaxRangeDays is the longest cashflow range, both ends included.
const MaxRangeDays = 366

// Until TKT-19 brings fx_rates, a journal in a foreign currency cannot be converted (BR-35): it is left out of
// every figure and the response says so (D-81).
type Excluded struct {
	ForeignCurrencyExcluded bool
	ExcludedJournalCount    int
}

type Service struct {
	pool  *pgxpool.Pool
	clock func() time.Time
}

func NewService(pool *pgxpool.Pool, clock func() time.Time) *Service {
	return &Service{pool: pool, clock: clock}
}

// calendar is what a request reads first: the user's base currency, timezone, pay cycle and local today.
type calendar struct {
	currency, timezone string
	today              time.Time
	schedule           budget.Schedule
	ratio              [3]int16 // needs, wants, savings
}

// read runs fn in one read-only REPEATABLE READ transaction: every figure of a response comes from one snapshot.
func (s *Service) read(ctx context.Context, userID uuid.UUID, fn func(q *store.Queries, cal calendar) error) error {
	tx, err := s.pool.BeginTx(ctx, pgx.TxOptions{IsoLevel: pgx.RepeatableRead, AccessMode: pgx.ReadOnly})
	if err != nil {
		return fmt.Errorf("report: begin: %w", err)
	}
	defer func() { _ = tx.Rollback(context.WithoutCancel(ctx)) }()
	q := store.New(tx)
	u, err := q.GetUserByID(ctx, userID)
	if err != nil {
		return fmt.Errorf("report: get user: %w", err)
	}
	loc, err := time.LoadLocation(u.Timezone)
	if err != nil {
		return fmt.Errorf("report: load timezone: %w", err)
	}
	cal := calendar{
		currency: u.BaseCurrency, timezone: u.Timezone, today: budget.LocalDate(s.clock(), loc),
		ratio: [3]int16{u.RatioNeeds, u.RatioWants, u.RatioSavings},
	}
	// Both are set once onboarding is done (DAILY has no anchor).
	if u.IncomeFrequency != nil {
		cal.schedule.Frequency = *u.IncomeFrequency
	}
	cal.schedule.Anchor = u.IncomeAnchor.Time
	return fn(q, cal)
}

func date(t time.Time) pgtype.Date { return pgtype.Date{Time: t, Valid: true} }

func (c calendar) excluded(ctx context.Context, q *store.Queries, userID uuid.UUID, w budget.Window) (Excluded, error) {
	n, err := q.CountForeignJournals(ctx, store.CountForeignJournalsParams{
		UserID: userID, Timezone: c.timezone, FromDate: date(w.Start), ToDate: date(w.End), Currency: c.currency,
	})
	if err != nil {
		return Excluded{}, fmt.Errorf("report: count foreign: %w", err)
	}
	return Excluded{ForeignCurrencyExcluded: n > 0, ExcludedJournalCount: int(n)}, nil
}

func (c calendar) flow(ctx context.Context, q *store.Queries, userID uuid.UUID, w budget.Window) ([]store.ListDailyFlowRow, error) {
	rows, err := q.ListDailyFlow(ctx, store.ListDailyFlowParams{
		Timezone: c.timezone, UserID: userID, Currency: c.currency, FromDate: date(w.Start), ToDate: date(w.End),
	})
	if err != nil {
		return nil, fmt.Errorf("report: daily flow: %w", err)
	}
	return rows, nil
}

type Summary struct {
	Excluded
	Currency            string
	Period              budget.Window
	NetWorthMinor       int64
	PeriodInflowMinor   int64
	PeriodOutflowMinor  int64
	FreeFundsTotalMinor int64
}

// Summary is net worth now, and the inflow and outflow of the income period that holds today (BR-21).
// displayCurrency may only be the base currency until TKT-19; empty means the base currency.
func (s *Service) Summary(ctx context.Context, userID uuid.UUID, displayCurrency string) (Summary, error) {
	var out Summary
	if displayCurrency != "" {
		u, err := store.New(s.pool).GetUserByID(ctx, userID)
		if err != nil {
			return out, fmt.Errorf("report: get user: %w", err)
		}
		if displayCurrency != u.BaseCurrency {
			return out, &auth.ValidationError{Fields: []auth.FieldError{{Field: "displayCurrency", Code: "UNSUPPORTED"}}}
		}
	}
	err := s.read(ctx, userID, func(q *store.Queries, cal calendar) error {
		out.Currency, out.Period = cal.currency, cal.schedule.Period(cal.today)
		var err error
		if out.NetWorthMinor, err = q.SumNetWorthAccounts(ctx, store.SumNetWorthAccountsParams{UserID: userID, Currency: cal.currency}); err != nil {
			return fmt.Errorf("report: net worth: %w", err)
		}
		if out.FreeFundsTotalMinor, err = q.SumFreeFunds(ctx, store.SumFreeFundsParams{UserID: userID, Currency: cal.currency}); err != nil {
			return fmt.Errorf("report: free funds: %w", err)
		}
		days, err := cal.flow(ctx, q, userID, out.Period)
		if err != nil {
			return err
		}
		for _, d := range days {
			out.PeriodInflowMinor += d.InflowMinor
			out.PeriodOutflowMinor += d.OutflowMinor
		}
		if out.Excluded, err = cal.excluded(ctx, q, userID, out.Period); err != nil {
			return err
		}
		held, err := q.CountForeignBalances(ctx, store.CountForeignBalancesParams{UserID: userID, Currency: cal.currency})
		if err != nil {
			return fmt.Errorf("report: foreign balances: %w", err)
		}
		out.ForeignCurrencyExcluded = out.ForeignCurrencyExcluded || held > 0
		return nil
	})
	return out, err
}

type Point struct {
	Start        time.Time // the first day of the bucket: the day itself, a Monday, or the 1st
	InflowMinor  int64
	OutflowMinor int64
	NetMinor     int64
}

type Cashflow struct {
	Excluded
	Currency    string
	Granularity string
	From, To    time.Time
	Series      []Point
}

func bucketStart(day time.Time, granularity string) time.Time {
	switch granularity {
	case "week":
		return day.AddDate(0, 0, -((int(day.Weekday()) + 6) % 7))
	case "month":
		return time.Date(day.Year(), day.Month(), 1, 0, 0, 0, 0, time.UTC)
	}
	return day
}

func nextBucket(start time.Time, granularity string) time.Time {
	switch granularity {
	case "week":
		return start.AddDate(0, 0, 7)
	case "month":
		return start.AddDate(0, 1, 0)
	}
	return start.AddDate(0, 0, 1)
}

// Cashflow is inflow and outflow per day, week (from Monday) or month, from..to as local dates, both included.
// Every bucket of the range is listed, zero when empty; the first one may start before from, and only days
// inside the range are counted in it.
func (s *Service) Cashflow(ctx context.Context, userID uuid.UUID, from, to time.Time, granularity string) (Cashflow, error) {
	var fields []auth.FieldError
	switch {
	case to.Before(from):
		fields = append(fields, auth.FieldError{Field: "to", Code: "BEFORE_FROM"})
	case int(to.Sub(from).Hours()/24)+1 > MaxRangeDays:
		fields = append(fields, auth.FieldError{Field: "to", Code: "RANGE_TOO_LONG"})
	}
	if granularity != "day" && granularity != "week" && granularity != "month" {
		fields = append(fields, auth.FieldError{Field: "granularity", Code: "INVALID"})
	}
	if len(fields) > 0 {
		return Cashflow{}, &auth.ValidationError{Fields: fields}
	}
	out := Cashflow{Granularity: granularity, From: from, To: to, Series: []Point{}}
	err := s.read(ctx, userID, func(q *store.Queries, cal calendar) error {
		out.Currency = cal.currency
		w := budget.Window{Start: from, End: to}
		days, err := cal.flow(ctx, q, userID, w)
		if err != nil {
			return err
		}
		at := map[time.Time]int{}
		for b := bucketStart(from, granularity); !b.After(to); b = nextBucket(b, granularity) {
			at[b] = len(out.Series)
			out.Series = append(out.Series, Point{Start: b})
		}
		for _, d := range days {
			i, ok := at[bucketStart(d.Day.Time, granularity)]
			if !ok {
				return fmt.Errorf("report: day %s is outside the %s buckets", d.Day.Time.Format(time.DateOnly), granularity)
			}
			p := &out.Series[i]
			p.InflowMinor += d.InflowMinor
			p.OutflowMinor += d.OutflowMinor
			p.NetMinor += d.InflowMinor - d.OutflowMinor
		}
		out.Excluded, err = cal.excluded(ctx, q, userID, w)
		return err
	})
	return out, err
}

type KindShare struct {
	Kind          string // NEEDS, WANTS or SAVINGS
	SpentMinor    int64
	ShareTenths   int64 // tenths of a percent of the three kinds together: 333 is 33.3%
	TargetPercent int
}

type Ratio struct {
	Excluded
	Currency        string
	Period          budget.Window
	Kinds           []KindShare // always NEEDS, WANTS, SAVINGS
	UnassignedMinor int64       // spending from Free Funds or a tracking account; no part of the shares
}

// ShareTenths is part of total in tenths of a percent, rounded half to even in integer math. Zero total gives 0.
func ShareTenths(part, total int64) int64 {
	if total <= 0 || part <= 0 {
		return 0
	}
	num := part * 1000
	q, r := num/total, num%total
	if r*2 > total || (r*2 == total && q%2 == 1) {
		q++
	}
	return q
}

// Ratio is BR-39: the spending of the current income period by Budget kind against the user's target.
func (s *Service) Ratio(ctx context.Context, userID uuid.UUID) (Ratio, error) {
	var out Ratio
	err := s.read(ctx, userID, func(q *store.Queries, cal calendar) error {
		out.Currency, out.Period = cal.currency, cal.schedule.Period(cal.today)
		rows, err := q.ListSpentByKind(ctx, store.ListSpentByKindParams{
			UserID: userID, Currency: cal.currency, Timezone: cal.timezone, FromDate: date(out.Period.Start), ToDate: date(out.Period.End),
		})
		if err != nil {
			return fmt.Errorf("report: spent by kind: %w", err)
		}
		out.Kinds = []KindShare{
			{Kind: "NEEDS", TargetPercent: int(cal.ratio[0])},
			{Kind: "WANTS", TargetPercent: int(cal.ratio[1])},
			{Kind: "SAVINGS", TargetPercent: int(cal.ratio[2])},
		}
		var total int64
		for _, r := range rows {
			if r.Kind == nil {
				out.UnassignedMinor = max(r.SpentMinor, 0)
				continue
			}
			for i := range out.Kinds {
				if out.Kinds[i].Kind == *r.Kind {
					out.Kinds[i].SpentMinor = max(r.SpentMinor, 0)
					total += out.Kinds[i].SpentMinor
				}
			}
		}
		for i := range out.Kinds {
			out.Kinds[i].ShareTenths = ShareTenths(out.Kinds[i].SpentMinor, total)
		}
		out.Excluded, err = cal.excluded(ctx, q, userID, out.Period)
		return err
	})
	return out, err
}
