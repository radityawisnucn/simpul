package market

import (
	"context"
	"errors"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func newTestClient(t *testing.T, status int, body string) (*Client, *http.Request) {
	t.Helper()
	var got http.Request
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		got = *r
		w.WriteHeader(status)
		_, _ = io.WriteString(w, body)
	}))
	t.Cleanup(srv.Close)
	return NewClient(srv.Client(), srv.URL, srv.URL), &got
}

func TestClient_Coins(t *testing.T) {
	// A coin that is missing, zero or absurd is left out; the rest still counts.
	c, req := newTestClient(t, 200, `{"bitcoin":{"usd":48008.5,"idr":887532387},"solana":{"usd":0,"idr":0},"ripple":{"usd":1e999999999,"idr":1}}`)
	qs, err := c.Coins(context.Background())
	if err != nil || len(qs) != 1 {
		t.Fatalf("Coins = %+v, %v", qs, err)
	}
	if q := qs[0]; q.Symbol != "BTC" || q.Class != "CRYPTO" || q.USD.FloatString(1) != "48008.5" || q.IDR.FloatString(0) != "887532387" {
		t.Errorf("quote = %+v", q)
	}
	if req.URL.Path != "/simple/price" || !strings.Contains(req.URL.Query().Get("ids"), "bitcoin") || req.URL.Query().Get("vs_currencies") != "usd,idr" {
		t.Errorf("request = %s", req.URL)
	}
}

func TestClient_GoldIsPerGram(t *testing.T) {
	c, req := newTestClient(t, 200, `{"currency":"USD","price":3110.34768}`)
	q, err := c.Gold(context.Background())
	if err != nil || q.USD.FloatString(4) != "100.0000" || q.Symbol != "XAU" || q.Class != "GOLD" || q.IDR != nil {
		t.Errorf("Gold = %+v, %v", q, err)
	}
	if req.URL.Path != "/price/XAU" {
		t.Errorf("path = %s", req.URL.Path)
	}
}

func TestClient_BadAnswersAreUnavailable(t *testing.T) {
	for name, tt := range map[string]struct {
		status int
		body   string
	}{
		"limited": {429, `{}`}, "not json": {200, `<html>`}, "empty": {200, `{}`}, "other currency": {200, `{"currency":"EUR","price":3000}`},
	} {
		c, _ := newTestClient(t, tt.status, tt.body)
		if _, err := c.Gold(context.Background()); !errors.Is(err, ErrUnavailable) {
			t.Errorf("%s: Gold err = %v", name, err)
		}
		if name == "other currency" {
			continue
		}
		if _, err := c.Coins(context.Background()); !errors.Is(err, ErrUnavailable) {
			t.Errorf("%s: Coins err = %v", name, err)
		}
	}
}

func TestKnown(t *testing.T) {
	for _, tt := range []struct {
		class, symbol string
		want          bool
	}{{"CRYPTO", "BTC", true}, {"CRYPTO", "XAU", false}, {"GOLD", "XAU", true}, {"STOCK", "AAPL", false}, {"CRYPTO", "NOPE", false}} {
		if got := Known(tt.class, tt.symbol); got != tt.want {
			t.Errorf("Known(%s, %s) = %v", tt.class, tt.symbol, got)
		}
	}
}
