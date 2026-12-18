package envelope

import (
	"context"
	"errors"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// Shortfall is what "Fill shortfalls" pre-fills for one Budget. Basis is LIMIT or TARGET.
type Shortfall struct {
	EnvelopeID     uuid.UUID
	SuggestedMinor int64
	Basis          string
}

// Shortfalls suggests, per active Budget, how much the account's cell lacks (FR-TRF-08). A Budget with a
// limit lacks what it may still spend in its window (BR-25) less what its cell on this account holds; a
// SAVINGS Budget with a target date gets its required contribution per income period (BR-29). Free Funds
// is not looked at, nothing is capped, and a Budget that lacks nothing is left out: the client compares
// the total with Free Funds.
//
// shortcut: the SAVINGS figure is not reduced by what was already set aside this income period; add that
// when the allocate screen needs it.
func (s *Service) Shortfalls(ctx context.Context, userID, accountID uuid.UUID) ([]Shortfall, error) {
	a, err := store.New(s.pool).GetAccount(ctx, store.GetAccountParams{UserID: userID, ID: accountID})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, fmt.Errorf("envelope: shortfalls: %w", account.ErrNotFound)
	}
	if err != nil {
		return nil, fmt.Errorf("envelope: shortfalls: get account: %w", err)
	}
	out := []Shortfall{}
	if !a.IsBudgeted {
		return out, nil
	}
	cur, err := s.Current(ctx, userID)
	if err != nil {
		return nil, fmt.Errorf("envelope: shortfalls: %w", err)
	}
	for _, e := range cur.Budgets {
		var held int64
		for _, c := range e.Cells {
			if c.AccountID == accountID {
				held = max(c.Balance.AmountMinor, 0)
			}
		}
		switch {
		case e.RemainingMinor != nil:
			if lack := *e.RemainingMinor - held; lack > 0 {
				out = append(out, Shortfall{EnvelopeID: e.ID, SuggestedMinor: lack, Basis: "LIMIT"})
			}
		case e.RequiredPerPeriodMinor != nil && *e.RequiredPerPeriodMinor > 0:
			out = append(out, Shortfall{EnvelopeID: e.ID, SuggestedMinor: *e.RequiredPerPeriodMinor, Basis: "TARGET"})
		}
	}
	return out, nil
}
