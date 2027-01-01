// Package report holds the read-only figures of /reports (FR-RPT-01, FR-RPT-02, BR-39). Nothing here writes.
package report

import (
	"cmp"
	"context"
	"errors"
	"fmt"
	"slices"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/budget"
	"github.com/radityawisnucn/simpul/apps/api/internal/fx"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// MaxRangeDays is the longest cashflow range, both ends included.
const MaxRangeDays = 366

// Excluded says what BR-35 did to foreign-currency journals: Approximated when one used a rate dated after its own
// day (the oldest stored rate), ForeignCurrencyExcluded and ExcludedJournalCount when no rate is stored and they
// were left out (D-81).
type Excluded struct {
	Approximated            bool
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
	account            *uuid.UUID // only this account and its Pockets; nil for all
	display            string     // the currency of the figures: the base currency unless the summary asks for another
	today              time.Time
	schedule           budget.Schedule
	ratio              [3]int16 // needs, wants, savings
	rates              func() (*fx.Table, error)
}

// read runs fn in one read-only REPEATABLE READ transaction: every figure of a response comes from one snapshot.
// displayCurrency is "" for the base currency, or IDR or USD; another code is 400 UNSUPPORTED.
func (s *Service) read(ctx context.Context, userID uuid.UUID, displayCurrency string, fn func(q *store.Queries, cal calendar) error) error {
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
		currency: u.BaseCurrency, display: u.BaseCurrency, timezone: u.Timezone, today: budget.LocalDate(s.clock(), loc),
		ratio: [3]int16{u.RatioNeeds, u.RatioWants, u.RatioSavings},
	}
	if displayCurrency != "" {
		if _, err := fx.Exponent(displayCurrency); err != nil {
			return &auth.ValidationError{Fields: []auth.FieldError{{Field: "displayCurrency", Code: "UNSUPPORTED"}}}
		}
		cal.display = displayCurrency
	}
	var table *fx.Table
	cal.rates = func() (*fx.Table, error) {
		if table == nil {
			var err error
			if table, err = fx.LoadTable(ctx, q); err != nil {
				return nil, err
			}
		}
		return table, nil
	}
	// Both are set once onboarding is done (DAILY has no anchor).
	if u.IncomeFrequency != nil {
		cal.schedule.Frequency = *u.IncomeFrequency
	}
	cal.schedule.Anchor = u.IncomeAnchor.Time
	return fn(q, cal)
}

// only narrows the figures to one account and its Pockets, which must be the user's.
func (c *calendar) only(ctx context.Context, q *store.Queries, userID uuid.UUID, accountID *uuid.UUID) error {
	if accountID == nil {
		return nil
	}
	rows, err := q.ListAccountTree(ctx, store.ListAccountTreeParams{UserID: userID, ID: *accountID})
	if err != nil {
		return fmt.Errorf("report: get account: %w", err)
	}
	if len(rows) == 0 {
		return account.ErrNotFound
	}
	c.account = accountID
	return nil
}

func date(t time.Time) pgtype.Date { return pgtype.Date{Time: t, Valid: true} }

// flowRow is one line of spending or income in the display currency; Category is "" without one or when not read.
type flowRow struct {
	store.ListDailyFlowRow
	Category string
}

// foreign converts each INCOME or EXPENSE journal outside the display currency with the rate of its own day (BR-35,
// BR-28), one rate read for the whole request. With no rate stored they are left out and counted. Approximated comes
// only from live journals that enter the figures: with outflowOnly (the ratio) the ones that spent, not a voided
// pair that nets to zero.
func (c calendar) foreign(ctx context.Context, q *store.Queries, userID uuid.UUID, w budget.Window, outflowOnly bool) ([]flowRow, Excluded, error) {
	var ex Excluded
	rows, err := q.ListForeignFlow(ctx, store.ListForeignFlowParams{
		UserID: userID, Timezone: c.timezone, FromDate: date(w.Start), ToDate: date(w.End), Currency: c.display, AccountID: c.account,
	})
	if err != nil {
		return nil, ex, fmt.Errorf("report: foreign flow: %w", err)
	}
	if len(rows) == 0 {
		return nil, ex, nil
	}
	table, err := c.rates()
	if err != nil {
		return nil, ex, err
	}
	var out []flowRow
	for _, r := range rows {
		if table.Empty() {
			if r.Live {
				ex.ExcludedJournalCount++
			}
			continue
		}
		rate, approximated, err := table.On(r.Day.Time)
		if err != nil {
			return nil, ex, err
		}
		in, err := fx.Convert(r.InflowMinor, r.Currency, c.display, rate)
		if err != nil {
			return nil, ex, fmt.Errorf("report: convert: %w", err)
		}
		spent, err := fx.Convert(r.OutflowMinor, r.Currency, c.display, rate)
		if err != nil {
			return nil, ex, fmt.Errorf("report: convert: %w", err)
		}
		counted := r.Live && (r.OutflowMinor != 0 || (!outflowOnly && r.InflowMinor != 0))
		ex.Approximated = ex.Approximated || (approximated && counted)
		out = append(out, flowRow{store.ListDailyFlowRow{Day: r.Day, InflowMinor: in, OutflowMinor: spent}, r.Category})
	}
	ex.ForeignCurrencyExcluded = ex.ExcludedJournalCount > 0
	return out, ex, nil
}

// flow is the display-currency days of the window plus the converted foreign journals.
func (c calendar) flow(ctx context.Context, q *store.Queries, userID uuid.UUID, w budget.Window) ([]store.ListDailyFlowRow, Excluded, error) {
	rows, err := q.ListDailyFlow(ctx, store.ListDailyFlowParams{
		Timezone: c.timezone, UserID: userID, Currency: c.display, FromDate: date(w.Start), ToDate: date(w.End), AccountID: c.account,
	})
	if err != nil {
		return nil, Excluded{}, fmt.Errorf("report: daily flow: %w", err)
	}
	more, ex, err := c.foreign(ctx, q, userID, w, false)
	for _, m := range more {
		rows = append(rows, m.ListDailyFlowRow)
	}
	return rows, ex, err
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
// displayCurrency is "" for the base currency, or IDR or USD. Net worth and Free Funds convert each account at the
// latest rate (BR-32); an account in another currency that holds money while no rate is stored is left out and flagged.
func (s *Service) Summary(ctx context.Context, userID uuid.UUID, displayCurrency string) (Summary, error) {
	var out Summary
	err := s.read(ctx, userID, displayCurrency, func(q *store.Queries, cal calendar) error {
		out.Currency, out.Period = cal.display, cal.schedule.Period(cal.today)
		days, ex, err := cal.flow(ctx, q, userID, out.Period)
		if err != nil {
			return err
		}
		for _, d := range days {
			out.PeriodInflowMinor += d.InflowMinor
			out.PeriodOutflowMinor += d.OutflowMinor
		}
		out.Excluded = ex
		accounts, err := q.ListNetWorthAccounts(ctx, userID)
		if err != nil {
			return fmt.Errorf("report: net worth: %w", err)
		}
		var rate fx.Rate
		for _, a := range accounts {
			net, free := a.BalanceMinor, a.FreeFundsMinor
			if a.Currency != cal.display && (net != 0 || free != 0) {
				if rate, err = cal.latest(rate); errors.Is(err, fx.ErrNoRate) {
					out.ForeignCurrencyExcluded = true
					continue
				} else if err != nil {
					return err
				}
				if net, err = fx.Convert(net, a.Currency, cal.display, rate); err != nil {
					return fmt.Errorf("report: convert: %w", err)
				}
				if free, err = fx.Convert(free, a.Currency, cal.display, rate); err != nil {
					return fmt.Errorf("report: convert: %w", err)
				}
			}
			out.NetWorthMinor += net
			out.FreeFundsTotalMinor += free
		}
		return nil
	})
	return out, err
}

// latest is the newest stored rate (BR-32), or fx.ErrNoRate; have is one already read.
func (c calendar) latest(have fx.Rate) (fx.Rate, error) {
	if have != (fx.Rate{}) {
		return have, nil
	}
	table, err := c.rates()
	if err != nil {
		return fx.Rate{}, err
	}
	if table.Empty() {
		return fx.Rate{}, fx.ErrNoRate
	}
	return table.Latest()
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

func checkRange(from, to time.Time) []auth.FieldError {
	switch {
	case to.Before(from):
		return []auth.FieldError{{Field: "to", Code: "BEFORE_FROM"}}
	case int(to.Sub(from).Hours()/24)+1 > MaxRangeDays:
		return []auth.FieldError{{Field: "to", Code: "RANGE_TOO_LONG"}}
	}
	return nil
}

// Cashflow is inflow and outflow per day, week (from Monday) or month, from..to as local dates, both included.
// Every bucket of the range is listed, zero when empty; the first one may start before from, and only days
// inside the range are counted in it. With accountID only that account and its Pockets count.
func (s *Service) Cashflow(ctx context.Context, userID uuid.UUID, accountID *uuid.UUID, from, to time.Time, granularity string) (Cashflow, error) {
	fields := checkRange(from, to)
	if granularity != "day" && granularity != "week" && granularity != "month" {
		fields = append(fields, auth.FieldError{Field: "granularity", Code: "INVALID"})
	}
	if len(fields) > 0 {
		return Cashflow{}, &auth.ValidationError{Fields: fields}
	}
	out := Cashflow{Granularity: granularity, From: from, To: to, Series: []Point{}}
	err := s.read(ctx, userID, "", func(q *store.Queries, cal calendar) error {
		if err := cal.only(ctx, q, userID, accountID); err != nil {
			return err
		}
		out.Currency = cal.currency
		w := budget.Window{Start: from, End: to}
		days, ex, err := cal.flow(ctx, q, userID, w)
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
		out.Excluded = ex
		return nil
	})
	return out, err
}

type CategorySpend struct {
	Category   string // the category code, "" for spending without one
	SpentMinor int64
}

type Categories struct {
	Excluded
	Currency   string
	From, To   time.Time
	TotalMinor int64 // the sum of Items
	Items      []CategorySpend
}

// Categories is BR-49: spending per category, largest first, from..to as local dates, both included. A category whose
// net is zero or less (voided in this range, spent before it) is left out. accountID is as for Cashflow. With income
// SpentMinor is what was received.
func (s *Service) Categories(ctx context.Context, userID uuid.UUID, accountID *uuid.UUID, income bool, from, to time.Time) (Categories, error) {
	if fields := checkRange(from, to); fields != nil {
		return Categories{}, &auth.ValidationError{Fields: fields}
	}
	flow := "EXPENSE"
	if income {
		flow = "INCOME"
	}
	out := Categories{From: from, To: to, Items: []CategorySpend{}}
	err := s.read(ctx, userID, "", func(q *store.Queries, cal calendar) error {
		if err := cal.only(ctx, q, userID, accountID); err != nil {
			return err
		}
		out.Currency = cal.currency
		rows, err := q.ListFlowByCategory(ctx, store.ListFlowByCategoryParams{
			FlowType: flow,
			UserID:   userID, Currency: cal.currency, Timezone: cal.timezone, FromDate: date(from), ToDate: date(to), AccountID: accountID,
		})
		if err != nil {
			return fmt.Errorf("report: spent by category: %w", err)
		}
		more, ex, err := cal.foreign(ctx, q, userID, budget.Window{Start: from, End: to}, !income)
		if err != nil {
			return err
		}
		out.Excluded = ex
		spent := map[string]int64{}
		for _, r := range rows {
			spent[r.Category] += r.AmountMinor
		}
		for _, m := range more {
			if income {
				spent[m.Category] += m.InflowMinor
			} else {
				spent[m.Category] += m.OutflowMinor
			}
		}
		for code, minor := range spent {
			if minor > 0 {
				out.Items = append(out.Items, CategorySpend{Category: code, SpentMinor: minor})
				out.TotalMinor += minor
			}
		}
		slices.SortFunc(out.Items, func(a, b CategorySpend) int {
			return cmp.Or(cmp.Compare(b.SpentMinor, a.SpentMinor), cmp.Compare(a.Category, b.Category))
		})
		return nil
	})
	return out, err
}

type KindShare struct {
	Kind          string // NEEDS, WANTS or SAVINGS
	SpentMinor    int64  // on SAVINGS what was set aside
	ShareTenths   int64  // tenths of a percent of the three kinds together: 333 is 33.3%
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

// Ratio is BR-39: spending on NEEDS and WANTS and what was set aside in SAVINGS in the current income period, against
// the user's target.
func (s *Service) Ratio(ctx context.Context, userID uuid.UUID) (Ratio, error) {
	var out Ratio
	err := s.read(ctx, userID, "", func(q *store.Queries, cal calendar) error {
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
		more, ex, err := cal.foreign(ctx, q, userID, out.Period, true)
		if err != nil {
			return err
		}
		// A foreign expense has no Budget (BR-35), so it joins the unassigned spending.
		unassigned := int64(0)
		for _, m := range more {
			unassigned += m.OutflowMinor
		}
		var total int64
		for _, r := range rows {
			if r.Kind == nil {
				unassigned += r.SpentMinor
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
		out.UnassignedMinor = max(unassigned, 0)
		out.Excluded = ex
		return nil
	})
	return out, err
}
