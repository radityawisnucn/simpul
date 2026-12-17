package envelope

import (
	"context"
	"fmt"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/budget"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// Current is the running income period (FR-BUD-01). Nothing of it is stored (FR-BUD-02).
type Current struct {
	Currency               string
	Frequency              string
	Period                 budget.Window
	FreeFundsTotalMinor    int64
	ExpectedLeftMinor      int64      // BR-31
	SafeToSpendPerDayMinor int64      // BR-46
	Budgets                []Envelope // active ones with their cells, Free Funds left out
}

// Current adds up the active Budgets and Free Funds for the period that holds today.
//
// shortcut: there are no recurring items yet, so the projection is what budgeted accounts hold and
// nothing is kept back for bills. TKT-16 adds both to ExpectedLeftMinor and SafeToSpendPerDayMinor.
func (s *Service) Current(ctx context.Context, userID uuid.UUID) (Current, error) {
	q := store.New(s.pool)
	rows, err := q.ListEnvelopes(ctx, store.ListEnvelopesParams{UserID: userID})
	if err != nil {
		return Current{}, fmt.Errorf("envelope: current: %w", err)
	}
	es := make([]Envelope, len(rows))
	for i, r := range rows {
		es[i] = toEnvelope(r)
	}
	cal, err := s.fill(ctx, q, userID, es, true)
	if err != nil {
		return Current{}, fmt.Errorf("envelope: current: %w", err)
	}

	out := Current{
		Currency: cal.currency, Frequency: cal.schedule.Frequency,
		Period: cal.schedule.Period(cal.today), Budgets: []Envelope{},
	}
	var pool int64
	for _, e := range es {
		// Every cell of a budgeted account, so this adds up to their balances (INV-2).
		out.ExpectedLeftMinor += e.Total.AmountMinor
		if e.IsSystem {
			out.FreeFundsTotalMinor = e.Total.AmountMinor
			pool += e.Total.AmountMinor
			continue
		}
		out.Budgets = append(out.Budgets, e)
		if *e.Kind == "SAVINGS" {
			continue
		}
		for _, c := range e.Cells {
			pool += max(c.Balance.AmountMinor, 0)
		}
	}
	out.SafeToSpendPerDayMinor = budget.SafeToSpendPerDay(pool, cal.today, out.Period.End)
	return out, nil
}

// OverspentCells are the cells of e that end below zero (BR-03), in the order they were read.
func (e Envelope) OverspentCells() []Cell {
	var out []Cell
	for _, c := range e.Cells {
		if c.Balance.AmountMinor < 0 {
			out = append(out, c)
		}
	}
	return out
}
