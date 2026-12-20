package wealth

import (
	"context"
	"fmt"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/fx"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// Summary is GET /wealth/summary (FR-WLT-03, BR-32). Every figure is in DisplayCurrency; each item was converted
// and rounded on its own (BR-28) before it was added to a total.
type Summary struct {
	DisplayCurrency  string
	AccountsTotal    Money // active Wallets, Pockets included once (INV-9)
	TotalInvestments Money // every non-debt asset
	Debts            Money
	NetWorth         Money // accounts + investments - debts
	Allocation       []Allocation
	PnL              *TotalPnL // nil when no asset has an average buy price
	Assets           []SummaryAsset
	Fx               *FxStamp // nil when nothing needed a rate
}

// Allocation is the share of one class in the total investments.
type Allocation struct {
	Class    string
	Value    Money
	SharePct string
}

// TotalPnL sums the converted PnL of the assets that have a cost; Pct is over their converted cost.
type TotalPnL struct {
	Amount Money
	Pct    *string
}

// SummaryAsset is one asset in the display currency. PnL and PnLPct are nil without an average buy price and
// for debts.
type SummaryAsset struct {
	ID            uuid.UUID
	Class, Name   string
	Symbol        *string
	QuoteCurrency string
	Value         Money
	PnL           *Money
	PnLPct        *string
}

// FxStamp names the rate behind the converted figures: its date, when it was last stored and whether it is stale.
type FxStamp struct {
	Rate      string
	RateDate  time.Time
	FetchedAt time.Time
	Stale     bool
}

// Summary builds the wealth summary for a display currency (default: the user's base currency).
func (s *Service) Summary(ctx context.Context, userID uuid.UUID, display string) (Summary, error) {
	q := store.New(s.pool)
	if display == "" {
		u, err := q.GetUserByID(ctx, userID)
		if err != nil {
			return Summary{}, fmt.Errorf("wealth: summary: user: %w", err)
		}
		display = u.BaseCurrency
	}
	if display != fx.IDR && display != fx.USD {
		return Summary{}, &auth.ValidationError{Fields: []auth.FieldError{{Field: "displayCurrency", Code: "INVALID"}}}
	}
	list, err := s.accounts.List(ctx, userID, false)
	if err != nil {
		return Summary{}, fmt.Errorf("wealth: summary: %w", err)
	}
	var wallets []Money
	for _, g := range list.Groups {
		for _, a := range g.Accounts {
			wallets = append(wallets, Money{AmountMinor: a.Balance.AmountMinor, Currency: a.Balance.Currency})
		}
	}
	groups, err := s.List(ctx, userID, ListInput{})
	if err != nil {
		return Summary{}, err
	}
	var assets []Asset
	for _, g := range groups {
		assets = append(assets, g.Assets...)
	}
	out, err := compute(display, wallets, assets, func() (fx.Reference, error) { return fx.Latest(ctx, q, s.clock()) })
	if err != nil {
		return Summary{}, fmt.Errorf("wealth: summary: %w", err)
	}
	return out, nil
}

// compute is the BR-32 arithmetic. rate is called at most once, and only when an item is not in the display
// currency; fx.ErrNoRate from it is returned as is.
func compute(display string, wallets []Money, assets []Asset, rate func() (fx.Reference, error)) (Summary, error) {
	var ref *fx.Reference
	conv := func(m Money) (int64, error) {
		if m.Currency == display {
			return m.AmountMinor, nil
		}
		if ref == nil {
			r, err := rate()
			if err != nil {
				return 0, err
			}
			ref = &r
		}
		return fx.Convert(m.AmountMinor, m.Currency, display, ref.Rate)
	}

	out := Summary{DisplayCurrency: display, Allocation: []Allocation{}, Assets: []SummaryAsset{}}
	var accounts, invest, debts, pnlSum, costSum int64
	hasPnL := false
	byClass := map[string]int64{}
	for _, w := range wallets {
		v, err := conv(w)
		if err != nil {
			return Summary{}, err
		}
		accounts += v
	}
	for _, a := range assets {
		v, err := conv(a.Value)
		if err != nil {
			return Summary{}, err
		}
		sa := SummaryAsset{ID: a.ID, Class: a.Class, Name: a.Name, Symbol: a.Symbol, QuoteCurrency: a.QuoteCurrency,
			Value: Money{AmountMinor: v, Currency: display}}
		if a.Class == "DEBT" {
			debts += v
			out.Assets = append(out.Assets, sa)
			continue
		}
		invest += v
		byClass[a.Class] += v
		if a.PnL != nil && a.Cost != nil {
			p, err := conv(*a.PnL)
			if err != nil {
				return Summary{}, err
			}
			c, err := conv(*a.Cost)
			if err != nil {
				return Summary{}, err
			}
			pnlSum, costSum, hasPnL = pnlSum+p, costSum+c, true
			sa.PnL, sa.PnLPct = &Money{AmountMinor: p, Currency: display}, a.PnLPct
		}
		out.Assets = append(out.Assets, sa)
	}

	for _, c := range classes {
		if v, ok := byClass[c]; ok {
			out.Allocation = append(out.Allocation, Allocation{Class: c, Value: Money{AmountMinor: v, Currency: display}, SharePct: Share(v, invest)})
		}
	}
	if hasPnL {
		out.PnL = &TotalPnL{Amount: Money{AmountMinor: pnlSum, Currency: display}}
		// PnL % of the total: cost is costSum and value is costSum+pnlSum, both already converted.
		if _, pct := PnL(costSum+pnlSum, costSum); pct != "" {
			out.PnL.Pct = &pct
		}
	}
	out.AccountsTotal = Money{AmountMinor: accounts, Currency: display}
	out.TotalInvestments = Money{AmountMinor: invest, Currency: display}
	out.Debts = Money{AmountMinor: debts, Currency: display}
	out.NetWorth = Money{AmountMinor: accounts + invest - debts, Currency: display}
	if ref != nil {
		out.Fx = &FxStamp{Rate: ref.Rate.String(), RateDate: ref.Date, FetchedAt: ref.FetchedAt, Stale: ref.Stale}
	}
	return out, nil
}
