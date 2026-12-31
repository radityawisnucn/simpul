package market

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"math/big"
	"strings"
	"sync"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/fx"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

const (
	// Interval is how often the assets that follow a price get the newest one.
	Interval = 15 * time.Minute
	// fresh is how old an answer may be before the source is asked again.
	fresh = 10 * time.Minute
	// pause keeps a source that is down from being asked on every request.
	pause = time.Minute
	// priceScale and maxIntDigits are the columns' numeric(20,4).
	priceScale   = 4
	maxIntDigits = 16
)

// Price is one stored price. Stale means the source did not give a newer one in time.
type Price struct {
	Symbol, USD, IDR, Source string
	FetchedAt                time.Time
	Stale                    bool
}

type Service struct {
	pool  *pgxpool.Pool
	src   Source
	clock func() time.Time
	log   *slog.Logger

	mu    sync.Mutex // one question to a source at a time
	asked map[string]time.Time
}

func NewService(pool *pgxpool.Pool, src Source, clock func() time.Time, log *slog.Logger) *Service {
	return &Service{pool: pool, src: src, clock: clock, log: log, asked: map[string]time.Time{}}
}

// Price is GET /market/price.
func (s *Service) Price(ctx context.Context, class, symbol string) (Price, error) {
	symbol = strings.ToUpper(strings.TrimSpace(symbol))
	if !Known(class, symbol) {
		return Price{}, ErrUnknown
	}
	p, err := s.stored(ctx, class, symbol)
	if err == nil && !p.Stale {
		return p, nil
	}
	if err != nil && !errors.Is(err, ErrUnavailable) {
		return Price{}, err
	}
	if rerr := s.refresh(ctx, class); rerr != nil {
		s.log.WarnContext(ctx, "market refresh failed", "class", class, "unavailable", errors.Is(rerr, ErrUnavailable))
	}
	return s.stored(ctx, class, symbol)
}

func (s *Service) stored(ctx context.Context, class, symbol string) (Price, error) {
	row, err := store.New(s.pool).GetMarketPrice(ctx, store.GetMarketPriceParams{AssetClass: class, Symbol: symbol})
	if errors.Is(err, pgx.ErrNoRows) {
		return Price{}, ErrUnavailable
	}
	if err != nil {
		return Price{}, fmt.Errorf("market: read price: %w", err)
	}
	return Price{Symbol: row.Symbol, USD: trim(row.Usd), IDR: trim(row.Idr), Source: row.Source, FetchedAt: row.FetchedAt,
		Stale: s.clock().Sub(row.FetchedAt) > fresh}, nil
}

func trim(s string) string {
	if strings.Contains(s, ".") {
		s = strings.TrimRight(strings.TrimRight(s, "0"), ".")
	}
	return s
}

// refresh stores the newest prices of a class. Callers that arrive while it runs wait and find them stored.
func (s *Service) refresh(ctx context.Context, class string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	now := s.clock()
	if last, ok := s.asked[class]; ok && now.Sub(last) < pause {
		return nil
	}
	s.asked[class] = now
	quotes, err := s.ask(ctx, class)
	if err != nil {
		return err
	}
	err = platform.WithTx(ctx, s.pool, func(q *store.Queries) error {
		for _, qt := range quotes {
			usd, okUSD := column(qt.USD, priceScale)
			// Rupiah below a sen mean nothing; a stablecoin still shows its cents.
			idr, okIDR := column(qt.IDR, 2)
			if !okUSD || !okIDR {
				continue
			}
			if err := q.UpsertMarketPrice(ctx, store.UpsertMarketPriceParams{
				AssetClass: qt.Class, Symbol: qt.Symbol, Usd: usd, Idr: idr, Source: qt.Source, FetchedAt: now,
			}); err != nil {
				return err
			}
		}
		return nil
	})
	if err != nil {
		return fmt.Errorf("market: store prices: %w", err)
	}
	return nil
}

func (s *Service) ask(ctx context.Context, class string) ([]Quote, error) {
	if class == "CRYPTO" {
		return s.src.Coins(ctx)
	}
	g, err := s.src.Gold(ctx)
	if err != nil {
		return nil, err
	}
	rate, err := fx.Latest(ctx, store.New(s.pool), s.clock())
	if errors.Is(err, fx.ErrNoRate) {
		return nil, fmt.Errorf("%w: no exchange rate for gold", ErrUnavailable)
	}
	if err != nil {
		return nil, err
	}
	perUSD, ok := new(big.Rat).SetString(rate.Rate.String())
	if !ok {
		return nil, fmt.Errorf("%w: bad exchange rate", ErrUnavailable)
	}
	g.IDR = new(big.Rat).Mul(g.USD, perUSD)
	return []Quote{g}, nil
}

// column is r as the price columns hold it; false when it rounds to nothing or does not fit.
func column(r *big.Rat, scale int) (string, bool) {
	if r == nil {
		return "", false
	}
	s := r.FloatString(scale)
	whole, _, _ := strings.Cut(s, ".")
	return s, strings.Trim(s, "0.") != "" && len(whole) <= maxIntDigits
}

// Sync is the job: new prices for the assets that follow one. Without such an asset no source is asked.
func (s *Service) Sync(ctx context.Context) error {
	q := store.New(s.pool)
	n, err := q.CountMarketFollowers(ctx)
	if err != nil {
		return fmt.Errorf("market: count followers: %w", err)
	}
	if n == 0 {
		return nil
	}
	// One source being down does not hold back the other.
	failed := errors.Join(s.refresh(ctx, "CRYPTO"), s.refresh(ctx, "GOLD"))
	if _, err := q.ApplyMarketPrices(ctx); err != nil {
		return errors.Join(failed, fmt.Errorf("market: apply prices: %w", err))
	}
	return failed
}
