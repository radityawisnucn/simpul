package envelope_test

import (
	"context"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/envelope"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

// world is one user with a funded account and a clock shared by the ledger and the envelope reads.
type world struct {
	pool    *pgxpool.Pool
	budgets *envelope.Service
	ledger  *ledger.Service
	now     time.Time
	uid     uuid.UUID
	account uuid.UUID
}

func at(t *testing.T, s string) time.Time {
	t.Helper()
	v, err := time.Parse(time.RFC3339, s)
	if err != nil {
		t.Fatal(err)
	}
	return v
}

func dateOf(t time.Time) string { return t.Format("2006-01-02") }

// newWorld is on Wednesday 2026-12-16 10:00 in Makassar (UTC+8), paid monthly on the 25th,
// with 10,000,000 in Free Funds.
func newWorld(t *testing.T) *world {
	t.Helper()
	w := &world{pool: testdb.New(t), now: at(t, "2026-12-16T10:00:00+08:00")}
	clock := func() time.Time { return w.now }
	w.budgets = envelope.NewService(w.pool, clock)
	w.ledger = ledger.NewService(w.pool, clock)
	w.uid = newUser(t, w.pool, false)
	w.exec(t, `UPDATE users SET timezone = 'Asia/Makassar', income_frequency = 'MONTHLY', income_anchor = '2026-12-25' WHERE id = $1`, w.uid)
	w.account = wallet(t, w.pool, w.uid, "Utama")
	w.income(t, w.account, 10_000_000, "2026-12-01T09:00:00+08:00")
	return w
}

func (w *world) exec(t *testing.T, sql string, args ...any) {
	t.Helper()
	if _, err := w.pool.Exec(context.Background(), sql, args...); err != nil {
		t.Fatalf("%s: %v", sql, err)
	}
}

func (w *world) income(t *testing.T, account uuid.UUID, amount int64, when string) {
	t.Helper()
	_, err := w.ledger.Income(context.Background(), w.uid, idempotency.Key{},
		ledger.EntryInput{AccountID: account, AmountMinor: amount, OccurredAt: at(t, when)})
	if err != nil {
		t.Fatalf("income: %v", err)
	}
}

// spend records an expense from envelope, or from Free Funds when it is uuid.Nil.
func (w *world) spend(t *testing.T, envelopeID uuid.UUID, amount int64, when string) uuid.UUID {
	t.Helper()
	in := ledger.EntryInput{AccountID: w.account, AmountMinor: amount, OccurredAt: at(t, when)}
	if envelopeID != uuid.Nil {
		in.EnvelopeID = &envelopeID
	}
	res, err := w.ledger.Expense(context.Background(), w.uid, idempotency.Key{}, in)
	if err != nil {
		t.Fatalf("expense: %v", err)
	}
	return res.Journal.ID
}

func (w *world) budget(t *testing.T, name, period string, limit int64) uuid.UUID {
	t.Helper()
	in := envelope.CreateInput{Name: name, Kind: "NEEDS", Period: period}
	if period != "NONE" {
		in.LimitMinor = &limit
	}
	return mustCreate(t, w.budgets, w.uid, in).ID
}

func (w *world) get(t *testing.T, id uuid.UUID) envelope.Envelope {
	t.Helper()
	e, err := w.budgets.Get(context.Background(), w.uid, id)
	if err != nil {
		t.Fatalf("get: %v", err)
	}
	return e
}

func wantFigures(t *testing.T, e envelope.Envelope, start, end string, spent, remaining int64) {
	t.Helper()
	if dateOf(e.Window.Start) != start || dateOf(e.Window.End) != end || e.SpentMinor != spent {
		t.Errorf("%s: window %s..%s spent %d, want %s..%s spent %d",
			e.Name, dateOf(e.Window.Start), dateOf(e.Window.End), e.SpentMinor, start, end, spent)
	}
	if e.RemainingMinor == nil || *e.RemainingMinor != remaining {
		t.Errorf("%s: remaining %v, want %d", e.Name, e.RemainingMinor, remaining)
	}
}

// TC-API-028, US-25: a daily limit resets at the user's midnight, not at UTC midnight.
func TestFigures_DailyLimitResetsAtLocalMidnight(t *testing.T) {
	w := newWorld(t)
	food := w.budget(t, "Makan", "DAILY", 50_000)

	w.now = at(t, "2026-12-16T23:45:00+08:00")
	w.spend(t, food, 45_000, "2026-12-16T23:30:00+08:00")
	wantFigures(t, w.get(t, food), "2026-12-16", "2026-12-16", 45_000, 5_000)

	w.now = at(t, "2026-12-17T00:15:00+08:00") // still 2026-12-16 in UTC
	w.spend(t, food, 20_000, "2026-12-17T00:10:00+08:00")
	wantFigures(t, w.get(t, food), "2026-12-17", "2026-12-17", 20_000, 30_000)

	// Yesterday keeps its own figure.
	w.now = at(t, "2026-12-16T12:00:00+08:00")
	wantFigures(t, w.get(t, food), "2026-12-16", "2026-12-16", 45_000, 5_000)
}

// TC-API-029, BR-24: a voided expense leaves its period, an amended one counts once, and moving
// money between Budgets is not spending.
func TestFigures_SpentIsExpensesNetOfCorrections(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	food := w.budget(t, "Makan", "MONTHLY", 100_000)
	fun := w.budget(t, "Hiburan", "MONTHLY", 100_000)

	voided := w.spend(t, food, 30_000, "2026-12-10T12:00:00+08:00")
	wrong := w.spend(t, food, 40_000, "2026-12-11T12:00:00+08:00")
	w.spend(t, fun, 150_000, "2026-12-12T12:00:00+08:00")
	if _, err := w.ledger.Reverse(ctx, w.uid, idempotency.Key{}, voided); err != nil {
		t.Fatalf("void: %v", err)
	}
	if _, err := w.ledger.Amend(ctx, w.uid, idempotency.Key{}, wrong, ledger.AmendInput{
		AccountID: &w.account, EnvelopeID: &food, AmountMinor: 25_000, OccurredAt: at(t, "2026-12-11T12:00:00+08:00"),
	}); err != nil {
		t.Fatalf("amend: %v", err)
	}
	_, err := w.ledger.EnvelopeTransfer(ctx, w.uid, idempotency.Key{}, ledger.EnvelopeTransferInput{
		AccountID: w.account, FromEnvelopeID: freeFunds(t, w.budgets, w.uid).ID, ToEnvelopeID: food,
		AmountMinor: 500_000, OccurredAt: w.now,
	})
	if err != nil {
		t.Fatalf("transfer: %v", err)
	}

	wantFigures(t, w.get(t, food), "2026-11-25", "2026-12-24", 25_000, 75_000)
	// BR-25: over the limit.
	wantFigures(t, w.get(t, fun), "2026-11-25", "2026-12-24", 150_000, -50_000)
}

// BR-23: each Budget sums over its own window, both ends included.
func TestFigures_Windows(t *testing.T) {
	w := newWorld(t)
	daily := w.budget(t, "Harian", "DAILY", 1_000)
	weekly := w.budget(t, "Mingguan", "WEEKLY", 1_000)
	monthly := w.budget(t, "Bulanan", "MONTHLY", 1_000)
	none := w.budget(t, "Tagihan", "NONE", 0)
	for _, id := range []uuid.UUID{daily, weekly, monthly, none, uuid.Nil} {
		w.spend(t, id, 1, "2026-11-24T23:59:59+08:00") // before the pay cycle
		w.spend(t, id, 2, "2026-11-25T00:00:00+08:00") // its first instant
		w.spend(t, id, 4, "2026-12-13T23:59:59+08:00") // Sunday of last week
		w.spend(t, id, 8, "2026-12-14T00:00:00+08:00") // Monday of this week
		w.spend(t, id, 16, "2026-12-16T09:00:00+08:00")
	}

	wantFigures(t, w.get(t, daily), "2026-12-16", "2026-12-16", 16, 984)
	wantFigures(t, w.get(t, weekly), "2026-12-14", "2026-12-20", 24, 976)
	wantFigures(t, w.get(t, monthly), "2026-11-25", "2026-12-24", 30, 970)

	// A list reads all windows in one query, so each must still keep only its own days.
	// Without a limit the income period counts and nothing remains to show.
	l, err := w.budgets.List(context.Background(), w.uid, false)
	if err != nil {
		t.Fatal(err)
	}
	want := map[uuid.UUID]int64{daily: 16, weekly: 24, monthly: 30, none: 30, freeFunds(t, w.budgets, w.uid).ID: 30}
	if len(l.Items) != len(want) {
		t.Fatalf("listed %d Budgets, want %d", len(l.Items), len(want))
	}
	for _, e := range l.Items {
		if e.SpentMinor != want[e.ID] {
			t.Errorf("%s: listed spent %d, want %d", e.Name, e.SpentMinor, want[e.ID])
		}
		if limited := e.ID != none && !e.IsSystem; limited != (e.RemainingMinor != nil) {
			t.Errorf("%s: remaining %v", e.Name, e.RemainingMinor)
		}
	}
}

// BR-29 through the service: the total is what the cells hold.
func TestFigures_RequiredPerPeriod(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	target, date := int64(1_000_000), at(t, "2027-02-01T00:00:00Z")
	saving := mustCreate(t, w.budgets, w.uid, envelope.CreateInput{Name: "Pajak", Kind: "SAVINGS", TargetMinor: &target, TargetDate: &date})
	if saving.RequiredPerPeriodMinor == nil || *saving.RequiredPerPeriodMinor != 333_334 {
		t.Fatalf("on create: %v, want 333334", saving.RequiredPerPeriodMinor)
	}
	_, err := w.ledger.EnvelopeTransfer(ctx, w.uid, idempotency.Key{}, ledger.EnvelopeTransferInput{
		AccountID: w.account, FromEnvelopeID: freeFunds(t, w.budgets, w.uid).ID, ToEnvelopeID: saving.ID,
		AmountMinor: 400_000, OccurredAt: w.now,
	})
	if err != nil {
		t.Fatalf("transfer: %v", err)
	}
	if got := w.get(t, saving.ID).RequiredPerPeriodMinor; got == nil || *got != 333_334 {
		t.Errorf("after saving 400,000 this period: %v, want 333334", got)
	}

	open := mustCreate(t, w.budgets, w.uid, envelope.CreateInput{Name: "Liburan", Kind: "SAVINGS", TargetMinor: &target})
	if open.RequiredPerPeriodMinor != nil {
		t.Errorf("no target date: %v", open.RequiredPerPeriodMinor)
	}
	empty := mustCreate(t, w.budgets, w.uid, envelope.CreateInput{Name: "Lama", Kind: "SAVINGS", TargetMinor: &target, TargetDate: &date})
	if err := w.budgets.Archive(ctx, w.uid, empty.ID); err != nil {
		t.Fatal(err)
	}
	if got := w.get(t, empty.ID).RequiredPerPeriodMinor; got != nil {
		t.Errorf("archived: %v", got)
	}
}

// BR-29 counts from the total at the start of the income period, by the user's local day, so saving or
// spending during the period does not move the figure.
func TestFigures_RequiredCountsFromThePeriodStart(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	target, date := int64(1_000_000), at(t, "2027-02-01T00:00:00Z")
	saving := mustCreate(t, w.budgets, w.uid, envelope.CreateInput{Name: "Pajak", Kind: "SAVINGS", TargetMinor: &target, TargetDate: &date})
	ff := freeFunds(t, w.budgets, w.uid).ID
	save := func(amount int64, when string) {
		t.Helper()
		_, err := w.ledger.EnvelopeTransfer(ctx, w.uid, idempotency.Key{}, ledger.EnvelopeTransferInput{
			AccountID: w.account, FromEnvelopeID: ff, ToEnvelopeID: saving.ID, AmountMinor: amount, OccurredAt: at(t, when),
		})
		if err != nil {
			t.Fatalf("transfer: %v", err)
		}
	}
	want := func(when string, v int64) {
		t.Helper()
		if got := w.get(t, saving.ID).RequiredPerPeriodMinor; got == nil || *got != v {
			t.Errorf("%s: required %v, want %d", when, got, v)
		}
	}

	save(100_000, "2026-11-24T23:59:59+08:00") // last instant of the previous period
	save(200_000, "2026-11-25T00:00:00+08:00") // still 2026-11-24 in UTC
	want("900,000 left over 3 periods", 300_000)
	save(400_000, "2026-12-16T09:00:00+08:00")
	w.spend(t, saving.ID, 50_000, "2026-12-16T09:30:00+08:00")
	want("after saving and spending", 300_000)

	l, err := w.budgets.Current(ctx, w.uid)
	if err != nil {
		t.Fatal(err)
	}
	if got := l.Budgets[0].RequiredPerPeriodMinor; got == nil || *got != 300_000 {
		t.Errorf("current budget: required %v, want 300000", got)
	}

	w.now = at(t, "2026-12-25T08:00:00+08:00") // the next period starts with 650,000 saved
	want("350,000 left over 2 periods", 175_000)
}

// BR-29 with BR-53: a paid part is reached, and the money that paid for it is not saved as well.
func TestFigures_RequiredWithPaidParts(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	target, date := int64(1_000_000), at(t, "2027-02-01T00:00:00Z")
	trip := mustCreate(t, w.budgets, w.uid, envelope.CreateInput{
		Name: "Bali", Kind: "SAVINGS", TargetMinor: &target, TargetDate: &date,
		TargetParts: []envelope.GoalPart{{Name: "Tiket", AmountMinor: 400_000}, {Name: "Hotel", AmountMinor: 600_000}},
	})
	_, err := w.ledger.EnvelopeTransfer(ctx, w.uid, idempotency.Key{}, ledger.EnvelopeTransferInput{
		AccountID: w.account, FromEnvelopeID: freeFunds(t, w.budgets, w.uid).ID, ToEnvelopeID: trip.ID,
		AmountMinor: 500_000, OccurredAt: at(t, "2026-11-20T09:00:00+08:00"),
	})
	if err != nil {
		t.Fatal(err)
	}
	want := func(label string, v int64) {
		t.Helper()
		if got := w.get(t, trip.ID).RequiredPerPeriodMinor; got == nil || *got != v {
			t.Errorf("%s: required %v, want %d", label, got, v)
		}
	}
	want("500,000 left over 3 periods", 166_667)

	paid := []envelope.GoalPart{{Name: "Tiket", AmountMinor: 400_000, Paid: true}, {Name: "Hotel", AmountMinor: 600_000}}
	updated, err := w.budgets.Update(ctx, w.uid, trip.ID, envelope.UpdateInput{Version: trip.Version, TargetParts: &paid})
	if err != nil || !updated.TargetParts[0].Paid || updated.TargetParts[1].Paid {
		t.Fatalf("mark paid: %+v, %v", updated.TargetParts, err)
	}
	want("paid from elsewhere: 100,000 left", 33_334)

	w.spend(t, trip.ID, 400_000, "2026-12-16T09:30:00+08:00")
	want("paid from the goal: as before it was paid", 166_667)

	w.now = at(t, "2026-12-25T08:00:00+08:00")
	want("next period, 100,000 saved and 400,000 paid", 250_000)
}

// PATCH answers with figures too.
func TestFigures_OnUpdate(t *testing.T) {
	w := newWorld(t)
	food := w.budget(t, "Makan", "MONTHLY", 100_000)
	w.spend(t, food, 10_000, "2026-12-15T12:00:00+08:00")
	e, err := w.budgets.Update(context.Background(), w.uid, food, envelope.UpdateInput{Version: 0, Period: ptr("WEEKLY")})
	if err != nil {
		t.Fatal(err)
	}
	wantFigures(t, e, "2026-12-14", "2026-12-20", 10_000, 90_000)
}

// BR-29: an archived account is still part of the start-of-period total. Its saving leaves in this
// period, so the total is the 1,000,000 saved last period and 200,000 is left over three periods.
func TestFigures_RequiredKeepsMovedSavingFromArchivedAccount(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	a := wallet(t, w.pool, w.uid, "A")
	b := wallet(t, w.pool, w.uid, "B")
	target, date := int64(1_200_000), at(t, "2027-02-01T00:00:00Z")
	saving := mustCreate(t, w.budgets, w.uid, envelope.CreateInput{Name: "Pajak", Kind: "SAVINGS", TargetMinor: &target, TargetDate: &date})
	w.income(t, a, 1_000_000, "2026-11-20T09:00:00+08:00")
	if _, err := w.ledger.EnvelopeTransfer(ctx, w.uid, idempotency.Key{}, ledger.EnvelopeTransferInput{
		AccountID: a, FromEnvelopeID: freeFunds(t, w.budgets, w.uid).ID, ToEnvelopeID: saving.ID,
		AmountMinor: 1_000_000, OccurredAt: at(t, "2026-11-24T12:00:00+08:00"),
	}); err != nil {
		t.Fatalf("save last period: %v", err)
	}

	if _, err := w.ledger.AccountTransfer(ctx, w.uid, idempotency.Key{}, ledger.AccountTransferInput{
		FromAccountID: a, FromEnvelopeID: &saving.ID, ToAccountID: b, ToEnvelopeID: &saving.ID,
		AmountMinor: 1_000_000, OccurredAt: w.now,
	}); err != nil {
		t.Fatalf("move saving to B: %v", err)
	}
	if err := account.NewService(w.pool).Archive(ctx, w.uid, a); err != nil {
		t.Fatalf("archive A: %v", err)
	}

	if got := w.get(t, saving.ID).RequiredPerPeriodMinor; got == nil || *got != 66_667 {
		t.Errorf("required %v, want 66667", got)
	}
}

// BR-29, issue #22: an account that stops being budgeted keeps its past postings in the start-of-period
// total, so the figure matches the one before the toggle. The saving moves to B and leaves A empty.
func TestFigures_RequiredKeepsMovedSavingFromToggledAccount(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	a := wallet(t, w.pool, w.uid, "A")
	b := wallet(t, w.pool, w.uid, "B")
	target, date := int64(1_200_000), at(t, "2027-02-01T00:00:00Z")
	saving := mustCreate(t, w.budgets, w.uid, envelope.CreateInput{Name: "Pajak", Kind: "SAVINGS", TargetMinor: &target, TargetDate: &date})
	w.income(t, a, 1_000_000, "2026-11-20T09:00:00+08:00")
	if _, err := w.ledger.EnvelopeTransfer(ctx, w.uid, idempotency.Key{}, ledger.EnvelopeTransferInput{
		AccountID: a, FromEnvelopeID: freeFunds(t, w.budgets, w.uid).ID, ToEnvelopeID: saving.ID,
		AmountMinor: 1_000_000, OccurredAt: at(t, "2026-11-24T12:00:00+08:00"),
	}); err != nil {
		t.Fatalf("save last period: %v", err)
	}
	if _, err := w.ledger.AccountTransfer(ctx, w.uid, idempotency.Key{}, ledger.AccountTransferInput{
		FromAccountID: a, FromEnvelopeID: &saving.ID, ToAccountID: b, ToEnvelopeID: &saving.ID,
		AmountMinor: 1_000_000, OccurredAt: w.now,
	}); err != nil {
		t.Fatalf("move saving to B: %v", err)
	}
	if _, err := account.NewService(w.pool).Update(ctx, w.uid, a, account.UpdateInput{Version: 0, IsBudgeted: ptr(false)}); err != nil {
		t.Fatalf("toggle A to tracking: %v", err)
	}

	if got := w.get(t, saving.ID).RequiredPerPeriodMinor; got == nil || *got != 66_667 {
		t.Errorf("required %v, want 66667", got)
	}
}

// BR-29, issue #22: money saved this period and spent from the Budget, then the account toggled to
// tracking, leaves the figure where it was: the new saving counts from the next period (D-76 item 3).
func TestFigures_RequiredIgnoresSavingSpentBeforeToggle(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	a := wallet(t, w.pool, w.uid, "A")
	target, date := int64(900_000), at(t, "2027-02-01T00:00:00Z")
	saving := mustCreate(t, w.budgets, w.uid, envelope.CreateInput{Name: "Pajak", Kind: "SAVINGS", TargetMinor: &target, TargetDate: &date})
	w.income(t, a, 500_000, "2026-12-10T09:00:00+08:00")
	if _, err := w.ledger.EnvelopeTransfer(ctx, w.uid, idempotency.Key{}, ledger.EnvelopeTransferInput{
		AccountID: a, FromEnvelopeID: freeFunds(t, w.budgets, w.uid).ID, ToEnvelopeID: saving.ID,
		AmountMinor: 500_000, OccurredAt: w.now,
	}); err != nil {
		t.Fatalf("save: %v", err)
	}
	if _, err := w.ledger.Expense(ctx, w.uid, idempotency.Key{}, ledger.EntryInput{
		AccountID: a, EnvelopeID: &saving.ID, AmountMinor: 500_000, OccurredAt: w.now,
	}); err != nil {
		t.Fatalf("spend: %v", err)
	}
	if _, err := account.NewService(w.pool).Update(ctx, w.uid, a, account.UpdateInput{Version: 0, IsBudgeted: ptr(false)}); err != nil {
		t.Fatalf("toggle A to tracking: %v", err)
	}

	if got := w.get(t, saving.ID).RequiredPerPeriodMinor; got == nil || *got != 300_000 {
		t.Errorf("required %v, want 300000", got)
	}
}

// BR-29: a void keeps the original's occurred_at, so a void in this period leaves the figure and a void
// of an earlier period's saving raises it.
func TestFigures_RequiredAfterVoidingASaving(t *testing.T) {
	w := newWorld(t)
	ctx := context.Background()
	target, date := int64(900_000), at(t, "2027-02-01T00:00:00Z")
	saving := mustCreate(t, w.budgets, w.uid, envelope.CreateInput{Name: "Pajak", Kind: "SAVINGS", TargetMinor: &target, TargetDate: &date})
	ff := freeFunds(t, w.budgets, w.uid).ID
	save := func(amount int64, when string) uuid.UUID {
		t.Helper()
		res, err := w.ledger.EnvelopeTransfer(ctx, w.uid, idempotency.Key{}, ledger.EnvelopeTransferInput{
			AccountID: w.account, FromEnvelopeID: ff, ToEnvelopeID: saving.ID, AmountMinor: amount, OccurredAt: at(t, when),
		})
		if err != nil {
			t.Fatalf("transfer: %v", err)
		}
		return res.Journal.ID
	}
	want := func(label string, v int64) {
		t.Helper()
		if got := w.get(t, saving.ID).RequiredPerPeriodMinor; got == nil || *got != v {
			t.Errorf("%s: required %v, want %d", label, got, v)
		}
	}

	last := save(300_000, "2026-11-20T09:00:00+08:00")
	thisPeriod := save(150_000, "2026-12-16T09:00:00+08:00")
	want("600,000 left over 3 periods", 200_000)

	if _, err := w.ledger.Reverse(ctx, w.uid, idempotency.Key{}, thisPeriod); err != nil {
		t.Fatalf("void this period's saving: %v", err)
	}
	want("void inside the period", 200_000)
	if _, err := w.ledger.Reverse(ctx, w.uid, idempotency.Key{}, last); err != nil {
		t.Fatalf("void last period's saving: %v", err)
	}
	want("void from an earlier period moves the start total", 300_000)
}
