package envelope

import (
	"context"
	"fmt"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/budget"
	"github.com/radityawisnucn/simpul/apps/api/internal/recurring"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// Current is the running income period (FR-BUD-01). Nothing of it is stored (FR-BUD-02).
type Current struct {
	Currency               string
	Frequency              string
	Period                 budget.Window
	FreeFundsTotalMinor    int64
	ExpectedLeftMinor      int64      // BR-31
	IncomeDueMinor         int64      // active INCOME items due by the period end, overdue included (BR-31)
	BillsDueMinor          int64      // the same for EXPENSE items (BR-31, BR-46)
	SafeToSpendPerDayMinor int64      // BR-46
	Budgets                []Envelope // active ones with their cells, Free Funds left out
}

// Current adds up the active Budgets and Free Funds for the period that holds today.
// Recurring items on budgeted accounts add their income to the projection and take their bills out of it and
// out of what is safe to spend (BR-31, BR-46).
func (s *Service) Current(ctx context.Context, userID uuid.UUID) (Current, error) {
	q := store.New(s.pool)
	rows, err := q.ListEnvelopes(ctx, store.ListEnvelopesParams{UserID: userID})
	if err != nil {
		return Current{}, fmt.Errorf("envelope: current: %w", err)
	}
	es := make([]Envelope, len(rows))
	for i, r := range rows {
		if es[i], err = toEnvelope(r); err != nil {
			return Current{}, fmt.Errorf("envelope: current: %w", err)
		}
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
	var freeFunds []Cell
	saving, spending := map[uuid.UUID]bool{}, map[uuid.UUID]bool{} // accounts with money for a goal, for NEEDS or WANTS
	for _, e := range es {
		// Every cell of a budgeted account, so this adds up to their balances (INV-2).
		out.ExpectedLeftMinor += e.Total.AmountMinor
		if e.IsSystem {
			out.FreeFundsTotalMinor = e.Total.AmountMinor
			freeFunds = e.Cells
			continue
		}
		out.Budgets = append(out.Budgets, e)
		for _, c := range e.Cells {
			switch {
			case c.Balance.AmountMinor <= 0:
			case *e.Kind == "SAVINGS":
				saving[c.AccountID] = true
			default:
				spending[c.AccountID] = true
				pool += c.Balance.AmountMinor
			}
		}
	}
	for _, c := range freeFunds {
		// A Pocket for saving adds nothing (BR-46); what it is short of still counts.
		if c.isPocket && c.Balance.AmountMinor > 0 && saving[c.AccountID] && !spending[c.AccountID] {
			continue
		}
		pool += c.Balance.AmountMinor
	}
	out.IncomeDueMinor, out.BillsDueMinor, err = recurring.DueBy(ctx, q, userID, cal.today, out.Period.End)
	if err != nil {
		return Current{}, fmt.Errorf("envelope: current: %w", err)
	}
	out.ExpectedLeftMinor += out.IncomeDueMinor - out.BillsDueMinor
	out.SafeToSpendPerDayMinor = budget.SafeToSpendPerDay(pool-out.BillsDueMinor, cal.today, out.Period.End)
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
