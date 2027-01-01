package wealth_test

import (
	"context"
	"errors"
	"sync"
	"testing"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/wealth"
)

func coin(name, quantity, avg, price string) wealth.CreateInput {
	in := wealth.CreateInput{Class: "CRYPTO", Name: name, Quantity: quantity, CurrentPrice: price, QuoteCurrency: "IDR"}
	if avg != "" {
		in.AvgBuyPrice = &avg
	}
	return in
}

func make2(t *testing.T, s *wealth.Service, uid uuid.UUID, a, b wealth.CreateInput) (wealth.Asset, wealth.Asset) {
	t.Helper()
	var out [2]wealth.Asset
	for i, in := range []wealth.CreateInput{a, b} {
		var err error
		if out[i], err = s.Create(context.Background(), uid, in); err != nil {
			t.Fatal(err)
		}
	}
	return out[0], out[1]
}

func swapOf(a, b wealth.Asset, out, in string) wealth.SwapInput {
	return wealth.SwapInput{FromID: a.ID, FromVersion: a.Version, FromQuantity: out, ToID: b.ID, ToVersion: b.Version, ToQuantity: in}
}

func TestSwap_MovesUnitsAndTheAveragePrice(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	btc, sol := make2(t, s, uid, coin("Bitcoin", "0.5", "900", "1000"), coin("Solana", "2", "100", "130"))

	r, err := s.Swap(context.Background(), uid, swapOf(btc, sol, "0.2", "1"))
	if err != nil {
		t.Fatal(err)
	}
	if r.From.Quantity != "0.3" || *r.From.AvgBuyPrice != "900" || r.From.IsArchived {
		t.Errorf("from = %+v", r.From)
	}
	// (2 x 100 + 1 x 130) / 3
	if r.To.Quantity != "3" || *r.To.AvgBuyPrice != "110" {
		t.Errorf("to = %s at %s", r.To.Quantity, *r.To.AvgBuyPrice)
	}
	// The same request again: the versions have moved on.
	if _, err := s.Swap(context.Background(), uid, swapOf(btc, sol, "0.2", "1")); !errors.Is(err, wealth.ErrVersionConflict) {
		t.Errorf("repeat = %v, want a conflict", err)
	}
}

func TestSwap_AllOfItArchivesTheSource(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	a, b := make2(t, s, uid, coin("A", "3", "", "10"), coin("B", "1", "", "10"))
	r, err := s.Swap(context.Background(), uid, swapOf(a, b, "3", "0.12345678"))
	if err != nil {
		t.Fatal(err)
	}
	if !r.From.IsArchived || r.To.Quantity != "1.12345678" || r.To.AvgBuyPrice != nil {
		t.Errorf("result = %+v", r)
	}
	if _, err := s.Swap(context.Background(), uid, swapOf(r.From, r.To, "1", "1")); !errors.Is(err, wealth.ErrArchived) {
		t.Errorf("archived source = %v", err)
	}
}

func TestSwap_Refusals(t *testing.T) {
	s, pool := setup(t)
	uid, other := newUser(t, pool, false, "IDR"), newUser(t, pool, false, "IDR")
	a, b := make2(t, s, uid, coin("A", "3", "5", "10"), coin("B", "1", "5", "10"))
	deposit, err := s.Create(context.Background(), uid, wealth.CreateInput{Class: "DEPOSIT", Name: "D", CurrentPrice: "100", QuoteCurrency: "IDR"})
	if err != nil {
		t.Fatal(err)
	}
	try := func(user uuid.UUID, in wealth.SwapInput) error {
		_, err := s.Swap(context.Background(), user, in)
		return err
	}
	wantFields(t, try(uid, swapOf(a, a, "1", "1")), auth.FieldError{Field: "toId", Code: "INVALID"})
	wantFields(t, try(uid, swapOf(a, b, "0", "x")), auth.FieldError{Field: "fromQuantity", Code: "INVALID"}, auth.FieldError{Field: "toQuantity", Code: "INVALID"})
	wantFields(t, try(uid, swapOf(a, b, "3.1", "1")), auth.FieldError{Field: "fromQuantity", Code: "INSUFFICIENT"})
	wantFields(t, try(uid, swapOf(a, deposit, "1", "1")), auth.FieldError{Field: "toId", Code: "NOT_ALLOWED"})
	if err := try(other, swapOf(a, b, "1", "1")); !errors.Is(err, wealth.ErrNotFound) {
		t.Errorf("another user = %v, want not found", err)
	}
	groups, err := s.List(context.Background(), uid, wealth.ListInput{Class: ptr("CRYPTO")})
	if err != nil {
		t.Fatal(err)
	}
	for _, x := range groups[0].Assets {
		if x.Version != 0 {
			t.Errorf("a refusal wrote %s", x.Name)
		}
	}
}

// Opposite swaps of one pair at once: one wins, the other sees a stale version, nobody deadlocks.
func TestSwap_OppositeSwapsAtOnce(t *testing.T) {
	s, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	a, b := make2(t, s, uid, coin("A", "10", "", "1"), coin("B", "10", "", "1"))
	errs := make([]error, 10)
	var wg sync.WaitGroup
	for i := range errs {
		wg.Go(func() {
			in := swapOf(a, b, "1", "1")
			if i%2 == 1 {
				in = swapOf(b, a, "1", "1")
			}
			_, errs[i] = s.Swap(context.Background(), uid, in)
		})
	}
	wg.Wait()
	won := 0
	for _, err := range errs {
		if err == nil {
			won++
		} else if !errors.Is(err, wealth.ErrVersionConflict) {
			t.Errorf("err = %v", err)
		}
	}
	if won != 1 {
		t.Errorf("%d swaps won, want 1", won)
	}
}
