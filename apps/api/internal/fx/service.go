package fx

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

const (
	// staleAfterDays is FR-FX-03: a rate dated more than this many days ago is flagged stale.
	staleAfterDays = 4
	// maxRetries is FR-FX-01: hourly retries after a failed run, 6 at most.
	maxRetries = 6
	// backfillYears is how much history a first start loads, so backdated journals convert (BR-35).
	backfillYears = 5
	// backfillSlackDays tolerates weekends and holidays at the old end of the history.
	backfillSlackDays = 7
	// chunkDays keeps each time-series request short enough for Frankfurter to answer daily rates.
	chunkDays = 360
)

// ErrNoRate means no reference rate is stored yet.
var ErrNoRate = errors.New("fx: no reference rate stored")

// wib is Asia/Jakarta, which has no daylight saving; a fixed zone needs no tzdata in the image.
var wib = time.FixedZone("Asia/Jakarta", 7*60*60)

// Reference is one stored rate. Stale is set relative to the clock the reader was given (FR-FX-03).
type Reference struct {
	Rate      Rate
	Date      time.Time // rate date, 00:00 UTC
	Source    string
	FetchedAt time.Time
	Stale     bool
}

// utcDay is the calendar day of a stored date as UTC midnight.
func utcDay(t time.Time) time.Time {
	return time.Date(t.Year(), t.Month(), t.Day(), 0, 0, 0, 0, time.UTC)
}

func localDate(t time.Time) time.Time {
	y, m, d := t.In(wib).Date()
	return time.Date(y, m, d, 0, 0, 0, 0, time.UTC)
}

func pgDate(d time.Time) pgtype.Date { return pgtype.Date{Time: d, Valid: true} }

func reference(date pgtype.Date, rate, source string, fetchedAt, now time.Time) (Reference, error) {
	r, err := ParseRate(rate)
	if err != nil {
		return Reference{}, fmt.Errorf("fx: stored rate: %w", err)
	}
	d := utcDay(date.Time)
	return Reference{Rate: r, Date: d, Source: source, FetchedAt: fetchedAt,
		Stale: localDate(now).Sub(d) > staleAfterDays*24*time.Hour}, nil
}

// Latest is the newest stored rate, or ErrNoRate.
func Latest(ctx context.Context, q *store.Queries, now time.Time) (Reference, error) {
	row, err := q.LatestFxRate(ctx, store.LatestFxRateParams{BaseCurrency: USD, QuoteCurrency: IDR})
	if errors.Is(err, pgx.ErrNoRows) {
		return Reference{}, ErrNoRate
	}
	if err != nil {
		return Reference{}, fmt.Errorf("fx: latest: %w", err)
	}
	return reference(row.RateDate, row.Rate, row.Source, row.FetchedAt, now)
}

// For is the rate that applies to a local date (BR-35): the latest on or before it, else the oldest stored one.
// ErrNoRate when the table is empty.
func For(ctx context.Context, q *store.Queries, date, now time.Time) (Reference, error) {
	row, err := q.FxRateOnOrBefore(ctx, store.FxRateOnOrBeforeParams{BaseCurrency: USD, QuoteCurrency: IDR, OnOrBefore: pgDate(localDate(date))})
	if err == nil {
		return reference(row.RateDate, row.Rate, row.Source, row.FetchedAt, now)
	}
	if !errors.Is(err, pgx.ErrNoRows) {
		return Reference{}, fmt.Errorf("fx: rate on or before: %w", err)
	}
	old, err := q.OldestFxRate(ctx, store.OldestFxRateParams{BaseCurrency: USD, QuoteCurrency: IDR})
	if errors.Is(err, pgx.ErrNoRows) {
		return Reference{}, ErrNoRate
	}
	if err != nil {
		return Reference{}, fmt.Errorf("fx: oldest: %w", err)
	}
	return reference(old.RateDate, old.Rate, old.Source, old.FetchedAt, now)
}

// Service stores rates from a Provider and reads them back.
type Service struct {
	pool  *pgxpool.Pool
	src   Provider
	clock func() time.Time
	log   *slog.Logger
}

func NewService(pool *pgxpool.Pool, src Provider, clock func() time.Time, log *slog.Logger) *Service {
	return &Service{pool: pool, src: src, clock: clock, log: log}
}

// Latest is GET /fx/latest.
func (s *Service) Latest(ctx context.Context) (Reference, error) {
	return Latest(ctx, store.New(s.pool), s.clock())
}

// Sync makes one attempt: store the newest rate, then fill in any missing history. A day the ECB did not publish
// comes back with the last business day's date, so the upsert lands on the row that already exists.
func (s *Service) Sync(ctx context.Context) error {
	q := store.New(s.pool)
	today := localDate(s.clock())
	latest, err := s.src.Latest(ctx)
	if err != nil {
		return fmt.Errorf("fx: sync latest: %w", err)
	}
	if latest.Date.After(today.AddDate(0, 0, 1)) {
		return fmt.Errorf("fx: sync latest: %w: rate date in the future", ErrUnavailable)
	}
	if err := upsert(ctx, q, latest); err != nil {
		return err
	}
	return s.backfill(ctx, q, today)
}

// backfill loads the years before the oldest stored rate, newest chunk first, so an attempt that fails halfway is
// resumed by the next one instead of being skipped.
func (s *Service) backfill(ctx context.Context, q *store.Queries, today time.Time) error {
	start := today.AddDate(-backfillYears, 0, 0)
	old, err := q.OldestFxRate(ctx, store.OldestFxRateParams{BaseCurrency: USD, QuoteCurrency: IDR})
	if err != nil {
		return fmt.Errorf("fx: backfill: oldest: %w", err)
	}
	oldest := utcDay(old.RateDate.Time)
	if oldest.Sub(start) <= backfillSlackDays*24*time.Hour {
		return nil
	}
	for to := oldest.AddDate(0, 0, -1); !to.Before(start); {
		from := to.AddDate(0, 0, -(chunkDays - 1))
		if from.Before(start) {
			from = start
		}
		quotes, err := s.src.Range(ctx, from, to)
		if err != nil {
			return fmt.Errorf("fx: backfill: %w", err)
		}
		for _, qt := range quotes {
			if err := upsert(ctx, q, qt); err != nil {
				return err
			}
		}
		to = from.AddDate(0, 0, -1)
	}
	return nil
}

func upsert(ctx context.Context, q *store.Queries, qt Quote) error {
	err := q.UpsertFxRate(ctx, store.UpsertFxRateParams{
		BaseCurrency: USD, QuoteCurrency: IDR, RateDate: pgDate(qt.Date), Rate: qt.Rate.String(), Source: SourceName,
	})
	if err != nil {
		return fmt.Errorf("fx: store rate: %w", err)
	}
	return nil
}

// Class names why a run failed, for the log: it never includes the error text, which may hold a URL.
func Class(err error) string {
	switch {
	case errors.Is(err, ErrUnsupported):
		return "unsupported"
	case errors.Is(err, ErrUnavailable):
		return "unavailable"
	default:
		return "storage"
	}
}

// Job returns the pieces for platform.Every(ctx, 0, wait, ...): fn runs one Sync, wait says how long to sleep
// after it. The first run happens at start (the backfill); then a failure is retried hourly up to 6 times, and
// otherwise the next run is the following 00:30 Asia/Jakarta (FR-FX-01). A provider that does not know the pair
// is not retried. fn and wait run in one goroutine, so the counter needs no lock.
func (s *Service) Job() (fn func(context.Context) error, wait func() time.Duration) {
	failures := 0
	fn = func(ctx context.Context) error {
		err := s.Sync(ctx)
		if err == nil {
			failures = 0
			return nil
		}
		failures++
		if errors.Is(err, ErrUnsupported) {
			failures = maxRetries + 1
		}
		s.log.Warn("fx sync failed", "class", Class(err), "attempt", failures)
		return err
	}
	wait = func() time.Duration {
		if failures >= 1 && failures <= maxRetries {
			return time.Hour
		}
		failures = 0
		return untilNext(s.clock())
	}
	return fn, wait
}

// untilNext is the time to the next 00:30 Asia/Jakarta after now.
func untilNext(now time.Time) time.Duration {
	local := now.In(wib)
	next := time.Date(local.Year(), local.Month(), local.Day(), 0, 30, 0, 0, wib)
	if !next.After(local) {
		next = next.AddDate(0, 0, 1)
	}
	return next.Sub(local)
}
