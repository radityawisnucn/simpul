package httpapi_test

import (
	"context"
	"net/http"
	"testing"
	"time"

	"github.com/radityawisnucn/simpul/apps/api/internal/market"
)

type fakeMarket struct{}

func (fakeMarket) Price(_ context.Context, _, symbol string) (market.Price, error) {
	switch symbol {
	case "BTC":
		return market.Price{Symbol: "BTC", USD: "48008.5", IDR: "887532387", Source: "test", FetchedAt: time.Now()}, nil
	case "ETH":
		return market.Price{}, market.ErrUnavailable
	}
	return market.Price{}, market.ErrUnknown
}

// Setup has no session yet, so the price is open.
func TestMarketPriceHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	get := func(q string) (int, map[string]any) {
		w := send(e.r, http.MethodGet, "/api/v1/market/price?"+q, "", "X-Client", "ios")
		return w.Code, decode(t, w)
	}
	if code, b := get("assetClass=CRYPTO&symbol=BTC"); code != http.StatusOK || b["usd"] != "48008.5" || b["idr"] != "887532387" || b["stale"] != false {
		t.Errorf("BTC = %d %v", code, b)
	}
	for q, want := range map[string]int{
		"assetClass=CRYPTO&symbol=NOPE": http.StatusNotFound, "assetClass=CRYPTO&symbol=ETH": http.StatusServiceUnavailable,
		"assetClass=CRYPTO": http.StatusBadRequest,
	} {
		if code, b := get(q); code != want {
			t.Errorf("%s = %d %v, want %d", q, code, b, want)
		}
	}
}
