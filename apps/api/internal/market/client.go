// Package market follows the price of the coins and the gold the app knows (ADR-0073). Prices are exact decimals
// (math/big), never float64, and hold nothing about a user.
package market

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"math/big"
	"net/http"
	"net/url"
	"slices"
	"strings"
)

const (
	DefaultCoinURL = "https://api.coingecko.com/api/v3"
	DefaultGoldURL = "https://api.gold-api.com"

	coinSource = "CoinGecko"
	goldSource = "gold-api.com"

	// Gold is the one symbol of its class: a gram of it.
	Gold = "XAU"

	maxBody = 1 << 20
)

var (
	ErrUnknown = errors.New("market: symbol is not followed")
	// ErrUnavailable is a source that is down or answers nonsense, with no earlier price to fall back on.
	ErrUnavailable = errors.New("market: no price available")
)

// gramsPerOunce is a troy ounce, the unit gold is quoted in.
var gramsPerOunce = big.NewRat(311034768, 10000000)

// coins maps a symbol to CoinGecko's id: symbols are not unique there. Only coins worth more than a cent, since a price
// keeps four decimals. The app has the same list (`asset_catalog.dart`).
var coins = map[string]string{
	"BTC": "bitcoin", "ETH": "ethereum", "SOL": "solana", "BNB": "binancecoin", "XRP": "ripple", "ADA": "cardano",
	"DOGE": "dogecoin", "TRX": "tron", "TON": "the-open-network", "AVAX": "avalanche-2", "DOT": "polkadot",
	"LINK": "chainlink", "LTC": "litecoin", "BCH": "bitcoin-cash", "XLM": "stellar", "NEAR": "near", "UNI": "uniswap",
	"ATOM": "cosmos", "ICP": "internet-computer", "APT": "aptos", "SUI": "sui", "ARB": "arbitrum", "OP": "optimism",
	"FIL": "filecoin", "AAVE": "aave", "HBAR": "hedera-hashgraph", "ETC": "ethereum-classic", "XMR": "monero",
	"USDT": "tether", "USDC": "usd-coin", "DAI": "dai",
}

// Known reports whether the price of symbol can be followed.
func Known(class, symbol string) bool {
	switch class {
	case "CRYPTO":
		_, ok := coins[symbol]
		return ok
	case "GOLD":
		return symbol == Gold
	}
	return false
}

// Quote is one price as the source gave it, worked out per unit. IDR is nil where the source has dollars only.
type Quote struct {
	Class, Symbol, Source string
	USD, IDR              *big.Rat
}

// Source is where prices come from. Tests use a fake; production uses Client.
type Source interface {
	Coins(ctx context.Context) ([]Quote, error)
	Gold(ctx context.Context) (Quote, error)
}

type Client struct {
	http       *http.Client
	coin, gold string
}

func NewClient(hc *http.Client, coinURL, goldURL string) *Client {
	return &Client{http: hc, coin: coinURL, gold: goldURL}
}

// Coins asks for every coin at once: one call whatever is held.
func (c *Client) Coins(ctx context.Context) ([]Quote, error) {
	ids := make([]string, 0, len(coins))
	for _, id := range coins {
		ids = append(ids, id)
	}
	slices.Sort(ids)
	var b map[string]map[string]json.Number
	q := url.Values{"ids": {strings.Join(ids, ",")}, "vs_currencies": {"usd,idr"}, "precision": {"full"}}
	if err := c.get(ctx, c.coin+"/simple/price?"+q.Encode(), &b); err != nil {
		return nil, err
	}
	var out []Quote
	for symbol, id := range coins {
		usd, okUSD := positive(b[id]["usd"])
		idr, okIDR := positive(b[id]["idr"])
		if okUSD && okIDR { // a coin the source dropped keeps its last price
			out = append(out, Quote{Class: "CRYPTO", Symbol: symbol, Source: coinSource, USD: usd, IDR: idr})
		}
	}
	if len(out) == 0 {
		return nil, fmt.Errorf("%w: no coin in the answer", ErrUnavailable)
	}
	return out, nil
}

// Gold is the world price of a gram.
func (c *Client) Gold(ctx context.Context) (Quote, error) {
	var b struct {
		Currency string      `json:"currency"`
		Price    json.Number `json:"price"`
	}
	if err := c.get(ctx, c.gold+"/price/"+Gold, &b); err != nil {
		return Quote{}, err
	}
	ounce, ok := positive(b.Price)
	if !ok || b.Currency != "USD" {
		return Quote{}, fmt.Errorf("%w: bad gold price", ErrUnavailable)
	}
	return Quote{Class: "GOLD", Symbol: Gold, Source: goldSource, USD: new(big.Rat).Quo(ounce, gramsPerOunce)}, nil
}

func positive(n json.Number) (*big.Rat, bool) {
	if len(n) > 40 { // an exponent could blow the number up
		return nil, false
	}
	r, ok := new(big.Rat).SetString(string(n))
	return r, ok && r.Sign() > 0
}

func (c *Client) get(ctx context.Context, u string, into any) error {
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, u, http.NoBody)
	if err != nil {
		return fmt.Errorf("%w: build request", ErrUnavailable)
	}
	resp, err := c.http.Do(req)
	if err != nil {
		return fmt.Errorf("%w: request failed", ErrUnavailable)
	}
	defer func() { _ = resp.Body.Close() }()
	if resp.StatusCode != http.StatusOK {
		return fmt.Errorf("%w: status %d", ErrUnavailable, resp.StatusCode)
	}
	if err := json.NewDecoder(io.LimitReader(resp.Body, maxBody)).Decode(into); err != nil {
		return fmt.Errorf("%w: bad json", ErrUnavailable)
	}
	return nil
}
