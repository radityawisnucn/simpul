package envelope_test

import (
	"testing"

	"github.com/google/uuid"
)

// item inserts an active recurring item directly; next is its stored next due date.
func (w *world) item(t *testing.T, kind string, amount int64, cycle, anchor, next string, account uuid.UUID) uuid.UUID {
	t.Helper()
	var id uuid.UUID
	err := w.pool.QueryRow(t.Context(), `INSERT INTO recurring_items (user_id, kind, name, amount_minor, currency, account_id, cycle, anchor_date, next_due_date)
		VALUES ($1, $2, 'x', $3, 'IDR', $4, $5, $6, $7) RETURNING id`, w.uid, kind, amount, account, cycle, anchor, next).Scan(&id)
	if err != nil {
		t.Fatalf("insert item: %v", err)
	}
	return id
}

// BR-31 and BR-46 on the world of TestCurrent: today is 16 Dec, the period ends 24 Dec, 10,000,000 in Free Funds.
func TestCurrent_CountsRecurringItems(t *testing.T) {
	w := newWorld(t)
	// Weekly: 17 and 24 Dec both fall in the period, 31 Dec does not.
	w.item(t, "EXPENSE", 100_000, "WEEKLY", "2026-12-17", "2026-12-17", w.account)
	// Overdue weekly: 8, 15 and 22 Dec count, the one due 29 Dec does not.
	w.item(t, "EXPENSE", 10_000, "WEEKLY", "2026-12-08", "2026-12-08", w.account)
	w.item(t, "INCOME", 5_000_000, "MONTHLY", "2026-12-24", "2026-12-24", w.account)
	w.item(t, "INCOME", 7_000_000, "MONTHLY", "2026-12-25", "2026-12-25", w.account) // the day after the period
	w.item(t, "EXPENSE", 300_000, "MONTHLY", "2026-12-20", "2026-12-20", w.account)

	c := w.current(t)
	if want := int64(5_000_000); c.IncomeDueMinor != want {
		t.Errorf("income due = %d, want %d", c.IncomeDueMinor, want)
	}
	if want := int64(2*100_000 + 3*10_000 + 300_000); c.BillsDueMinor != want {
		t.Errorf("bills due = %d, want %d", c.BillsDueMinor, want)
	}
	if want := int64(10_000_000 + 5_000_000 - 530_000); c.ExpectedLeftMinor != want {
		t.Errorf("expected left = %d, want %d", c.ExpectedLeftMinor, want)
	}
	// Free Funds 10,000,000 less the bills, over 16 to 24 Dec (9 days); income is not spendable until it lands.
	if want := int64((10_000_000 - 530_000) / 9); c.SafeToSpendPerDayMinor != want {
		t.Errorf("safe to spend = %d, want %d", c.SafeToSpendPerDayMinor, want)
	}
}

func TestCurrent_RecurringExclusions(t *testing.T) {
	w := newWorld(t)
	tracking := wallet(t, w.pool, w.uid, "Bursa")
	w.exec(t, `UPDATE accounts SET is_budgeted = false WHERE id = $1`, tracking)
	archived := wallet(t, w.pool, w.uid, "Lama")
	w.exec(t, `UPDATE accounts SET is_archived = true WHERE id = $1`, archived)

	paused := w.item(t, "EXPENSE", 1_000_000, "MONTHLY", "2026-12-20", "2026-12-20", w.account)
	w.exec(t, `UPDATE recurring_items SET is_active = false WHERE id = $1`, paused)
	w.item(t, "EXPENSE", 1_000_000, "MONTHLY", "2026-12-20", "2026-12-20", tracking)
	w.item(t, "INCOME", 1_000_000, "MONTHLY", "2026-12-20", "2026-12-20", archived)
	w.item(t, "EXPENSE", 2_000_000, "MONTHLY", "2027-01-10", "2027-01-10", w.account) // after the period

	other := newUser(t, w.pool, false)
	otherAcc := wallet(t, w.pool, other, "Orang")
	if _, err := w.pool.Exec(t.Context(), `INSERT INTO recurring_items (user_id, kind, name, amount_minor, currency, account_id, cycle, anchor_date, next_due_date)
		VALUES ($1, 'EXPENSE', 'x', 9000000, 'IDR', $2, 'MONTHLY', '2026-12-20', '2026-12-20')`, other, otherAcc); err != nil {
		t.Fatal(err)
	}

	c := w.current(t)
	if c.IncomeDueMinor != 0 || c.BillsDueMinor != 0 || c.ExpectedLeftMinor != 10_000_000 || c.SafeToSpendPerDayMinor != 10_000_000/9 {
		t.Errorf("paused, tracking, archived, later and foreign items counted: income %d bills %d left %d safe %d",
			c.IncomeDueMinor, c.BillsDueMinor, c.ExpectedLeftMinor, c.SafeToSpendPerDayMinor)
	}
}

// BR-46: bills larger than the pool leave nothing to spend, never a negative figure.
func TestCurrent_SafeToSpendFloorsAtZero(t *testing.T) {
	w := newWorld(t)
	w.item(t, "EXPENSE", 12_000_000, "MONTHLY", "2026-12-20", "2026-12-20", w.account)
	c := w.current(t)
	if c.SafeToSpendPerDayMinor != 0 || c.BillsDueMinor != 12_000_000 || c.ExpectedLeftMinor != -2_000_000 {
		t.Errorf("safe %d bills %d left %d, want 0, 12000000, -2000000", c.SafeToSpendPerDayMinor, c.BillsDueMinor, c.ExpectedLeftMinor)
	}
}

// BR-31: only overdue bills count; income that was due and never received is not money yet.
func TestCurrent_OverdueIncomeIsNotCounted(t *testing.T) {
	w := newWorld(t)
	w.item(t, "INCOME", 5_000_000, "WEEKLY", "2026-12-08", "2026-12-08", w.account)  // 8, 15 overdue; 22 counts
	w.item(t, "INCOME", 1_000_000, "MONTHLY", "2026-12-16", "2026-12-16", w.account) // due today counts
	c := w.current(t)
	if want := int64(5_000_000 + 1_000_000); c.IncomeDueMinor != want {
		t.Errorf("income due = %d, want %d", c.IncomeDueMinor, want)
	}
}
