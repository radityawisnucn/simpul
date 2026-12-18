package envelope_test

import (
	"context"
	"errors"
	"testing"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/envelope"
)

func (w *world) shortfalls(t *testing.T) map[uuid.UUID]envelope.Shortfall {
	t.Helper()
	list, err := w.budgets.Shortfalls(context.Background(), w.uid, w.account)
	if err != nil {
		t.Fatalf("shortfalls: %v", err)
	}
	out := map[uuid.UUID]envelope.Shortfall{}
	for _, s := range list {
		out[s.EnvelopeID] = s
	}
	return out
}

// FR-TRF-08: what each Budget lacks to cover its period limit, or the SAVINGS contribution it needs.
func TestShortfalls(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	food := w.budget(t, "Makan", "DAILY", 50_000)       // 15,000 spent today: 35,000 left to spend
	rent := w.budget(t, "Sewa", "MONTHLY", 1_000_000)   // 400,000 already in the cell: 600,000 missing
	covered := w.budget(t, "Pulsa", "MONTHLY", 100_000) // cell holds more than the limit
	over := w.budget(t, "Hobi", "WEEKLY", 20_000)       // spent above the limit
	w.budget(t, "Bebas", "NONE", 0)                     // no limit, no target
	saving := mustCreate(t, w.budgets, w.uid, envelope.CreateInput{
		Name: "Darurat", Kind: "SAVINGS", TargetMinor: ptr(int64(6_000_000)), TargetDate: ptr(at(t, "2027-06-30T00:00:00Z")),
	}).ID
	noDate := mustCreate(t, w.budgets, w.uid, envelope.CreateInput{Name: "Liburan", Kind: "SAVINGS", TargetMinor: ptr(int64(1_000_000))}).ID
	gone := w.budget(t, "Lama", "MONTHLY", 10_000)
	if err := w.budgets.Archive(ctx, w.uid, gone); err != nil {
		t.Fatal(err)
	}

	w.move(t, food, 15_000)
	w.spend(t, food, 15_000, "2026-12-16T09:00:00+08:00")
	w.move(t, rent, 400_000)
	w.move(t, covered, 250_000)
	w.move(t, over, 30_000)
	w.spend(t, over, 30_000, "2026-12-15T09:00:00+08:00")

	got := w.shortfalls(t)
	want := map[uuid.UUID]envelope.Shortfall{
		food: {EnvelopeID: food, SuggestedMinor: 35_000, Basis: "LIMIT"},
		rent: {EnvelopeID: rent, SuggestedMinor: 600_000, Basis: "LIMIT"},
	}
	required := w.get(t, saving).RequiredPerPeriodMinor
	if required == nil || *required <= 0 {
		t.Fatalf("required per period = %v", required)
	}
	want[saving] = envelope.Shortfall{EnvelopeID: saving, SuggestedMinor: *required, Basis: "TARGET"}
	if len(got) != len(want) {
		t.Errorf("shortfalls = %+v, want %+v (not covered, over, none, no date, archived)", got, want)
	}
	for id, s := range want {
		if got[id] != s {
			t.Errorf("%s = %+v, want %+v", id, got[id], s)
		}
	}
	for _, id := range []uuid.UUID{covered, over, noDate, gone} {
		if _, ok := got[id]; ok {
			t.Errorf("%s should be left out", id)
		}
	}
}

func TestShortfalls_OtherAccountsMoneyIsNotCounted(t *testing.T) {
	w := newWorld(t)
	rent := w.budget(t, "Sewa", "MONTHLY", 1_000_000)
	second := wallet(t, w.pool, w.uid, "Kedua")
	w.income(t, second, 5_000_000, "2026-12-01T09:00:00+08:00")
	w.move(t, rent, 400_000) // on w.account
	if got := w.shortfalls(t)[rent].SuggestedMinor; got != 600_000 {
		t.Errorf("first account: %d", got)
	}
	list, err := w.budgets.Shortfalls(context.Background(), w.uid, second)
	if err != nil || len(list) != 1 || list[0].SuggestedMinor != 1_000_000 {
		t.Errorf("second account: %+v %v", list, err)
	}
}

func TestShortfalls_Rejects(t *testing.T) {
	w := newWorld(t)
	other := newUser(t, w.pool, false)
	if _, err := w.budgets.Shortfalls(context.Background(), other, w.account); !errors.Is(err, account.ErrNotFound) {
		t.Errorf("foreign account: %v", err)
	}
	tracking := mustTracking(t, w)
	list, err := w.budgets.Shortfalls(context.Background(), w.uid, tracking)
	if err != nil || len(list) != 0 {
		t.Errorf("tracking account: %+v %v", list, err)
	}
}

func mustTracking(t *testing.T, w *world) uuid.UUID {
	t.Helper()
	var id uuid.UUID
	err := w.pool.QueryRow(context.Background(), `INSERT INTO accounts (user_id, name, type, institution_name, currency, is_budgeted)
		VALUES ($1, 'Bursa', 'BANK', 'Ajaib', 'IDR', false) RETURNING id`, w.uid).Scan(&id)
	if err != nil {
		t.Fatal(err)
	}
	return id
}
