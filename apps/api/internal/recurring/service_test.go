package recurring_test

import (
	"context"
	"errors"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/recurring"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

var now = time.Date(2026, 12, 18, 10, 0, 0, 0, time.UTC)

type env struct {
	svc    *recurring.Service
	ledger *ledger.Service
	pool   *pgxpool.Pool
	user   uuid.UUID
}

func setup(t *testing.T) env {
	t.Helper()
	pool := testdb.New(t)
	clock := func() time.Time { return now }
	l := ledger.NewService(pool, clock)
	e := env{svc: recurring.NewService(pool, l, clock), ledger: l, pool: pool}
	e.user = e.newUser(t, false)
	return e
}

func (e env) exec(t *testing.T, sql string, args ...any) {
	t.Helper()
	if _, err := e.pool.Exec(context.Background(), sql, args...); err != nil {
		t.Fatalf("%s: %v", sql, err)
	}
}

func scan[T any](t *testing.T, pool *pgxpool.Pool, sql string, args ...any) T {
	t.Helper()
	var v T
	if err := pool.QueryRow(context.Background(), sql, args...).Scan(&v); err != nil {
		t.Fatalf("%s: %v", sql, err)
	}
	return v
}

func (e env) newUser(t *testing.T, demo bool) uuid.UUID {
	t.Helper()
	if demo {
		return scan[uuid.UUID](t, e.pool, `INSERT INTO users (display_name, role, is_demo, demo_expires_at, is_onboarded, income_frequency)
			VALUES ('Demo', 'DEMO', true, now() + interval '1 hour', true, 'DAILY') RETURNING id`)
	}
	return scan[uuid.UUID](t, e.pool, `INSERT INTO users (email, password_hash, display_name, is_onboarded, income_frequency, income_anchor)
		VALUES ($1, 'x', 'User', true, 'MONTHLY', '2026-12-25') RETURNING id`, uuid.NewString()+"@example.com")
}

func (e env) account(t *testing.T, user uuid.UUID, budgeted bool, currency string) uuid.UUID {
	t.Helper()
	return scan[uuid.UUID](t, e.pool, `INSERT INTO accounts (user_id, name, type, institution_name, currency, is_budgeted)
		VALUES ($1, $2, 'BANK', 'BCA', $3, $4) RETURNING id`, user, uuid.NewString(), currency, budgeted)
}

func (e env) envelope(t *testing.T, user uuid.UUID) uuid.UUID {
	t.Helper()
	return scan[uuid.UUID](t, e.pool, `INSERT INTO envelopes (user_id, name, kind) VALUES ($1, $2, 'NEEDS') RETURNING id`, user, uuid.NewString())
}

func (e env) fund(t *testing.T, user, account uuid.UUID, amount int64) {
	t.Helper()
	if _, err := e.ledger.Income(context.Background(), user, idempotency.Key{}, ledger.EntryInput{AccountID: account, AmountMinor: amount, OccurredAt: now}); err != nil {
		t.Fatal(err)
	}
}

func (e env) category(t *testing.T, code string) *uuid.UUID {
	t.Helper()
	id := scan[uuid.UUID](t, e.pool, `SELECT id FROM categories WHERE code = $1`, code)
	return &id
}

func ptr[T any](v T) *T { return &v }

func bill(account uuid.UUID) recurring.CreateInput {
	return recurring.CreateInput{Kind: "EXPENSE", Name: "Netflix", AmountMinor: 54_000, AccountID: account, Cycle: recurring.Monthly, AnchorDate: d("2026-12-31")}
}

func key() idempotency.Key {
	id := uuid.New()
	h, err := idempotency.Hash("POST", "/recurring-items/settle", id)
	if err != nil {
		panic(err)
	}
	return idempotency.Key{ID: id, Hash: h}
}

func wantField(t *testing.T, err error, field, code string) {
	t.Helper()
	var ve *auth.ValidationError
	if !errors.As(err, &ve) {
		t.Fatalf("err = %v, want a validation error on %s", err, field)
	}
	for _, f := range ve.Fields {
		if f.Field == field && f.Code == code {
			return
		}
	}
	t.Fatalf("fields = %+v, want %s %s", ve.Fields, field, code)
}

func TestCreate_StoresTheItemAndTheCurrencyFollowsTheAccount(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	usd := e.account(t, e.user, false, "USD")
	in := bill(usd)
	in.Name = "  Spotify "
	in.Note = ptr(" family plan ")
	got, err := e.svc.Create(ctx, e.user, in)
	if err != nil {
		t.Fatal(err)
	}
	if got.Name != "Spotify" || got.Currency != "USD" || got.Note == nil || *got.Note != "family plan" || !got.IsActive {
		t.Errorf("item = %+v", got)
	}
	if !got.NextDueDate.Equal(d("2026-12-31")) || got.DaysUntilDue == nil || *got.DaysUntilDue != 13 {
		t.Errorf("next due = %s in %v days, want 31 Dec in 13", got.NextDueDate.Format(time.DateOnly), got.DaysUntilDue)
	}
	if got.MonthlyEquivalentMinor != nil {
		t.Errorf("a USD item has no base-currency equivalent, got %d", *got.MonthlyEquivalentMinor)
	}
}

func TestCreate_PastAnchorIsOverdue(t *testing.T) {
	e := setup(t)
	in := bill(e.account(t, e.user, true, "IDR"))
	in.AnchorDate = d("2026-12-10")
	got, err := e.svc.Create(context.Background(), e.user, in)
	if err != nil {
		t.Fatal(err)
	}
	if !got.NextDueDate.Equal(d("2026-12-10")) || *got.DaysUntilDue != -8 {
		t.Errorf("next due %s in %d days, want 10 Dec, -8", got.NextDueDate.Format(time.DateOnly), *got.DaysUntilDue)
	}
}

func TestCreate_Validation(t *testing.T) {
	e := setup(t)
	acc := e.account(t, e.user, true, "IDR")
	cases := []struct {
		name        string
		mut         func(*recurring.CreateInput)
		field, code string
	}{
		{"empty name", func(in *recurring.CreateInput) { in.Name = "  " }, "name", "REQUIRED"},
		{"long name", func(in *recurring.CreateInput) { in.Name = strings.Repeat("a", 61) }, "name", "TOO_LONG"},
		{"zero amount", func(in *recurring.CreateInput) { in.AmountMinor = 0 }, "amountMinor", "INVALID"},
		{"huge amount", func(in *recurring.CreateInput) { in.AmountMinor = 1_000_000_000_000 }, "amountMinor", "INVALID"},
		{"bad kind", func(in *recurring.CreateInput) { in.Kind = "SAVING" }, "kind", "INVALID"},
		{"bad cycle", func(in *recurring.CreateInput) { in.Cycle = "DAILY" }, "cycle", "INVALID"},
		{"no anchor", func(in *recurring.CreateInput) { in.AnchorDate = time.Time{} }, "anchorDate", "REQUIRED"},
		{"anchor over a year back", func(in *recurring.CreateInput) { in.AnchorDate = d("2025-12-01") }, "anchorDate", "INVALID"},
		{"long note", func(in *recurring.CreateInput) { in.Note = ptr(strings.Repeat("a", 141)) }, "note", "TOO_LONG"},
		{"income with a budget", func(in *recurring.CreateInput) { in.Kind, in.EnvelopeID = "INCOME", ptr(e.envelope(t, e.user)) }, "envelopeId", "NOT_ALLOWED"},
		{"income category on a bill", func(in *recurring.CreateInput) { in.CategoryID = e.category(t, "salary") }, "categoryId", "WRONG_TYPE"},
		{"unknown category", func(in *recurring.CreateInput) { in.CategoryID = ptr(uuid.New()) }, "categoryId", "UNKNOWN"},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			in := bill(acc)
			c.mut(&in)
			_, err := e.svc.Create(context.Background(), e.user, in)
			wantField(t, err, c.field, c.code)
		})
	}
}

func TestCreate_AccountAndBudgetMustFit(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	other := e.newUser(t, false)
	tracking := e.account(t, e.user, false, "IDR")
	budgeted := e.account(t, e.user, true, "IDR")

	in := bill(tracking)
	in.EnvelopeID = ptr(e.envelope(t, e.user))
	if _, err := e.svc.Create(ctx, e.user, in); !errors.Is(err, ledger.ErrEnvelopeNotAllowed) {
		t.Errorf("tracking account with a Budget: %v, want ErrEnvelopeNotAllowed", err)
	}
	in = bill(e.account(t, other, true, "IDR"))
	if _, err := e.svc.Create(ctx, e.user, in); !errors.Is(err, ledger.ErrNotFound) {
		t.Errorf("foreign account: %v, want ErrNotFound", err)
	}
	in = bill(budgeted)
	in.EnvelopeID = ptr(e.envelope(t, other))
	if _, err := e.svc.Create(ctx, e.user, in); !errors.Is(err, ledger.ErrNotFound) {
		t.Errorf("foreign Budget: %v, want ErrNotFound", err)
	}
	e.exec(t, `UPDATE accounts SET is_archived = true WHERE id = $1`, tracking)
	if _, err := e.svc.Create(ctx, e.user, bill(tracking)); !errors.Is(err, ledger.ErrArchived) {
		t.Errorf("archived account: %v, want ErrArchived", err)
	}
	in = bill(budgeted)
	in.EnvelopeID = ptr(e.envelope(t, e.user))
	if _, err := e.svc.Create(ctx, e.user, in); err != nil {
		t.Errorf("expense on a budgeted account with its Budget: %v", err)
	}
}

// BR-41: 50 items, a demo user 25.
func TestCreate_Limits(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	for user, limit := range map[uuid.UUID]int{e.user: recurring.LimitUser, e.newUser(t, true): recurring.LimitDemo} {
		acc := e.account(t, user, true, "IDR")
		for i := 0; i < limit; i++ {
			if _, err := e.svc.Create(ctx, user, bill(acc)); err != nil {
				t.Fatalf("item %d of %d: %v", i+1, limit, err)
			}
		}
		if _, err := e.svc.Create(ctx, user, bill(acc)); !errors.Is(err, recurring.ErrLimitReached) {
			t.Errorf("item %d: %v, want ErrLimitReached", limit+1, err)
		}
	}
	if recurring.LimitUser != 50 || recurring.LimitDemo != 25 {
		t.Errorf("limits = %d, %d, want 50, 25", recurring.LimitUser, recurring.LimitDemo)
	}
}

func TestCreate_ConcurrentCreatesRespectTheLimit(t *testing.T) {
	e := setup(t)
	demo := e.newUser(t, true)
	acc := e.account(t, demo, true, "IDR")
	var wg sync.WaitGroup
	var mu sync.Mutex
	ok := 0
	for i := 0; i < recurring.LimitDemo+10; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			if _, err := e.svc.Create(context.Background(), demo, bill(acc)); err == nil {
				mu.Lock()
				ok++
				mu.Unlock()
			}
		}()
	}
	wg.Wait()
	if ok != recurring.LimitDemo {
		t.Errorf("created %d items, want exactly %d", ok, recurring.LimitDemo)
	}
}

func TestList_TotalsOrderAndForeignItems(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	idr := e.account(t, e.user, true, "IDR")
	usd := e.account(t, e.user, false, "USD")

	mk := func(in recurring.CreateInput) recurring.Item {
		t.Helper()
		it, err := e.svc.Create(ctx, e.user, in)
		if err != nil {
			t.Fatal(err)
		}
		return it
	}
	mk(bill(idr)) // 54,000 monthly, due 31 Dec
	rent := bill(idr)
	rent.Name, rent.AmountMinor, rent.Cycle, rent.AnchorDate = "Kos", 120_000, recurring.Weekly, d("2026-12-20")
	weekly := mk(rent) // 120,000 * 52 / 12 = 520,000
	salary := bill(idr)
	salary.Kind, salary.Name, salary.AmountMinor = "INCOME", "Gaji", 9_000_000
	mk(salary)
	icloud := bill(usd)
	icloud.Name, icloud.AmountMinor = "iCloud", 299
	mk(icloud)
	paused := mk(bill(idr))
	off := false
	if _, err := e.svc.Update(ctx, e.user, paused.ID, recurring.UpdateInput{IsActive: &off}); err != nil {
		t.Fatal(err)
	}

	l, err := e.svc.List(ctx, e.user)
	if err != nil {
		t.Fatal(err)
	}
	if l.Currency != "IDR" || l.MonthlyTotalMinor != 54_000+520_000 || !l.ExcludesForeign {
		t.Errorf("total = %d %s excludesForeign=%v, want 574000 IDR true", l.MonthlyTotalMinor, l.Currency, l.ExcludesForeign)
	}
	if len(l.Items) != 5 || l.Items[0].ID != weekly.ID {
		t.Fatalf("listed %d items, first %v; want 5, the weekly one due 20 Dec first", len(l.Items), l.Items[0].ID)
	}
	if last := l.Items[len(l.Items)-1]; last.ID != paused.ID || last.DaysUntilDue != nil {
		t.Errorf("paused item must come last without a countdown, got %+v", last)
	}
	if got := l.Items[0]; got.MonthlyEquivalentMinor == nil || *got.MonthlyEquivalentMinor != 520_000 || *got.DaysUntilDue != 2 {
		t.Errorf("weekly item = %+v", got)
	}

	other := e.newUser(t, false)
	ol, err := e.svc.List(ctx, other)
	if err != nil || len(ol.Items) != 0 || ol.MonthlyTotalMinor != 0 || ol.ExcludesForeign {
		t.Errorf("another user sees %+v (%v)", ol, err)
	}
}

// BR-37: pause keeps the due date, resume moves it to the first occurrence on or after today.
func TestUpdate_PauseAndResume(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	in := bill(e.account(t, e.user, true, "IDR"))
	in.AnchorDate = d("2026-12-05") // overdue by 13 days, monthly
	it, err := e.svc.Create(ctx, e.user, in)
	if err != nil {
		t.Fatal(err)
	}
	off, on := false, true
	paused, err := e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{IsActive: &off})
	if err != nil || paused.IsActive || !paused.NextDueDate.Equal(d("2026-12-05")) {
		t.Fatalf("paused = %+v (%v), want inactive with the due date kept", paused, err)
	}
	resumed, err := e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{IsActive: &on})
	if err != nil || !resumed.IsActive || !resumed.NextDueDate.Equal(d("2027-01-05")) {
		t.Fatalf("resumed = %+v (%v), want 5 Jan", resumed, err)
	}
	again, err := e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{IsActive: &on, Name: ptr("Netflix 4K")})
	if err != nil || again.Name != "Netflix 4K" || !again.NextDueDate.Equal(d("2027-01-05")) {
		t.Errorf("resuming an active item changes nothing: %+v (%v)", again, err)
	}
}

func TestUpdate_FieldsAndRules(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	acc := e.account(t, e.user, true, "IDR")
	other := e.newUser(t, false)
	it, err := e.svc.Create(ctx, e.user, bill(acc))
	if err != nil {
		t.Fatal(err)
	}

	got, err := e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{
		AmountMinor: ptr(int64(60_000)), SetNote: true, Note: ptr("4K"), SetCategory: true, CategoryID: e.category(t, "subscriptions"),
	})
	if err != nil || got.AmountMinor != 60_000 || got.Note == nil || got.CategoryID == nil || !got.NextDueDate.Equal(d("2026-12-31")) {
		t.Fatalf("edited = %+v (%v); an amount, note or category edit keeps the due date", got, err)
	}
	got, err = e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{SetNote: true, SetCategory: true})
	if err != nil || got.Note != nil || got.CategoryID != nil {
		t.Errorf("null clears note and category: %+v (%v)", got, err)
	}
	got, err = e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{Cycle: ptr(recurring.Weekly), AnchorDate: ptr(d("2026-12-01"))})
	if err != nil || got.Cycle != recurring.Weekly || !got.NextDueDate.Equal(d("2026-12-22")) {
		t.Errorf("a new cycle or anchor moves the due date to the first occurrence from today: %+v (%v)", got, err)
	}

	_, err = e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{Name: ptr(" "), AmountMinor: ptr(int64(0))})
	wantField(t, err, "name", "REQUIRED")
	wantField(t, err, "amountMinor", "INVALID")
	_, err = e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{SetCategory: true, CategoryID: e.category(t, "salary")})
	wantField(t, err, "categoryId", "WRONG_TYPE")
	if _, err := e.svc.Update(ctx, other, it.ID, recurring.UpdateInput{Name: ptr("x")}); !errors.Is(err, recurring.ErrNotFound) {
		t.Errorf("another user's item: %v, want ErrNotFound", err)
	}
	if _, err := e.svc.Update(ctx, e.user, uuid.New(), recurring.UpdateInput{Name: ptr("x")}); !errors.Is(err, recurring.ErrNotFound) {
		t.Errorf("unknown item: %v, want ErrNotFound", err)
	}
	tracking := e.account(t, e.user, false, "IDR")
	withEnvelope, err := e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{SetEnvelope: true, EnvelopeID: ptr(e.envelope(t, e.user))})
	if err != nil || withEnvelope.EnvelopeID == nil {
		t.Fatalf("set Budget: %+v (%v)", withEnvelope, err)
	}
	if _, err := e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{AccountID: &tracking}); !errors.Is(err, ledger.ErrEnvelopeNotAllowed) {
		t.Errorf("moving a Budget item to a tracking account: %v, want ErrEnvelopeNotAllowed", err)
	}
}

func TestDelete_SettledJournalsKeepANullLink(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	acc := e.account(t, e.user, true, "IDR")
	e.fund(t, e.user, acc, 100_000)
	it, err := e.svc.Create(ctx, e.user, bill(acc))
	if err != nil {
		t.Fatal(err)
	}
	d, err := e.svc.Settle(ctx, e.user, key(), it.ID, recurring.SettleInput{})
	if err != nil || d.RecurringItemID == nil || *d.RecurringItemID != it.ID {
		t.Fatalf("settle = %+v (%v)", d, err)
	}
	if err := e.svc.Delete(ctx, e.user, it.ID); err != nil {
		t.Fatalf("delete an item with a settled journal: %v", err)
	}
	if link := scan[*uuid.UUID](t, e.pool, `SELECT recurring_item_id FROM journal_entries WHERE id = $1`, d.ID); link != nil {
		t.Errorf("journal still links to %v", *link)
	}
	if err := e.svc.Delete(ctx, e.user, it.ID); !errors.Is(err, recurring.ErrNotFound) {
		t.Errorf("second delete: %v, want ErrNotFound", err)
	}
	other := e.newUser(t, false)
	again, _ := e.svc.Create(ctx, e.user, bill(acc))
	if err := e.svc.Delete(ctx, other, again.ID); !errors.Is(err, recurring.ErrNotFound) {
		t.Errorf("another user's item: %v, want ErrNotFound", err)
	}
}

func TestSettle_ExpenseAdvancesTheDueDateOnce(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	acc := e.account(t, e.user, true, "IDR")
	bud := e.envelope(t, e.user)
	e.fund(t, e.user, acc, 200_000)
	in := bill(acc)
	in.EnvelopeID, in.CategoryID, in.AnchorDate = &bud, e.category(t, "subscriptions"), d("2026-01-31")
	in.AnchorDate = d("2026-12-31")
	it, err := e.svc.Create(ctx, e.user, in)
	if err != nil {
		t.Fatal(err)
	}

	got, err := e.svc.Settle(ctx, e.user, key(), it.ID, recurring.SettleInput{})
	if err != nil {
		t.Fatal(err)
	}
	if got.Type != "EXPENSE" || len(got.Postings) != 1 || got.Postings[0].AmountMinor != -54_000 || *got.Postings[0].EnvelopeID != bud || !got.OccurredAt.Equal(now) {
		t.Errorf("journal = %+v", got)
	}
	if got.CategoryID == nil || *got.CategoryID != *in.CategoryID || got.Note == nil || *got.Note != "Netflix" || got.RecurringItemID == nil {
		t.Errorf("category, note or link = %+v", got)
	}
	after, err := e.svc.Get(ctx, e.user, it.ID)
	if err != nil || !after.NextDueDate.Equal(d("2027-01-31")) || after.LastSettledAt == nil || !after.LastSettledAt.Equal(now) {
		t.Fatalf("after settle = %+v (%v), want next due 31 Jan 2027", after, err)
	}
	if bal := scan[int64](t, e.pool, `SELECT balance_minor FROM accounts WHERE id = $1`, acc); bal != 146_000 {
		t.Errorf("balance = %d, want 146000", bal)
	}
}

func TestSettle_IncomeWithEditedAmountAndDate(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	acc := e.account(t, e.user, true, "IDR")
	in := bill(acc)
	in.Kind, in.Name, in.AmountMinor, in.AnchorDate = "INCOME", "Gaji", 9_000_000, d("2026-12-25")
	in.CategoryID = e.category(t, "salary")
	it, err := e.svc.Create(ctx, e.user, in)
	if err != nil {
		t.Fatal(err)
	}
	at := now.Add(-48 * time.Hour)
	got, err := e.svc.Settle(ctx, e.user, key(), it.ID, recurring.SettleInput{AmountMinor: ptr(int64(8_500_000)), OccurredAt: at})
	if err != nil {
		t.Fatal(err)
	}
	if got.Type != "INCOME" || got.Postings[0].AmountMinor != 8_500_000 || !got.OccurredAt.Equal(at) || got.RecurringItemID == nil {
		t.Errorf("journal = %+v", got)
	}
	after, _ := e.svc.Get(ctx, e.user, it.ID)
	if !after.NextDueDate.Equal(d("2027-01-25")) {
		t.Errorf("next due = %s, want 25 Jan", after.NextDueDate.Format(time.DateOnly))
	}
	_, err = e.svc.Settle(ctx, e.user, key(), it.ID, recurring.SettleInput{AmountMinor: ptr(int64(0))})
	wantField(t, err, "amountMinor", "INVALID")
}

// An overdue item advances one occurrence per settle, so the missed ones stay visible (FR-REC-03).
func TestSettle_OverdueItemAdvancesOneOccurrence(t *testing.T) {
	e := setup(t)
	acc := e.account(t, e.user, true, "IDR")
	e.fund(t, e.user, acc, 1_000_000)
	in := bill(acc)
	in.Cycle, in.AnchorDate = recurring.Weekly, d("2026-11-27") // due 27 Nov, 4 Dec, 11 Dec, 18 Dec
	it, err := e.svc.Create(context.Background(), e.user, in)
	if err != nil {
		t.Fatal(err)
	}
	if _, err := e.svc.Settle(context.Background(), e.user, key(), it.ID, recurring.SettleInput{}); err != nil {
		t.Fatal(err)
	}
	after, _ := e.svc.Get(context.Background(), e.user, it.ID)
	if !after.NextDueDate.Equal(d("2026-12-04")) || *after.DaysUntilDue != -14 {
		t.Errorf("next due = %s, want 4 Dec (still overdue)", after.NextDueDate.Format(time.DateOnly))
	}
}

func TestSettle_InsufficientFundsLeavesTheItemAlone(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	acc := e.account(t, e.user, true, "IDR")
	e.fund(t, e.user, acc, 10_000)
	it, err := e.svc.Create(ctx, e.user, bill(acc))
	if err != nil {
		t.Fatal(err)
	}
	k := key()
	if _, err := e.svc.Settle(ctx, e.user, k, it.ID, recurring.SettleInput{}); !errors.Is(err, ledger.ErrInsufficientFunds) {
		t.Fatalf("settle: %v, want ErrInsufficientFunds", err)
	}
	after, _ := e.svc.Get(ctx, e.user, it.ID)
	if !after.NextDueDate.Equal(it.NextDueDate) || after.LastSettledAt != nil {
		t.Errorf("item changed: %+v", after)
	}
	if n := scan[int](t, e.pool, `SELECT count(*) FROM journal_entries WHERE recurring_item_id = $1`, it.ID); n != 0 {
		t.Errorf("%d journals written", n)
	}
	e.fund(t, e.user, acc, 100_000)
	if _, err := e.svc.Settle(ctx, e.user, k, it.ID, recurring.SettleInput{}); err != nil {
		t.Errorf("same key after funding: %v", err)
	}
}

func TestSettle_PausedAndForeignItems(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	acc := e.account(t, e.user, true, "IDR")
	e.fund(t, e.user, acc, 100_000)
	it, _ := e.svc.Create(ctx, e.user, bill(acc))
	off := false
	if _, err := e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{IsActive: &off}); err != nil {
		t.Fatal(err)
	}
	if _, err := e.svc.Settle(ctx, e.user, key(), it.ID, recurring.SettleInput{}); !errors.Is(err, recurring.ErrPaused) {
		t.Errorf("paused: %v, want ErrPaused", err)
	}
	other := e.newUser(t, false)
	if _, err := e.svc.Settle(ctx, other, key(), it.ID, recurring.SettleInput{}); !errors.Is(err, recurring.ErrNotFound) {
		t.Errorf("another user's item: %v, want ErrNotFound", err)
	}
	if _, err := e.svc.Settle(ctx, e.user, key(), uuid.New(), recurring.SettleInput{}); !errors.Is(err, recurring.ErrNotFound) {
		t.Errorf("unknown item: %v, want ErrNotFound", err)
	}
}

func TestSettle_SameKeyReplaysOneJournal(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	acc := e.account(t, e.user, true, "IDR")
	e.fund(t, e.user, acc, 500_000)
	it, _ := e.svc.Create(ctx, e.user, bill(acc))
	k := key()
	first, err := e.svc.Settle(ctx, e.user, k, it.ID, recurring.SettleInput{})
	if err != nil {
		t.Fatal(err)
	}
	second, err := e.svc.Settle(ctx, e.user, k, it.ID, recurring.SettleInput{})
	if err != nil || second.ID != first.ID {
		t.Fatalf("replay = %+v (%v), want journal %v", second, err, first.ID)
	}
	if n := scan[int](t, e.pool, `SELECT count(*) FROM journal_entries WHERE recurring_item_id = $1`, it.ID); n != 1 {
		t.Errorf("%d journals, want 1", n)
	}
	after, _ := e.svc.Get(ctx, e.user, it.ID)
	if !after.NextDueDate.Equal(d("2027-01-31")) {
		t.Errorf("advanced to %s, want 31 Jan once", after.NextDueDate.Format(time.DateOnly))
	}
	if _, err := e.svc.Settle(ctx, e.user, idempotency.Key{ID: k.ID, Hash: "other"}, it.ID, recurring.SettleInput{}); !errors.Is(err, idempotency.ErrReused) {
		t.Errorf("same key, other request: %v, want ErrReused", err)
	}
}

// Ten settles with different keys race for one item. A settle that reads the item after another committed
// settles the next occurrence; one that read it before is refused with ErrChanged. Either way the due date
// moves by exactly one occurrence per journal: no lost update, no double advance.
func TestSettle_ConcurrentKeysNeverDoubleAdvance(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	acc := e.account(t, e.user, true, "IDR")
	e.fund(t, e.user, acc, 1_000_000)
	it, _ := e.svc.Create(ctx, e.user, bill(acc))

	var wg sync.WaitGroup
	var mu sync.Mutex
	ok, conflict := 0, 0
	for i := 0; i < 10; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			_, err := e.svc.Settle(ctx, e.user, key(), it.ID, recurring.SettleInput{})
			mu.Lock()
			defer mu.Unlock()
			switch {
			case err == nil:
				ok++
			case errors.Is(err, recurring.ErrChanged):
				conflict++
			default:
				t.Errorf("settle: %v", err)
			}
		}()
	}
	wg.Wait()
	if ok < 1 || ok+conflict != 10 {
		t.Fatalf("ok=%d conflict=%d, want at least one success and nothing else", ok, conflict)
	}
	after, _ := e.svc.Get(ctx, e.user, it.ID)
	if want := recurring.NextDue(it.AnchorDate, it.Cycle, ok); !after.NextDueDate.Equal(want) {
		t.Errorf("next due = %s after %d settles, want %s", after.NextDueDate.Format(time.DateOnly), ok, want.Format(time.DateOnly))
	}
	if n := scan[int](t, e.pool, `SELECT count(*) FROM journal_entries WHERE recurring_item_id = $1`, it.ID); n != ok {
		t.Errorf("%d journals, want %d", n, ok)
	}
	if bal := scan[int64](t, e.pool, `SELECT balance_minor FROM accounts WHERE id = $1`, acc); bal != 1_000_000-54_000*int64(ok) {
		t.Errorf("balance = %d after %d settles", bal, ok)
	}
}

func TestSettle_UsesTheItemAsEdited(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	acc := e.account(t, e.user, true, "IDR")
	e.fund(t, e.user, acc, 500_000)
	it, _ := e.svc.Create(ctx, e.user, bill(acc))
	if _, err := e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{AmountMinor: ptr(int64(70_000))}); err != nil {
		t.Fatal(err)
	}
	d, err := e.svc.Settle(ctx, e.user, key(), it.ID, recurring.SettleInput{})
	if err != nil || d.Postings[0].AmountMinor != -70_000 {
		t.Errorf("settle after the edit = %+v (%v), want the new amount", d, err)
	}
}

// A settle that read the item before an edit committed must not post the old amount: it waits on the account
// lock, sees the item changed under its own lock and answers ErrChanged without writing.
func TestSettle_ItemEditedWhileWaitingForTheAccountIsRefused(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	acc := e.account(t, e.user, true, "IDR")
	e.fund(t, e.user, acc, 500_000)
	it, _ := e.svc.Create(ctx, e.user, bill(acc))

	tx, err := e.pool.Begin(ctx)
	if err != nil {
		t.Fatal(err)
	}
	defer func() { _ = tx.Rollback(ctx) }()
	if _, err := tx.Exec(ctx, `SELECT 1 FROM accounts WHERE id = $1 FOR UPDATE`, acc); err != nil {
		t.Fatal(err)
	}
	done := make(chan error, 1)
	go func() {
		_, err := e.svc.Settle(ctx, e.user, key(), it.ID, recurring.SettleInput{})
		done <- err
	}()
	// The settle is parked on the account lock once it shows up as a waiting backend.
	for i := 0; i < 200; i++ {
		if scan[int](t, e.pool, `SELECT count(*) FROM pg_stat_activity WHERE wait_event_type = 'Lock' AND query LIKE '%FOR UPDATE%'`) > 0 {
			break
		}
		time.Sleep(10 * time.Millisecond)
	}
	if _, err := e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{AmountMinor: ptr(int64(70_000))}); err != nil {
		t.Fatal(err)
	}
	if err := tx.Commit(ctx); err != nil {
		t.Fatal(err)
	}
	if err := <-done; !errors.Is(err, recurring.ErrChanged) {
		t.Fatalf("settle = %v, want ErrChanged", err)
	}
	if n := scan[int](t, e.pool, `SELECT count(*) FROM journal_entries WHERE recurring_item_id = $1`, it.ID); n != 0 {
		t.Errorf("%d journals written", n)
	}
}

func TestUpdate_SameAnchorAndCycleChangeNothing(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	acc := e.account(t, e.user, true, "IDR")
	in := bill(acc)
	in.AnchorDate = d("2026-12-01")
	it, err := e.svc.Create(ctx, e.user, in) // overdue by 17 days
	if err != nil {
		t.Fatal(err)
	}
	got, err := e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{Name: ptr("Netflix 4K"), Cycle: ptr(recurring.Monthly), AnchorDate: ptr(d("2026-12-01"))})
	if err != nil || !got.NextDueDate.Equal(d("2026-12-01")) || *got.DaysUntilDue != -17 {
		t.Fatalf("resent anchor and cycle: %+v (%v), want still due 1 Dec", got, err)
	}
	// An item whose anchor aged past the create window stays editable with a resent anchor.
	e.exec(t, `UPDATE recurring_items SET anchor_date = '2025-01-10', next_due_date = '2027-01-10' WHERE id = $1`, it.ID)
	got, err = e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{Name: ptr("Netflix"), AnchorDate: ptr(d("2025-01-10"))})
	if err != nil || !got.NextDueDate.Equal(d("2027-01-10")) {
		t.Fatalf("old anchor resent: %+v (%v)", got, err)
	}
}

func TestUpdate_AccountInAnotherCurrencyIsRefused(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	it, err := e.svc.Create(ctx, e.user, bill(e.account(t, e.user, false, "IDR")))
	if err != nil {
		t.Fatal(err)
	}
	usd := e.account(t, e.user, false, "USD")
	if _, err := e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{AccountID: &usd}); !errors.Is(err, ledger.ErrCurrencyMismatch) {
		t.Errorf("USD account: %v, want ErrCurrencyMismatch", err)
	}
	idr := e.account(t, e.user, true, "IDR")
	if got, err := e.svc.Update(ctx, e.user, it.ID, recurring.UpdateInput{AccountID: &idr}); err != nil || got.AccountID != idr {
		t.Errorf("same currency: %+v (%v)", got, err)
	}
}

func TestSettle_TrackingAccountAndDemoUser(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	demo := e.newUser(t, true)
	for _, user := range []uuid.UUID{e.user, demo} {
		acc := e.account(t, user, false, "IDR")
		e.fund(t, user, acc, 100_000)
		it, err := e.svc.Create(ctx, user, bill(acc))
		if err != nil {
			t.Fatal(err)
		}
		d, err := e.svc.Settle(ctx, user, key(), it.ID, recurring.SettleInput{})
		if err != nil || d.Postings[0].EnvelopeID != nil || d.Postings[0].AmountMinor != -54_000 {
			t.Errorf("settle on a tracking account = %+v (%v)", d, err)
		}
	}
}

// A delete racing a settle ends as one of two clean outcomes, never an FK error.
func TestSettle_DeleteRacingSettle(t *testing.T) {
	e := setup(t)
	ctx := context.Background()
	acc := e.account(t, e.user, true, "IDR")
	e.fund(t, e.user, acc, 1_000_000)
	for i := 0; i < 10; i++ {
		it, _ := e.svc.Create(ctx, e.user, bill(acc))
		var wg sync.WaitGroup
		var sErr, dErr error
		wg.Add(2)
		go func() { defer wg.Done(); _, sErr = e.svc.Settle(ctx, e.user, key(), it.ID, recurring.SettleInput{}) }()
		go func() { defer wg.Done(); dErr = e.svc.Delete(ctx, e.user, it.ID) }()
		wg.Wait()
		if dErr != nil {
			t.Fatalf("delete: %v", dErr)
		}
		if sErr != nil && !errors.Is(sErr, recurring.ErrChanged) && !errors.Is(sErr, recurring.ErrNotFound) {
			t.Fatalf("settle: %v", sErr)
		}
	}
}
