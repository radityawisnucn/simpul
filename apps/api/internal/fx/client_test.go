package fx

import (
	"context"
	"errors"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"
)

func newTestClient(t *testing.T, h http.HandlerFunc) *Client {
	t.Helper()
	srv := httptest.NewServer(h)
	t.Cleanup(srv.Close)
	return NewClient(srv.Client(), srv.URL)
}

func reply(status int, body string) http.HandlerFunc {
	return func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(status)
		_, _ = io.WriteString(w, body)
	}
}

func TestClient_Latest(t *testing.T) {
	var path, query string
	c := newTestClient(t, func(w http.ResponseWriter, r *http.Request) {
		path, query = r.URL.Path, r.URL.RawQuery
		_, _ = io.WriteString(w, `{"amount":1.0,"base":"USD","date":"2026-12-17","rates":{"IDR":18447.5}}`)
	})
	q, err := c.Latest(context.Background())
	if err != nil {
		t.Fatal(err)
	}
	if path != "/latest" || query != "base=USD&symbols=IDR" {
		t.Errorf("request = %s?%s", path, query)
	}
	if q.Date.Format(time.DateOnly) != "2026-12-17" || q.Rate.String() != "18447.5" {
		t.Errorf("quote = %v %s", q.Date, q.Rate)
	}
}

func TestClient_Range(t *testing.T) {
	var path string
	c := newTestClient(t, func(w http.ResponseWriter, r *http.Request) {
		path = r.URL.Path
		_, _ = io.WriteString(w, `{"base":"USD","rates":{"2026-12-02":{"IDR":18412},"2026-12-01":{"IDR":18361.25}}}`)
	})
	from := time.Date(2026, 12, 1, 0, 0, 0, 0, time.UTC)
	to := time.Date(2026, 12, 4, 0, 0, 0, 0, time.UTC)
	qs, err := c.Range(context.Background(), from, to)
	if err != nil {
		t.Fatal(err)
	}
	if path != "/2026-12-01..2026-12-04" {
		t.Errorf("path = %s", path)
	}
	if len(qs) != 2 || qs[0].Date.Format(time.DateOnly) != "2026-12-01" || qs[0].Rate.String() != "18361.25" || qs[1].Rate.String() != "18412" {
		t.Errorf("quotes = %+v", qs)
	}
}

func TestClient_Errors(t *testing.T) {
	tests := []struct {
		name    string
		h       http.HandlerFunc
		want    error
		notWant error
	}{
		{"5xx", reply(503, `oops`), ErrUnavailable, ErrUnsupported},
		{"429", reply(429, `slow down`), ErrUnavailable, ErrUnsupported},
		{"bad json", reply(200, `{not json`), ErrUnavailable, ErrUnsupported},
		{"empty body", reply(200, ``), ErrUnavailable, ErrUnsupported},
		{"404 is unsupported", reply(404, `{"message":"not found"}`), ErrUnsupported, ErrUnavailable},
		{"422 is unsupported", reply(422, `{"message":"invalid"}`), ErrUnsupported, ErrUnavailable},
		{"no IDR in the answer", reply(200, `{"base":"USD","date":"2026-12-17","rates":{}}`), ErrUnsupported, ErrUnavailable},
		{"other base", reply(200, `{"base":"EUR","date":"2026-12-17","rates":{"IDR":1}}`), ErrUnsupported, ErrUnavailable},
		{"bad date", reply(200, `{"base":"USD","date":"17-12-2026","rates":{"IDR":1}}`), ErrUnavailable, ErrUnsupported},
		{"negative rate", reply(200, `{"base":"USD","date":"2026-12-17","rates":{"IDR":-5}}`), ErrUnavailable, ErrUnsupported},
		{"string rate", reply(200, `{"base":"USD","date":"2026-12-17","rates":{"IDR":"abc"}}`), ErrUnavailable, ErrUnsupported},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			c := newTestClient(t, tt.h)
			_, err := c.Latest(context.Background())
			if !errors.Is(err, tt.want) || errors.Is(err, tt.notWant) {
				t.Errorf("Latest err = %v, want %v and not %v", err, tt.want, tt.notWant)
			}
		})
	}
}

func TestClient_RangeErrors(t *testing.T) {
	now := time.Now()
	c := newTestClient(t, reply(500, ``))
	if _, err := c.Range(context.Background(), now, now); !errors.Is(err, ErrUnavailable) {
		t.Errorf("5xx err = %v", err)
	}
	c = newTestClient(t, reply(200, `{"base":"USD","rates":{"2026-12-01":{"EUR":1}}}`))
	if _, err := c.Range(context.Background(), now, now); !errors.Is(err, ErrUnsupported) {
		t.Errorf("missing IDR err = %v", err)
	}
	c = newTestClient(t, reply(404, `{}`))
	if _, err := c.Range(context.Background(), now, now); !errors.Is(err, ErrUnsupported) {
		t.Errorf("404 err = %v", err)
	}
}

func TestClient_NetworkErrorIsUnavailable(t *testing.T) {
	srv := httptest.NewServer(http.NotFoundHandler())
	url := srv.URL
	srv.Close() // nothing listens any more
	_, err := NewClient(http.DefaultClient, url).Latest(context.Background())
	if !errors.Is(err, ErrUnavailable) {
		t.Errorf("err = %v", err)
	}
}

func TestClient_TimeoutIsUnavailable(t *testing.T) {
	release := make(chan struct{})
	c := newTestClient(t, func(http.ResponseWriter, *http.Request) { <-release })
	t.Cleanup(func() { close(release) })
	ctx, cancel := context.WithTimeout(context.Background(), 50*time.Millisecond)
	defer cancel()
	if _, err := c.Latest(ctx); !errors.Is(err, ErrUnavailable) {
		t.Errorf("err = %v", err)
	}
}

func TestClient_UsesAFakeRoundTripper(t *testing.T) {
	rt := roundTripFunc(func(r *http.Request) (*http.Response, error) {
		if r.URL.Host != "fx.invalid" {
			t.Errorf("host = %s", r.URL.Host)
		}
		return &http.Response{StatusCode: 200, Body: io.NopCloser(strings.NewReader(`{"base":"USD","date":"2026-12-17","rates":{"IDR":1}}`)), Header: http.Header{}}, nil
	})
	if _, err := NewClient(&http.Client{Transport: rt}, "http://fx.invalid").Latest(context.Background()); err != nil {
		t.Fatal(err)
	}
}

type roundTripFunc func(*http.Request) (*http.Response, error)

func (f roundTripFunc) RoundTrip(r *http.Request) (*http.Response, error) { return f(r) }
