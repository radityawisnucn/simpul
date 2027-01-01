package envelope_test

import (
	"context"
	"testing"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/envelope"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

// move takes money from Free Funds into a Budget, on the world's account.
func (w *world) move(t *testing.T, to uuid.UUID, amount int64) {
	t.Helper()
	_, err := w.ledger.EnvelopeTransfer(context.Background(), w.uid, idempotency.Key{}, ledger.EnvelopeTransferInput{
		AccountID: w.account, FromEnvelopeID: freeFunds(t, w.budgets, w.uid).ID, ToEnvelopeID: to,
		AmountMinor: amount, OccurredAt: w.now,
	})
	if err != nil {
		t.Fatalf("transfer: %v", err)
	}
}

func (w *world) current(t *testing.T) envelope.Current {
	t.Helper()
	c, err := w.budgets.Current(context.Background(), w.uid)
	if err != nil {
		t.Fatalf("current: %v", err)
	}
	return c
}

// FR-BUD-01, BR-26, BR-31 and BR-46.
func TestCurrent(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	food := w.budget(t, "Makan", "DAILY", 50_000)
	fun := mustCreate(t, w.budgets, w.uid, envelope.CreateInput{Name: "Hiburan", Kind: "WANTS"}).ID
	saving := mustCreate(t, w.budgets, w.uid, envelope.CreateInput{Name: "Darurat", Kind: "SAVINGS"}).ID
	gone := w.budget(t, "Lama", "NONE", 0)
	if err := w.budgets.Archive(ctx, w.uid, gone); err != nil {
		t.Fatal(err)
	}
	w.move(t, food, 1_000_000)
	w.move(t, saving, 2_000_000)
	w.spend(t, fun, 50_000, "2026-12-15T12:00:00+08:00")

	// Money on a tracking account is no part of the budget.
	tracking, err := account.NewService(w.pool).Create(ctx, w.uid, account.CreateInput{
		Name: "Bursa", Type: "BANK", InstitutionName: "Ajaib", Currency: "IDR", IsBudgeted: ptr(false),
	})
	if err != nil {
		t.Fatal(err)
	}
	w.income(t, tracking.ID, 99_000_000, "2026-12-15T12:00:00+08:00")

	c := w.current(t)
	if c.Frequency != "MONTHLY" || c.Currency != "IDR" ||
		dateOf(c.Period.Start) != "2026-11-25" || dateOf(c.Period.End) != "2026-12-24" {
		t.Errorf("period = %s %s..%s %s", c.Frequency, dateOf(c.Period.Start), dateOf(c.Period.End), c.Currency)
	}
	if c.FreeFundsTotalMinor != 7_000_000 {
		t.Errorf("free funds = %d, want 7000000", c.FreeFundsTotalMinor)
	}
	// Everything on budgeted accounts; no recurring items exist yet.
	if c.ExpectedLeftMinor != 9_950_000 {
		t.Errorf("expected left = %d, want 9950000", c.ExpectedLeftMinor)
	}
	// Free Funds 7,000,000 and Makan 1,000,000, not savings and not the overspent cell, over the 16th to the 24th.
	if c.SafeToSpendPerDayMinor != 888_888 {
		t.Errorf("safe to spend = %d, want 888888", c.SafeToSpendPerDayMinor)
	}
	if len(c.Budgets) != 3 || c.Budgets[0].ID != food || c.Budgets[1].ID != fun || c.Budgets[2].ID != saving {
		t.Fatalf("Budgets = %+v", c.Budgets)
	}
	over := c.Budgets[1]
	if over.SpentMinor != 50_000 || over.Total.AmountMinor != -50_000 {
		t.Errorf("Hiburan spent %d total %d", over.SpentMinor, over.Total.AmountMinor)
	}
	if len(over.Cells) != 1 || over.Cells[0].AccountID != w.account || over.Cells[0].Balance.AmountMinor != -50_000 {
		t.Errorf("Hiburan cells = %+v", over.Cells)
	}
}

// BR-46: the Free Funds of a Pocket that only saves are not money to spend; the total still shows them.
func TestCurrent_SavingPocketIsNotMoneyToSpend(t *testing.T) {
	w := newWorld(t) // 10,000,000 in Free Funds of a Wallet without Pockets
	ctx := context.Background()
	food := w.budget(t, "Makan", "NONE", 0)
	fun := mustCreate(t, w.budgets, w.uid, envelope.CreateInput{Name: "Hiburan", Kind: "WANTS"}).ID
	goal := mustCreate(t, w.budgets, w.uid, envelope.CreateInput{Name: "Darurat", Kind: "SAVINGS"}).ID
	bank := wallet(t, w.pool, w.uid, "Bank")
	pocket := func(name string) uuid.UUID {
		a, err := account.NewService(w.pool).Create(ctx, w.uid, account.CreateInput{Name: name, ParentID: &bank})
		if err != nil {
			t.Fatal(err)
		}
		w.income(t, a.ID, 900_000, "2026-12-02T09:00:00+08:00")
		return a.ID
	}
	fill := func(acc, to uuid.UUID, amount int64) {
		if _, err := w.ledger.AllocateJournal(ctx, w.uid, idempotency.Key{}, ledger.AllocateInput{
			AccountID: acc, OccurredAt: w.now, Lines: []ledger.AllocationLine{{EnvelopeID: to, AmountMinor: amount}}}); err != nil {
			t.Fatal(err)
		}
	}
	want := func(step string, freeFunds, pool int64) {
		t.Helper()
		c := w.current(t)
		if c.FreeFundsTotalMinor != freeFunds || c.SafeToSpendPerDayMinor != pool/9 || c.ExpectedLeftMinor != 11_800_000 {
			t.Errorf("%s: free funds %d, safe to spend %d, expected left %d; want %d, %d, 11800000",
				step, c.FreeFundsTotalMinor, c.SafeToSpendPerDayMinor, c.ExpectedLeftMinor, freeFunds, pool/9)
		}
	}
	saving, daily := pocket("Tabungan"), pocket("Harian")

	want("Pockets without a goal are kept", 11_800_000, 11_800_000)
	fill(w.account, goal, 1_000_000)
	want("a Wallet without Pockets is kept", 10_800_000, 10_800_000)
	fill(saving, goal, 450_000)
	want("a saving Pocket is left out", 10_350_000, 9_900_000)
	fill(daily, goal, 90_000)
	fill(daily, food, 90_000)
	want("a goal beside a NEEDS cell is kept", 10_170_000, 9_810_000)
	fill(saving, fun, 90_000)
	want("so is one beside a WANTS cell", 10_080_000, 10_260_000)
	w.exec(t, `UPDATE account_envelope_balances SET balance_minor = CASE WHEN envelope_id = $2 THEN 0 ELSE -100000 END
		WHERE account_id = $1 AND envelope_id <> $3`, saving, fun, goal)
	if c := w.current(t); c.SafeToSpendPerDayMinor != (9_000_000+720_000+90_000-100_000)/9 {
		t.Errorf("Free Funds below zero in a saving Pocket: safe to spend %d", c.SafeToSpendPerDayMinor)
	}
}

// Another user's money and Budgets never show.
func TestCurrent_OnlyOwnData(t *testing.T) {
	w := newWorld(t)
	food := w.budget(t, "Makan", "MONTHLY", 100_000)
	w.move(t, food, 100_000)
	w.spend(t, food, 10_000, "2026-12-15T12:00:00+08:00")

	other := newUser(t, w.pool, false)
	c, err := w.budgets.Current(context.Background(), other)
	if err != nil {
		t.Fatal(err)
	}
	if c.FreeFundsTotalMinor != 0 || c.ExpectedLeftMinor != 0 || c.SafeToSpendPerDayMinor != 0 ||
		c.Budgets == nil || len(c.Budgets) != 0 {
		t.Errorf("other user sees %+v", c)
	}
}
