package ledger_test

import (
	"context"
	"errors"
	"testing"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

func categoryID(t *testing.T, pool *pgxpool.Pool, code string) *uuid.UUID {
	t.Helper()
	id := mustScan[uuid.UUID](t, pool, `SELECT id FROM categories WHERE code = $1`, code)
	return &id
}

func wantFieldCode(t *testing.T, err error, field, code string) {
	t.Helper()
	var ve *auth.ValidationError
	if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0].Field != field || ve.Fields[0].Code != code {
		t.Fatalf("err = %v, want %s %s", err, field, code)
	}
}

func storedCategory(t *testing.T, svc *ledger.Service, user, journal uuid.UUID) *uuid.UUID {
	t.Helper()
	d, err := svc.Get(context.Background(), user, journal)
	if err != nil {
		t.Fatal(err)
	}
	return d.CategoryID
}

func sameID(a, b *uuid.UUID) bool { return a == nil && b == nil || a != nil && b != nil && *a == *b }

// BR-10: INCOME takes INCOME categories, EXPENSE takes EXPENSE ones, and a wrong or unknown one writes nothing.
func TestEntry_CategoryFollowsTheJournalType(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	salary, food := categoryID(t, pool, "salary"), categoryID(t, pool, "food_drinks")
	unknown := uuid.New()

	in := entry(acc, 5_000)
	in.CategoryID = salary
	res, err := svc.Income(ctx, user, noKey, in)
	if err != nil || !sameID(storedCategory(t, svc, user, res.Journal.ID), salary) {
		t.Fatalf("income with category: %v", err)
	}
	in.CategoryID = food
	if _, err := svc.Income(ctx, user, noKey, in); err == nil {
		t.Fatal("income with an expense category was accepted")
	} else {
		wantFieldCode(t, err, "categoryId", "WRONG_TYPE")
	}
	in.CategoryID = &unknown
	_, err = svc.Expense(ctx, user, noKey, in)
	wantFieldCode(t, err, "categoryId", "UNKNOWN")
	in.CategoryID = salary
	_, err = svc.Expense(ctx, user, noKey, in)
	wantFieldCode(t, err, "categoryId", "WRONG_TYPE")
	if n := journals(t, pool, user); n != 1 {
		t.Errorf("%d journals, want only the first income", n)
	}

	in.CategoryID = food
	res, err = svc.Expense(ctx, user, noKey, in)
	if err != nil || !sameID(storedCategory(t, svc, user, res.Journal.ID), food) {
		t.Fatalf("expense with category: %v", err)
	}
	res, err = svc.Income(ctx, user, noKey, entry(acc, 100))
	if err != nil || storedCategory(t, svc, user, res.Journal.ID) != nil {
		t.Errorf("income without category: %v", err)
	}
}

func TestExpense_DefaultsToTheBudgetsCategory(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 100_000)
	food, transport := categoryID(t, pool, "food_drinks"), categoryID(t, pool, "transport")
	budget := newEnvelope(t, pool, user)
	mustExec(t, pool, `UPDATE envelopes SET default_category_id = $2 WHERE id = $1`, budget, food)
	mustExec(t, pool, `INSERT INTO account_envelope_balances (account_id, envelope_id, user_id, balance_minor) VALUES ($1, $2, $3, 0)`, acc, budget, user)

	res, err := svc.Expense(ctx, user, noKey, withEnvelope(entry(acc, 1_000), budget))
	if err != nil || !sameID(storedCategory(t, svc, user, res.Journal.ID), food) {
		t.Fatalf("default category: %v", err)
	}
	explicit := withEnvelope(entry(acc, 1_000), budget)
	explicit.CategoryID = transport
	res, err = svc.Expense(ctx, user, noKey, explicit)
	if err != nil || !sameID(storedCategory(t, svc, user, res.Journal.ID), transport) {
		t.Fatalf("explicit category: %v", err)
	}
	// Free Funds has no default.
	res, err = svc.Expense(ctx, user, noKey, entry(acc, 1_000))
	if err != nil || storedCategory(t, svc, user, res.Journal.ID) != nil {
		t.Errorf("free funds expense: %v", err)
	}
}

func TestCorrections_KeepTheCategory(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 100_000)
	food, transport, salary := categoryID(t, pool, "food_drinks"), categoryID(t, pool, "transport"), categoryID(t, pool, "salary")
	in := entry(acc, 1_000)
	in.CategoryID = food
	orig, err := svc.Expense(ctx, user, noKey, in)
	if err != nil {
		t.Fatal(err)
	}

	// Amend without a category carries the original's; with one it replaces it; a wrong type is refused.
	kept, err := svc.Amend(ctx, user, noKey, orig.Journal.ID, amend(acc, 2_000))
	if err != nil {
		t.Fatal(err)
	}
	if !sameID(storedCategory(t, svc, user, kept.Journal.ID), food) {
		t.Error("amend did not carry the category")
	}
	a := amend(acc, 3_000)
	a.CategoryID = transport
	changed, err := svc.Amend(ctx, user, noKey, kept.Journal.ID, a)
	if err != nil || !sameID(storedCategory(t, svc, user, changed.Journal.ID), transport) {
		t.Fatalf("amend with category: %v", err)
	}
	a.CategoryID = salary
	_, err = svc.Amend(ctx, user, noKey, changed.Journal.ID, a)
	wantFieldCode(t, err, "categoryId", "WRONG_TYPE")

	// A reversal copies the category of the journal it voids.
	rev, err := svc.Reverse(ctx, user, noKey, changed.Journal.ID)
	if err != nil || !sameID(storedCategory(t, svc, user, rev.Journal.ID), transport) {
		t.Fatalf("reversal: %v", err)
	}
	wantClean(t, pool)
}

func TestAmend_CategoryOnlyForIncomeAndExpense(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 100_000)
	a, b := newEnvelope(t, pool, user), newEnvelope(t, pool, user)
	if _, err := svc.EnvelopeTransfer(ctx, user, noKey, ledger.EnvelopeTransferInput{AccountID: acc, FromEnvelopeID: freeFunds(t, pool, user), ToEnvelopeID: a, AmountMinor: 100, OccurredAt: now}); err != nil {
		t.Fatal(err)
	}
	tr, err := svc.EnvelopeTransfer(ctx, user, noKey, ledger.EnvelopeTransferInput{AccountID: acc, FromEnvelopeID: a, ToEnvelopeID: b, AmountMinor: 50, OccurredAt: now})
	if err != nil {
		t.Fatal(err)
	}
	in := ledger.AmendInput{AccountID: &acc, FromEnvelopeID: &a, ToEnvelopeID: &b, AmountMinor: 40, OccurredAt: now, CategoryID: categoryID(t, pool, "food_drinks")}
	_, err = svc.Amend(ctx, user, noKey, tr.Journal.ID, in)
	wantFieldCode(t, err, "categoryId", "NOT_ALLOWED")
}

// FR-TXN-05, BR-09: category and note change in place, together or alone, on INCOME and EXPENSE.
func TestEdit_NoteAndCategory(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user, other := newUser(t, pool, false), newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 100_000)
	food, salary := categoryID(t, pool, "food_drinks"), categoryID(t, pool, "salary")
	exp, err := svc.Expense(ctx, user, noKey, entry(acc, 1_000))
	if err != nil {
		t.Fatal(err)
	}
	id := exp.Journal.ID

	d, err := svc.Edit(ctx, user, id, ledger.EditInput{SetNote: true, Note: ptr("kopi"), SetCategory: true, CategoryID: food})
	if err != nil || !sameID(d.CategoryID, food) || d.Note == nil || *d.Note != "kopi" {
		t.Fatalf("both: %+v %v", d, err)
	}
	// Setting only the note leaves the category; only the category leaves the note.
	d, err = svc.Edit(ctx, user, id, ledger.EditInput{SetNote: true, Note: ptr("susu")})
	if err != nil || !sameID(d.CategoryID, food) {
		t.Fatalf("note only: %+v %v", d, err)
	}
	d, err = svc.Edit(ctx, user, id, ledger.EditInput{SetCategory: true})
	if err != nil || d.CategoryID != nil || d.Note == nil || *d.Note != "susu" {
		t.Fatalf("clear category: %+v %v", d, err)
	}

	// Refused edits change nothing, not even the note sent with them.
	_, err = svc.Edit(ctx, user, id, ledger.EditInput{SetNote: true, Note: ptr("baru"), SetCategory: true, CategoryID: salary})
	wantFieldCode(t, err, "categoryId", "WRONG_TYPE")
	if got, _ := svc.Get(ctx, user, id); got.Note == nil || *got.Note != "susu" {
		t.Errorf("note changed by a refused edit: %v", got.Note)
	}
	if _, err := svc.Edit(ctx, other, id, ledger.EditInput{SetCategory: true, CategoryID: food}); !errors.Is(err, ledger.ErrJournalNotFound) {
		t.Errorf("foreign journal: %v", err)
	}

	// A REVERSAL keeps the category it copied: setting or clearing is refused and the stored value stays (BR-10).
	if _, err := svc.Edit(ctx, user, id, ledger.EditInput{SetCategory: true, CategoryID: food}); err != nil {
		t.Fatal(err)
	}
	rev, err := svc.Reverse(ctx, user, noKey, id)
	if err != nil {
		t.Fatal(err)
	}
	for _, in := range []ledger.EditInput{
		{SetCategory: true, CategoryID: food}, {SetCategory: true}, {SetNote: true, Note: ptr("x"), SetCategory: true},
	} {
		_, err = svc.Edit(ctx, user, rev.Journal.ID, in)
		wantFieldCode(t, err, "categoryId", "NOT_ALLOWED")
	}
	if !sameID(storedCategory(t, svc, user, rev.Journal.ID), food) {
		t.Error("the reversal lost its category")
	}

	// A journal that is already voided keeps its category, so the pair cannot split; its note stays editable.
	for _, in := range []ledger.EditInput{{SetCategory: true, CategoryID: salary}, {SetCategory: true}} {
		if _, err := svc.Edit(ctx, user, id, in); !errors.Is(err, ledger.ErrNotReversible) {
			t.Errorf("edit category of a voided journal: %v", err)
		}
	}
	if d, err := svc.Edit(ctx, user, id, ledger.EditInput{SetNote: true, Note: ptr("batal")}); err != nil || d.Note == nil || *d.Note != "batal" || !sameID(d.CategoryID, food) {
		t.Errorf("note of a voided journal: %+v %v", d, err)
	}

	// The same holds for the journal an amendment replaced.
	cur, err := svc.Expense(ctx, user, noKey, entry(acc, 500))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Amend(ctx, user, noKey, cur.Journal.ID, amend(acc, 600)); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Edit(ctx, user, cur.Journal.ID, ledger.EditInput{SetCategory: true, CategoryID: food}); !errors.Is(err, ledger.ErrNotReversible) {
		t.Errorf("edit category of an amended journal: %v", err)
	}
}
