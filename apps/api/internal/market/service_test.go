package market_test

import (
	"context"
	"errors"
	"io"
	"log/slog"
	"math/big"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/market"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

type fakeSource struct {
	btcUSD, btcIDR string
	err            error
	coins, gold    int // calls
}

func rat(s string) *big.Rat { r, _ := new(big.Rat).SetString(s); return r }

func (f *fakeSource) Coins(context.Context) ([]market.Quote, error) {
	f.coins++
	if f.err != nil {
		return nil, f.err
	}
	return []market.Quote{{Class: "CRYPTO", Symbol: "BTC", Source: "test", USD: rat(f.btcUSD), IDR: rat(f.btcIDR)}}, nil
}

func (f *fakeSource) Gold(context.Context) (market.Quote, error) {
	f.gold++
	return market.Quote{Class: "GOLD", Symbol: "XAU", Source: "test", USD: rat("100.5")}, f.err
}

func setup(t *testing.T) (*market.Service, *fakeSource, *pgxpool.Pool, *time.Time) {
	t.Helper()
	pool := testdb.New(t)
	now := time.Now().Truncate(time.Second)
	src := &fakeSource{btcUSD: "48008.123456", btcIDR: "887532387.129"}
	return market.NewService(pool, src, func() time.Time { return now }, slog.New(slog.NewJSONHandler(io.Discard, nil))), src, pool, &now
}

func TestPrice_AsksOnceWhileFresh(t *testing.T) {
	svc, src, _, now := setup(t)
	ctx := context.Background()
	p, err := svc.Price(ctx, "CRYPTO", " btc ")
	if err != nil || p.Symbol != "BTC" || p.USD != "48008.1235" || p.IDR != "887532387.13" || p.Stale {
		t.Fatalf("Price = %+v, %v", p, err)
	}
	*now = now.Add(9 * time.Minute)
	if _, err := svc.Price(ctx, "CRYPTO", "BTC"); err != nil || src.coins != 1 {
		t.Errorf("fresh: %d calls, %v", src.coins, err)
	}
	*now = now.Add(2 * time.Minute)
	src.btcUSD = "50000"
	if p, err := svc.Price(ctx, "CRYPTO", "BTC"); err != nil || src.coins != 2 || p.USD != "50000" {
		t.Errorf("old: %+v, %d calls, %v", p, src.coins, err)
	}
}

// A source that is down leaves the last price, marked stale, and is not asked on every request.
func TestPrice_SourceDown(t *testing.T) {
	svc, src, _, now := setup(t)
	ctx := context.Background()
	src.err = market.ErrUnavailable
	for range 3 {
		if _, err := svc.Price(ctx, "CRYPTO", "BTC"); !errors.Is(err, market.ErrUnavailable) {
			t.Fatalf("err = %v", err)
		}
	}
	if src.coins != 1 {
		t.Errorf("asked %d times", src.coins)
	}
	src.err = nil
	*now = now.Add(2 * time.Minute)
	if _, err := svc.Price(ctx, "CRYPTO", "BTC"); err != nil {
		t.Fatal(err)
	}
	src.err = market.ErrUnavailable
	*now = now.Add(time.Hour)
	if p, err := svc.Price(ctx, "CRYPTO", "BTC"); err != nil || !p.Stale || p.USD != "48008.1235" {
		t.Errorf("stale = %+v, %v", p, err)
	}
}

func TestPrice_GoldInRupiahAndUnknownSymbols(t *testing.T) {
	svc, _, pool, now := setup(t)
	ctx := context.Background()
	if _, err := svc.Price(ctx, "GOLD", "XAU"); !errors.Is(err, market.ErrUnavailable) {
		t.Errorf("without a rate: %v", err)
	}
	if _, err := pool.Exec(ctx, `INSERT INTO fx_rates (base_currency, quote_currency, rate_date, rate, source) VALUES ('USD','IDR',current_date,18000,'test')`); err != nil {
		t.Fatal(err)
	}
	*now = now.Add(2 * time.Minute)
	if p, err := svc.Price(ctx, "GOLD", "XAU"); err != nil || p.USD != "100.5" || p.IDR != "1809000" {
		t.Errorf("gold = %+v, %v", p, err)
	}
	for _, s := range []string{"NOPE", ""} {
		if _, err := svc.Price(ctx, "CRYPTO", s); !errors.Is(err, market.ErrUnknown) {
			t.Errorf("%q: %v", s, err)
		}
	}
}

func addAsset(t *testing.T, pool *pgxpool.Pool, quantity, quote string, follows, archived bool) uuid.UUID {
	t.Helper()
	ctx := context.Background()
	var uid, id uuid.UUID
	if err := pool.QueryRow(ctx, `INSERT INTO users (email, password_hash, display_name) VALUES ($1, 'x', 'Rani') RETURNING id`, uuid.NewString()+"@example.com").Scan(&uid); err != nil {
		t.Fatal(err)
	}
	if err := pool.QueryRow(ctx, `INSERT INTO assets (user_id, asset_class, name, symbol, quantity, current_price, quote_currency, follows_market, is_archived, price_updated_at)
		VALUES ($1,'CRYPTO','Bitcoin','BTC',$2::text::numeric,1,$3,$4,$5, now() - interval '1 day') RETURNING id`, uid, quantity, quote, follows, archived).Scan(&id); err != nil {
		t.Fatal(err)
	}
	return id
}

func TestSync_OnlyMovesAssetsThatFollow(t *testing.T) {
	svc, src, pool, _ := setup(t)
	ctx := context.Background()
	manual := addAsset(t, pool, "1", "IDR", false, false)
	if err := svc.Sync(ctx); err != nil || src.coins+src.gold != 0 {
		t.Fatalf("nobody follows: %d calls, %v", src.coins+src.gold, err)
	}
	idr, usd := addAsset(t, pool, "0.5", "IDR", true, false), addAsset(t, pool, "0.5", "USD", true, false)
	archived, huge := addAsset(t, pool, "1", "IDR", true, true), addAsset(t, pool, "999999", "IDR", true, false)
	// Gold has no exchange rate here, so its half fails; the coins still move.
	if err := svc.Sync(ctx); !errors.Is(err, market.ErrUnavailable) {
		t.Errorf("err = %v", err)
	}
	for _, tt := range []struct {
		name string
		id   uuid.UUID
		want string
	}{{"rupiah", idr, "887532387.1300"}, {"dollar", usd, "48008.1235"}, {"manual", manual, "1.0000"}, {"archived", archived, "1.0000"}, {"past the ceiling", huge, "1.0000"}} {
		var got string
		var version int64
		if err := pool.QueryRow(ctx, `SELECT current_price::text, version FROM assets WHERE id = $1`, tt.id).Scan(&got, &version); err != nil || got != tt.want || version != 0 {
			t.Errorf("%s: price %s, version %d, %v", tt.name, got, version, err)
		}
	}
}
