package fx_test

import (
	"context"
	"errors"
	"io"
	"log/slog"
	"testing"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/fx"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

// now is Friday 2026-12-18 17:00 in Jakarta.
var now = time.Date(2026, 12, 18, 10, 0, 0, 0, time.UTC)

func day(s string) time.Time {
	d, err := time.Parse(time.DateOnly, s)
	if err != nil {
		panic(err)
	}
	return d
}

func rate(t *testing.T, s string) fx.Rate {
	t.Helper()
	r, err := fx.ParseRate(s)
	if err != nil {
		t.Fatal(err)
	}
	return r
}

// fakeProvider answers from memory; Range returns every weekday of the window at a rate that counts the days.
type fakeProvider struct {
	t         *testing.T
	latest    fx.Quote
	latestErr error
	rangeErr  func(call int) error
	ranges    [][2]time.Time
}

func (f *fakeProvider) Latest(context.Context) (fx.Quote, error) { return f.latest, f.latestErr }

func (f *fakeProvider) Range(_ context.Context, from, to time.Time) ([]fx.Quote, error) {
	f.ranges = append(f.ranges, [2]time.Time{from, to})
	if f.rangeErr != nil {
		if err := f.rangeErr(len(f.ranges)); err != nil {
			return nil, err
		}
	}
	var out []fx.Quote
	for d := from; !d.After(to); d = d.AddDate(0, 0, 1) {
		if d.Weekday() != time.Saturday && d.Weekday() != time.Sunday {
			out = append(out, fx.Quote{Date: d, Rate: rate(f.t, "15000")})
		}
	}
	return out, nil
}

func newService(t *testing.T, p fx.Provider, clock time.Time) (*fx.Service, *pgxpool.Pool) {
	t.Helper()
	pool := testdb.New(t)
	return fx.NewService(pool, p, func() time.Time { return clock }, slog.New(slog.NewTextHandler(io.Discard, nil))), pool
}

func rows(t *testing.T, pool *pgxpool.Pool) int {
	t.Helper()
	var n int
	if err := pool.QueryRow(context.Background(), `SELECT count(*) FROM fx_rates`).Scan(&n); err != nil {
		t.Fatal(err)
	}
	return n
}

func TestSync_FirstStartBackfillsFiveYears(t *testing.T) {
	p := &fakeProvider{t: t, latest: fx.Quote{Date: day("2026-12-17"), Rate: rate(t, "18447")}}
	svc, pool := newService(t, p, now)

	if err := svc.Sync(context.Background()); err != nil {
		t.Fatal(err)
	}

	var oldest time.Time
	if err := pool.QueryRow(context.Background(), `SELECT min(rate_date) FROM fx_rates`).Scan(&oldest); err != nil {
		t.Fatal(err)
	}
	if oldest.After(day("2021-12-18").AddDate(0, 0, 7)) {
		t.Errorf("oldest rate = %s, want about 2021-12-18", oldest.Format(time.DateOnly))
	}
	if len(p.ranges) < 5 {
		t.Errorf("range calls = %d, want the history in chunks", len(p.ranges))
	}
	for _, r := range p.ranges {
		if r[1].Sub(r[0]) > 360*24*time.Hour {
			t.Errorf("chunk %v..%v is longer than a year", r[0], r[1])
		}
	}
	if rows(t, pool) < 1200 {
		t.Errorf("rows = %d, want about 5 years of weekdays", rows(t, pool))
	}
	got, err := svc.Latest(context.Background())
	if err != nil || got.Date != day("2026-12-17") || got.Rate.String() != "18447" || got.Source != fx.SourceName || got.Stale {
		t.Errorf("latest = %+v, %v", got, err)
	}
}

func TestSync_NextRunOnlyFetchesTheLatest(t *testing.T) {
	p := &fakeProvider{t: t, latest: fx.Quote{Date: day("2026-12-17"), Rate: rate(t, "18447")}}
	svc, pool := newService(t, p, now)
	if err := svc.Sync(context.Background()); err != nil {
		t.Fatal(err)
	}
	calls, before := len(p.ranges), rows(t, pool)

	p.latest = fx.Quote{Date: day("2026-12-18"), Rate: rate(t, "18500")}
	if err := svc.Sync(context.Background()); err != nil {
		t.Fatal(err)
	}
	if len(p.ranges) != calls {
		t.Errorf("range calls grew from %d to %d", calls, len(p.ranges))
	}
	if rows(t, pool) != before+1 {
		t.Errorf("rows = %d, want %d", rows(t, pool), before+1)
	}
}

// The ECB does not publish on weekends: Frankfurter answers with Friday's date again.
func TestSync_NoPublicationDayKeepsOneRowPerDate(t *testing.T) {
	friday := day("2026-12-18")
	p := &fakeProvider{t: t, latest: fx.Quote{Date: friday, Rate: rate(t, "18500")}}
	sunday := time.Date(2026, 12, 20, 10, 0, 0, 0, time.UTC)
	svc, pool := newService(t, p, sunday)
	ctx := context.Background()
	if err := svc.Sync(ctx); err != nil {
		t.Fatal(err)
	}
	before := rows(t, pool)

	for range 3 {
		if err := svc.Sync(ctx); err != nil {
			t.Fatal(err)
		}
	}
	if rows(t, pool) != before {
		t.Errorf("rows = %d, want %d: a day without publication made a row", rows(t, pool), before)
	}
	got, err := svc.Latest(ctx)
	if err != nil || got.Date != friday || got.Rate.String() != "18500" {
		t.Errorf("latest = %+v, %v", got, err)
	}
	if got.Stale {
		t.Error("a two day old rate is not stale")
	}

	p.latest.Rate = rate(t, "18510") // ECB corrected the day: the last rate wins
	if err := svc.Sync(ctx); err != nil {
		t.Fatal(err)
	}
	if got, _ := svc.Latest(ctx); got.Rate.String() != "18510" || rows(t, pool) != before {
		t.Errorf("after a correction latest = %s, rows = %d", got.Rate, rows(t, pool))
	}
}

func TestSync_ProviderDownChangesNothing(t *testing.T) {
	p := &fakeProvider{t: t, latest: fx.Quote{Date: day("2026-12-17"), Rate: rate(t, "18447")}}
	svc, pool := newService(t, p, now)
	if err := svc.Sync(context.Background()); err != nil {
		t.Fatal(err)
	}
	before := rows(t, pool)

	p.latestErr = errors.Join(fx.ErrUnavailable, errors.New("boom"))
	err := svc.Sync(context.Background())
	if !errors.Is(err, fx.ErrUnavailable) || fx.Class(err) != "unavailable" {
		t.Errorf("err = %v, class %s", err, fx.Class(err))
	}
	if rows(t, pool) != before {
		t.Error("a failed run changed the table")
	}
	if got, err := svc.Latest(context.Background()); err != nil || got.Rate.String() != "18447" {
		t.Errorf("latest = %+v, %v", got, err)
	}

	p.latestErr = fx.ErrUnsupported
	if err := svc.Sync(context.Background()); fx.Class(err) != "unsupported" {
		t.Errorf("class = %s", fx.Class(err))
	}
}

func TestSync_RefusesARateDatedInTheFuture(t *testing.T) {
	p := &fakeProvider{t: t, latest: fx.Quote{Date: day("2026-12-25"), Rate: rate(t, "18447")}}
	svc, pool := newService(t, p, now)
	if err := svc.Sync(context.Background()); !errors.Is(err, fx.ErrUnavailable) {
		t.Errorf("err = %v", err)
	}
	if rows(t, pool) != 0 {
		t.Error("a future rate was stored")
	}
}

func TestSync_FailedBackfillResumes(t *testing.T) {
	p := &fakeProvider{t: t, latest: fx.Quote{Date: day("2026-12-17"), Rate: rate(t, "18447")}}
	p.rangeErr = func(call int) error {
		if call == 3 {
			return fx.ErrUnavailable
		}
		return nil
	}
	svc, pool := newService(t, p, now)
	ctx := context.Background()

	if err := svc.Sync(ctx); !errors.Is(err, fx.ErrUnavailable) {
		t.Fatalf("first run err = %v", err)
	}
	partial := rows(t, pool)
	if partial < 500 {
		t.Fatalf("rows = %d, want the two finished chunks kept", partial)
	}

	p.rangeErr = nil
	if err := svc.Sync(ctx); err != nil {
		t.Fatal(err)
	}
	if rows(t, pool) < 1200 {
		t.Errorf("rows = %d after the resume", rows(t, pool))
	}
}

func TestSync_StoredRateIsExactToTenDecimals(t *testing.T) {
	p := &fakeProvider{t: t, latest: fx.Quote{Date: day("2026-12-17"), Rate: rate(t, "18447.1234567891")}}
	svc, _ := newService(t, p, now)
	if err := svc.Sync(context.Background()); err != nil {
		t.Fatal(err)
	}
	got, err := svc.Latest(context.Background())
	if err != nil || got.Rate.String() != "18447.1234567891" {
		t.Errorf("rate = %s, %v", got.Rate, err)
	}
}

func TestLatest_NoRateAndStale(t *testing.T) {
	svc, pool := newService(t, &fakeProvider{t: t}, now)
	ctx := context.Background()
	if _, err := svc.Latest(ctx); !errors.Is(err, fx.ErrNoRate) {
		t.Errorf("empty table err = %v", err)
	}
	if _, err := fx.For(ctx, store.New(pool), now, now); !errors.Is(err, fx.ErrNoRate) {
		t.Errorf("For on an empty table err = %v", err)
	}
	q := store.New(pool)
	for _, c := range []struct{ date, rate string }{{"2026-12-10", "18000"}, {"2026-12-14", "18400"}} {
		if _, err := pool.Exec(ctx, `INSERT INTO fx_rates (base_currency, quote_currency, rate_date, rate, source) VALUES ('USD','IDR',$1,$2::numeric,'t')`, c.date, c.rate); err != nil {
			t.Fatal(err)
		}
	}
	// Today is 12-18: a rate of 12-14 is exactly 4 days old, which is still fresh; 12-13 would be stale.
	got, err := svc.Latest(ctx)
	if err != nil || got.Stale || got.Date != day("2026-12-14") {
		t.Errorf("latest = %+v, %v", got, err)
	}
	later := fx.NewService(pool, nil, func() time.Time { return now.AddDate(0, 0, 1) }, slog.Default())
	if got, _ := later.Latest(ctx); !got.Stale {
		t.Errorf("a 5 day old rate must be stale: %+v", got)
	}

	// On or before the local date, else the oldest stored (BR-35).
	got, err = fx.For(ctx, q, day("2026-12-13"), now)
	if err != nil || got.Date != day("2026-12-10") {
		t.Errorf("on or before 12-13 = %+v, %v", got, err)
	}
	got, err = fx.For(ctx, q, day("2024-01-01"), now)
	if err != nil || got.Date != day("2026-12-10") {
		t.Errorf("before every rate = %+v, %v", got, err)
	}
}

func TestJob_RetriesHourlySixTimesThenWaitsForTheNextSlot(t *testing.T) {
	p := &fakeProvider{t: t, latestErr: fx.ErrUnavailable}
	// 00:00 Jakarta = 17:00 UTC the day before.
	clock := time.Date(2026, 12, 17, 17, 0, 0, 0, time.UTC)
	svc, _ := newService(t, p, clock)
	fn, wait := svc.Job()
	ctx := context.Background()

	for i := 1; i <= 6; i++ {
		if err := fn(ctx); err == nil {
			t.Fatal("want a failure")
		}
		if got := wait(); got != time.Hour {
			t.Fatalf("wait after failure %d = %v, want 1h", i, got)
		}
	}
	if err := fn(ctx); err == nil {
		t.Fatal("want a failure")
	}
	if got := wait(); got != 30*time.Minute {
		t.Errorf("wait after the 7th failure = %v, want the next 00:30 (30m away)", got)
	}

	// Success resets the count: the next failure is retried again.
	p.latestErr, p.latest = nil, fx.Quote{Date: day("2026-12-17"), Rate: rate(t, "18447")}
	if err := fn(ctx); err != nil {
		t.Fatal(err)
	}
	if got := wait(); got != 30*time.Minute {
		t.Errorf("wait after success = %v", got)
	}
	p.latestErr = fx.ErrUnavailable
	_ = fn(ctx)
	if got := wait(); got != time.Hour {
		t.Errorf("first failure after a success = %v, want 1h", got)
	}
}

func TestJob_UnsupportedPairIsNotRetried(t *testing.T) {
	svc, _ := newService(t, &fakeProvider{t: t, latestErr: fx.ErrUnsupported}, time.Date(2026, 12, 17, 17, 0, 0, 0, time.UTC))
	fn, wait := svc.Job()
	if err := fn(context.Background()); !errors.Is(err, fx.ErrUnsupported) {
		t.Fatal(err)
	}
	if got := wait(); got != 30*time.Minute {
		t.Errorf("wait = %v, want the next slot", got)
	}
}

func TestJob_SchedulesAt0030Jakarta(t *testing.T) {
	for _, tt := range []struct {
		utc  time.Time
		want time.Duration
	}{
		{time.Date(2026, 12, 17, 17, 29, 0, 0, time.UTC), time.Minute},                 // 00:29 WIB
		{time.Date(2026, 12, 17, 17, 30, 0, 0, time.UTC), 24 * time.Hour},              // exactly 00:30: tomorrow
		{time.Date(2026, 12, 17, 16, 0, 0, 0, time.UTC), 90 * time.Minute},             // 23:00 WIB
		{time.Date(2026, 12, 18, 10, 0, 0, 0, time.UTC), 7*time.Hour + 30*time.Minute}, // 17:00 WIB to 00:30 is 7h30m
	} {
		svc, _ := newService(t, &fakeProvider{t: t, latest: fx.Quote{Date: day("2026-12-17"), Rate: rate(t, "1")}}, tt.utc)
		fn, wait := svc.Job()
		if err := fn(context.Background()); err != nil {
			t.Fatal(err)
		}
		if got := wait(); got != tt.want {
			t.Errorf("at %s: wait = %v, want %v", tt.utc.Format(time.RFC3339), got, tt.want)
		}
	}
}
