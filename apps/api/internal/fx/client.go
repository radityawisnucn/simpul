package fx

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"sort"
	"time"
)

// DefaultBaseURL is Frankfurter's v1 API, which serves the ECB reference rates.
const DefaultBaseURL = "https://api.frankfurter.dev/v1"

// SourceName is stored with every rate (fx_rates.source).
const SourceName = "frankfurter-ecb"

// maxBody caps a response; a year of daily rates is about 20 KB.
const maxBody = 4 << 20

var (
	// ErrUnavailable is a provider that is down or answers nonsense: network error, timeout, 5xx, 429, bad JSON.
	// Retrying later may work.
	ErrUnavailable = errors.New("fx: rate provider unavailable")
	// ErrUnsupported is a provider that does not know the pair: 404 or 422, or an answer without IDR for USD.
	ErrUnsupported = errors.New("fx: rate provider does not support the currency pair")
)

// Quote is the USD to IDR rate of one rate date (a calendar date at 00:00 UTC).
type Quote struct {
	Date time.Time
	Rate Rate
}

// Provider is where rates come from. Tests use a fake; production uses Client.
type Provider interface {
	Latest(ctx context.Context) (Quote, error)
	// Range returns the rates published from..to inclusive, oldest first.
	Range(ctx context.Context, from, to time.Time) ([]Quote, error)
}

// Client talks to Frankfurter. The HTTP client and base URL are injected so tests never reach the network.
type Client struct {
	http *http.Client
	base string
}

func NewClient(hc *http.Client, baseURL string) *Client {
	return &Client{http: hc, base: baseURL}
}

type latestBody struct {
	Base  string                 `json:"base"`
	Date  string                 `json:"date"`
	Rates map[string]json.Number `json:"rates"`
}

type rangeBody struct {
	Base  string                            `json:"base"`
	Rates map[string]map[string]json.Number `json:"rates"`
}

func (c *Client) Latest(ctx context.Context) (Quote, error) {
	var b latestBody
	if err := c.get(ctx, "/latest", &b); err != nil {
		return Quote{}, err
	}
	if b.Base != USD {
		return Quote{}, fmt.Errorf("%w: base %q", ErrUnsupported, b.Base)
	}
	return quote(b.Date, b.Rates)
}

func (c *Client) Range(ctx context.Context, from, to time.Time) ([]Quote, error) {
	var b rangeBody
	if err := c.get(ctx, "/"+from.Format(time.DateOnly)+".."+to.Format(time.DateOnly), &b); err != nil {
		return nil, err
	}
	if b.Base != USD {
		return nil, fmt.Errorf("%w: base %q", ErrUnsupported, b.Base)
	}
	out := make([]Quote, 0, len(b.Rates))
	for date, rates := range b.Rates {
		q, err := quote(date, rates)
		if err != nil {
			return nil, err
		}
		out = append(out, q)
	}
	sort.Slice(out, func(i, j int) bool { return out[i].Date.Before(out[j].Date) })
	return out, nil
}

func quote(date string, rates map[string]json.Number) (Quote, error) {
	d, err := time.Parse(time.DateOnly, date)
	if err != nil {
		return Quote{}, fmt.Errorf("%w: bad date", ErrUnavailable)
	}
	raw, ok := rates[IDR]
	if !ok {
		return Quote{}, fmt.Errorf("%w: no %s rate", ErrUnsupported, IDR)
	}
	r, err := ParseRate(raw.String())
	if err != nil {
		return Quote{}, fmt.Errorf("%w: bad rate", ErrUnavailable)
	}
	return Quote{Date: d, Rate: r}, nil
}

func (c *Client) get(ctx context.Context, path string, into any) error {
	u := c.base + path + "?" + url.Values{"base": {USD}, "symbols": {IDR}}.Encode()
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, u, http.NoBody)
	if err != nil {
		return fmt.Errorf("%w: build request", ErrUnavailable)
	}
	resp, err := c.http.Do(req)
	if err != nil {
		// The error text can hold the URL; the class is all a caller needs.
		return fmt.Errorf("%w: request failed", ErrUnavailable)
	}
	defer func() { _ = resp.Body.Close() }()
	switch {
	case resp.StatusCode == http.StatusNotFound || resp.StatusCode == http.StatusUnprocessableEntity:
		return fmt.Errorf("%w: status %d", ErrUnsupported, resp.StatusCode)
	case resp.StatusCode != http.StatusOK:
		return fmt.Errorf("%w: status %d", ErrUnavailable, resp.StatusCode)
	}
	if err := json.NewDecoder(io.LimitReader(resp.Body, maxBody)).Decode(into); err != nil {
		return fmt.Errorf("%w: bad json", ErrUnavailable)
	}
	return nil
}
