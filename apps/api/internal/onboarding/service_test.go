package onboarding_test

import (
	"context"
	"errors"
	"fmt"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/card"
	"github.com/radityawisnucn/simpul/apps/api/internal/envelope"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/onboarding"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func ptr[T any](v T) *T { return &v }

func newUser(t *testing.T, pool *pgxpool.Pool) uuid.UUID {
	t.Helper()
	var id uuid.UUID
	err := pool.QueryRow(context.Background(),
		`INSERT INTO users (email, password_hash, display_name) VALUES ($1, 'x', 'Rani') RETURNING id`,
		uuid.NewString()+"@example.com").Scan(&id)
	if err != nil {
		t.Fatal(err)
	}
	return id
}

func key(t *testing.T) idempotency.Key {
	t.Helper()
	h, err := idempotency.Hash("POST", "/onboarding/complete", uuid.NewString())
	if err != nil {
		t.Fatal(err)
	}
	return idempotency.Key{ID: uuid.New(), Hash: h}
}

// input is a funded Wallet with one Pocket and one allocated Budget, in USD so the profile visibly changes.
func input() onboarding.Input {
	return onboarding.Input{
		Profile: onboarding.Profile{Locale: "en", BaseCurrency: "USD", IncomeFrequency: "WEEKLY", IncomeAnchor: ptr(time.Date(2026, 12, 18, 0, 0, 0, 0, time.UTC))},
		Accounts: []onboarding.AccountInput{
			{ClientRef: "w", Account: account.CreateInput{Name: "Cash", Type: "CASH", InstitutionName: "Cash", Currency: "USD", IsBudgeted: ptr(true)}},
			{ClientRef: "p", ParentRef: ptr("w"), Account: account.CreateInput{Name: "Daily", OpeningBalanceMinor: 1000}},
		},
		Envelopes:   []onboarding.EnvelopeInput{{ClientRef: "e", Envelope: envelope.CreateInput{Name: "Food", Kind: "NEEDS"}}},
		Allocations: []onboarding.Allocation{{AccountRef: "p", EnvelopeRef: "e", AmountMinor: 400}},
	}
}

func TestComplete_Result(t *testing.T) {
	pool := testdb.New(t)
	svc := onboarding.NewService(pool)
	uid := newUser(t, pool)
	res, err := svc.Complete(context.Background(), uid, key(t), input())
	if err != nil {
		t.Fatal(err)
	}
	if len(res.Accounts) != 2 || res.Accounts[0].ClientRef != "w" || res.Accounts[1].ClientRef != "p" ||
		len(res.Envelopes) != 1 || res.Envelopes[0].ClientRef != "e" {
		t.Fatalf("result = %+v", res)
	}
	var cell int64
	if err := pool.QueryRow(context.Background(), `SELECT balance_minor FROM account_envelope_balances WHERE account_id = $1 AND envelope_id = $2`,
		res.Accounts[1].ID, res.Envelopes[0].ID).Scan(&cell); err != nil || cell != 400 {
		t.Errorf("cell = %d, %v", cell, err)
	}
	if broken, err := ledger.Reconcile(context.Background(), pool); err != nil || len(broken) > 0 {
		t.Errorf("reconcile: %v %v", broken, err)
	}
}

// holdUserLock locks the user row from another transaction until release is called.
func holdUserLock(t *testing.T, pool *pgxpool.Pool, uid uuid.UUID) (release func()) {
	t.Helper()
	tx, err := pool.Begin(context.Background())
	if err != nil {
		t.Fatal(err)
	}
	if _, err := tx.Exec(context.Background(), `SELECT id FROM users WHERE id = $1 FOR UPDATE`, uid); err != nil {
		t.Fatal(err)
	}
	return func() { _ = tx.Rollback(context.Background()) }
}

// Two devices finishing setup at once: exactly one wins, the other learns it is done. Both start while
// the user row is held, so without Complete's own user lock both would read is_onboarded = false
// before queueing on the profile UPDATE, and the second would fail on NAME_TAKEN instead.
func TestComplete_ConcurrentCompletesOneWins(t *testing.T) {
	pool := testdb.New(t)
	svc := onboarding.NewService(pool)
	uid := newUser(t, pool)

	release := holdUserLock(t, pool, uid)
	errs := make([]error, 2)
	var wg sync.WaitGroup
	for i := range errs {
		wg.Go(func() { _, errs[i] = svc.Complete(context.Background(), uid, key(t), input()) })
	}
	time.Sleep(200 * time.Millisecond) // both requests reach the lock
	release()
	wg.Wait()
	var ok, done int
	for _, err := range errs {
		switch {
		case err == nil:
			ok++
		case errors.Is(err, onboarding.ErrAlreadyCompleted):
			done++
		default:
			t.Errorf("unexpected error: %v", err)
		}
	}
	if ok != 1 || done != 1 {
		t.Fatalf("ok = %d, already completed = %d; want 1 and 1", ok, done)
	}
	var accounts int
	if err := pool.QueryRow(context.Background(), `SELECT count(*) FROM accounts WHERE user_id = $1`, uid).Scan(&accounts); err != nil || accounts != 2 {
		t.Errorf("accounts = %d, %v", accounts, err)
	}
}

// A direct caller cannot skip idempotency with the zero Key.
func TestComplete_ZeroKeyRefused(t *testing.T) {
	pool := testdb.New(t)
	uid := newUser(t, pool)
	_, err := onboarding.NewService(pool).Complete(context.Background(), uid, idempotency.Key{}, input())
	var ve *auth.ValidationError
	if !errors.As(err, &ve) || ve.Fields[0].Field != "Idempotency-Key" {
		t.Fatalf("err = %v, want a validation error on Idempotency-Key", err)
	}
	var onboarded bool
	if err := pool.QueryRow(context.Background(), `SELECT is_onboarded FROM users WHERE id = $1`, uid).Scan(&onboarded); err != nil || onboarded {
		t.Errorf("onboarded = %v, %v", onboarded, err)
	}
}

func TestComplete_BadFrequencyIsTheOnlyProfileError(t *testing.T) {
	pool := testdb.New(t)
	in := input()
	in.Profile.IncomeFrequency, in.Profile.IncomeAnchor = "YEARLY", nil
	_, err := onboarding.NewService(pool).Complete(context.Background(), newUser(t, pool), key(t), in)
	var ve *auth.ValidationError
	if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0] != (auth.FieldError{Field: "profile.incomeFrequency", Code: "INVALID"}) {
		t.Fatalf("err = %v", err)
	}
}

// PATCH /me racing complete loses neither write. It holds without the lock too (complete writes
// only its own columns); TestComplete_ConcurrentCompletesOneWins is the one that proves the lock.
func TestComplete_ConcurrentProfilePatchLosesNoWrite(t *testing.T) {
	pool := testdb.New(t)
	svc := onboarding.NewService(pool)
	authSvc := auth.NewService(pool, auth.NewTokens([]byte("test-secret-test-secret-test-secret"), time.Now), time.Now)
	for i := range 5 {
		uid := newUser(t, pool)
		var wg sync.WaitGroup
		var completeErr, patchErr error
		wg.Go(func() { _, completeErr = svc.Complete(context.Background(), uid, key(t), input()) })
		wg.Go(func() {
			_, patchErr = authSvc.UpdateProfile(context.Background(), uid, auth.ProfileUpdate{DisplayName: ptr(fmt.Sprintf("Nama %d", i))})
		})
		wg.Wait()
		if completeErr != nil || patchErr != nil {
			t.Fatalf("complete: %v, patch: %v", completeErr, patchErr)
		}
		p, err := authSvc.Me(context.Background(), uid)
		if err != nil {
			t.Fatal(err)
		}
		if p.DisplayName != fmt.Sprintf("Nama %d", i) || !p.IsOnboarded || p.BaseCurrency != "USD" || p.Locale != "en" ||
			p.IncomeFrequency == nil || *p.IncomeFrequency != "WEEKLY" {
			t.Errorf("run %d lost a write: %+v", i, p)
		}
	}
}

func sampleKey(t *testing.T) idempotency.Key {
	t.Helper()
	h, err := idempotency.Hash("POST", "/onboarding/sample", "")
	if err != nil {
		t.Fatal(err)
	}
	return idempotency.Key{ID: uuid.New(), Hash: h}
}

func newDemo(t *testing.T, pool *pgxpool.Pool) uuid.UUID {
	t.Helper()
	uid := newUser(t, pool)
	if _, err := pool.Exec(context.Background(), `UPDATE users SET is_demo = true, demo_expires_at = now() + interval '1 day' WHERE id = $1`, uid); err != nil {
		t.Fatal(err)
	}
	return uid
}

func count(t *testing.T, pool *pgxpool.Pool, query string, args ...any) int {
	t.Helper()
	var n int
	if err := pool.QueryRow(context.Background(), query, args...).Scan(&n); err != nil {
		t.Fatal(err)
	}
	return n
}

// The sample is a real setup: Wallets, Pockets, Budgets and allocations, then income and spending,
// all through the ledger, and the books balance.
func TestSample_SeedsThroughTheLedger(t *testing.T) {
	pool := testdb.New(t)
	cipher, err := card.NewCipher(make([]byte, 32))
	if err != nil {
		t.Fatal(err)
	}
	svc := onboarding.NewService(pool).WithCards(card.NewService(pool, cipher))
	uid := newDemo(t, pool)

	res, err := svc.Sample(context.Background(), uid, sampleKey(t))
	if err != nil {
		t.Fatal(err)
	}
	if len(res.Accounts) != 7 || len(res.Envelopes) != 11 {
		t.Fatalf("result = %d accounts, %d Budgets", len(res.Accounts), len(res.Envelopes))
	}
	for what, c := range map[string]struct {
		query    string
		min, max int
	}{
		"onboarded user":        {`SELECT count(*) FROM users WHERE id = $1 AND is_onboarded`, 1, 1},
		"opening balances":      {`SELECT count(*) FROM journal_entries WHERE user_id = $1 AND type = 'OPENING_BALANCE'`, 6, 6},
		"pay of past months":    {`SELECT count(*) FROM journal_entries WHERE user_id = $1 AND type = 'INCOME' AND note = 'Gaji'`, 4, 5},
		"months with spending":  {`SELECT count(DISTINCT date_trunc('month', occurred_at AT TIME ZONE 'Asia/Jakarta')) FROM journal_entries WHERE user_id = $1 AND type = 'EXPENSE'`, 4, 5},
		"journals ahead of now": {`SELECT count(*) FROM journal_entries WHERE user_id = $1 AND occurred_at > now()`, 0, 0},
		// The demo user must still have most of the 500 to try things with (BR-41).
		"all journals":             {`SELECT count(*) FROM journal_entries WHERE user_id = $1`, 130, 260},
		"entries without a kind":   {`SELECT count(*) FROM journal_entries WHERE user_id = $1 AND type IN ('INCOME', 'EXPENSE') AND category_id IS NULL`, 0, 0},
		"days of entry (BR-50)":    {`SELECT count(DISTINCT (created_at AT TIME ZONE 'Asia/Jakarta')::date) FROM journal_entries WHERE user_id = $1 AND type = 'EXPENSE'`, 90, 150},
		"overspent cells":          {`SELECT count(*) FROM account_envelope_balances WHERE user_id = $1 AND balance_minor < 0`, 0, 0},
		"targets":                  {`SELECT count(*) FROM envelopes WHERE user_id = $1 AND kind = 'SAVINGS' AND target_minor IS NOT NULL`, 3, 3},
		"asset classes":            {`SELECT count(DISTINCT asset_class) FROM assets WHERE user_id = $1`, 6, 6},
		"shares in dollars":        {`SELECT count(*) FROM assets WHERE user_id = $1 AND symbol = 'AAPL' AND quote_currency = 'USD'`, 1, 1},
		"bills, none of them late": {`SELECT count(*) FROM recurring_items WHERE user_id = $1 AND next_due_date >= (now() AT TIME ZONE 'Asia/Jakarta')::date`, 7, 7},
		"payments of bills":        {`SELECT count(*) FROM journal_entries WHERE user_id = $1 AND recurring_item_id IS NOT NULL`, 24, 30},
		"bills paid before":        {`SELECT count(*) FROM recurring_items WHERE user_id = $1 AND last_settled_at <= now()`, 6, 6},
		"pay and a yearly bill":    {`SELECT count(DISTINCT kind || cycle) FROM recurring_items WHERE user_id = $1`, 3, 3},
		"dollars spent":            {`SELECT count(*) FROM journal_entries j JOIN postings p ON p.journal_id = j.id WHERE j.user_id = $1 AND j.type = 'EXPENSE' AND p.currency = 'USD'`, 4, 5},
		"a goal part paid":         {`SELECT count(*) FROM envelopes WHERE user_id = $1 AND target_parts @> '[{"paid": true}]'`, 1, 1},
		"cards":                    {`SELECT count(*) FROM member_cards WHERE user_id = $1`, 5, 5},
	} {
		if n := count(t, pool, c.query, uid); n < c.min || n > c.max {
			t.Errorf("%s = %d, want %d to %d", what, n, c.min, c.max)
		}
	}
	// Budgets are listed in the order they were given, although one transaction made them all.
	envs, err := envelope.NewService(pool, time.Now).List(context.Background(), uid, false)
	if err != nil {
		t.Fatal(err)
	}
	for i, ref := range res.Envelopes {
		if got := envs.Items[i+1]; got.ID != ref.ID { // after Free Funds
			t.Errorf("Budget %d is %q, want %q", i, got.Name, ref.ClientRef)
		}
	}
	if broken, err := ledger.Reconcile(context.Background(), pool); err != nil || len(broken) > 0 {
		t.Errorf("reconcile: %v %v", broken, err)
	}
}

// A retry with the same key answers the stored result and seeds nothing twice.
func TestSample_ReplayAndSecondCall(t *testing.T) {
	pool := testdb.New(t)
	svc := onboarding.NewService(pool)
	uid := newDemo(t, pool)
	k := sampleKey(t)

	first, err := svc.Sample(context.Background(), uid, k)
	if err != nil {
		t.Fatal(err)
	}
	seeded := count(t, pool, `SELECT count(*) FROM journal_entries WHERE user_id = $1`, uid)
	again, err := svc.Sample(context.Background(), uid, k)
	if err != nil || fmt.Sprint(again) != fmt.Sprint(first) {
		t.Fatalf("replay = %+v, %v; want %+v", again, err, first)
	}
	if n := count(t, pool, `SELECT count(*) FROM journal_entries WHERE user_id = $1`, uid); n != seeded {
		t.Errorf("replay seeded again: %d journals, had %d", n, seeded)
	}
	if _, err := svc.Sample(context.Background(), uid, sampleKey(t)); !errors.Is(err, onboarding.ErrAlreadyCompleted) {
		t.Errorf("second call = %v, want ErrAlreadyCompleted", err)
	}
}

// Only a demo user gets the sample; a registered user keeps an empty start.
func TestSample_NotForRegisteredUsers(t *testing.T) {
	pool := testdb.New(t)
	uid := newUser(t, pool)
	_, err := onboarding.NewService(pool).Sample(context.Background(), uid, sampleKey(t))
	if !errors.Is(err, onboarding.ErrNotDemo) {
		t.Fatalf("err = %v, want ErrNotDemo", err)
	}
	if n := count(t, pool, `SELECT count(*) FROM accounts WHERE user_id = $1`, uid); n != 0 {
		t.Errorf("%d accounts left behind", n)
	}
}

// Somebody signed in gets the sample in a Space of its own; what they have stays as it was (ADR-0061).
func TestSampleSpace_LeavesTheUserAlone(t *testing.T) {
	pool := testdb.New(t)
	ctx := context.Background()
	svc := onboarding.NewService(pool)
	uid := newUser(t, pool)
	k := sampleKey(t)

	sp, err := svc.SampleSpace(ctx, uid, k)
	if err != nil {
		t.Fatal(err)
	}
	if !sp.IsSample || !sp.IsOnboarded || sp.ID == uid {
		t.Fatalf("space = %+v", sp)
	}
	seeded := count(t, pool, `SELECT count(*) FROM journal_entries WHERE user_id = $1`, sp.ID)
	if seeded < 130 {
		t.Errorf("%d journals in the sample", seeded)
	}
	if n := count(t, pool, `SELECT count(*) FROM accounts WHERE user_id = $1`, uid); n != 0 {
		t.Errorf("the user got %d accounts", n)
	}
	// The same key, and a new one, both answer the Space there is.
	for _, key := range []idempotency.Key{k, sampleKey(t)} {
		again, err := svc.SampleSpace(ctx, uid, key)
		if err != nil || again.ID != sp.ID || !again.IsOnboarded {
			t.Fatalf("again = %+v, %v", again, err)
		}
	}
	if n := count(t, pool, `SELECT count(*) FROM journal_entries`); n != seeded {
		t.Errorf("%d journals, had %d", n, seeded)
	}
	if broken, err := ledger.Reconcile(ctx, pool); err != nil || len(broken) > 0 {
		t.Errorf("reconcile: %v %v", broken, err)
	}
	if _, err := svc.SampleSpace(ctx, uid, idempotency.Key{}); !errors.Is(err, onboarding.ErrKeyRequired) {
		t.Errorf("no key: %v", err)
	}
}

func TestSample_ZeroKeyRefused(t *testing.T) {
	pool := testdb.New(t)
	_, err := onboarding.NewService(pool).Sample(context.Background(), newDemo(t, pool), idempotency.Key{})
	if !errors.Is(err, onboarding.ErrKeyRequired) {
		t.Fatalf("err = %v", err)
	}
}

// FR-ONB-07: a Bill's due day becomes a monthly recurring item, due on the next such day.
func TestComplete_CreatesBills(t *testing.T) {
	pool := testdb.New(t)
	uid := newUser(t, pool)
	in := input()
	in.Bills = []onboarding.Bill{{Name: "Internet", AccountRef: "p", EnvelopeRef: "e", AmountMinor: 300, DueDay: 31}}
	res, err := onboarding.NewService(pool).Complete(context.Background(), uid, key(t), in)
	if err != nil {
		t.Fatal(err)
	}
	var (
		kind, name, cycle string
		account, env      uuid.UUID
		amount            int64
		anchorDay         int
		due               string
	)
	if err := pool.QueryRow(context.Background(), `SELECT kind, name, cycle, account_id, envelope_id, amount_minor,
		extract(day FROM anchor_date)::int, next_due_date::text
		FROM recurring_items WHERE user_id = $1`, uid).Scan(&kind, &name, &cycle, &account, &env, &amount, &anchorDay, &due); err != nil {
		t.Fatal(err)
	}
	// A day of 31 is always next due on the last day of the current month (BR-36).
	jakarta, err := time.LoadLocation("Asia/Jakarta")
	if err != nil {
		t.Fatal(err)
	}
	now := time.Now().In(jakarta)
	wantDue := time.Date(now.Year(), now.Month()+1, 0, 0, 0, 0, 0, time.UTC).Format(time.DateOnly)
	if kind != "EXPENSE" || name != "Internet" || cycle != "MONTHLY" || amount != 300 || anchorDay != 31 || due != wantDue {
		t.Errorf("item = %s %s %s %d day %d due %s, want %s", kind, name, cycle, amount, anchorDay, due, wantDue)
	}
	if account != res.Accounts[1].ID || env != res.Envelopes[0].ID {
		t.Errorf("targets = %s %s", account, env)
	}
}

func TestComplete_BillFieldErrors(t *testing.T) {
	pool := testdb.New(t)
	in := input()
	in.Bills = []onboarding.Bill{{Name: " ", AccountRef: "w", EnvelopeRef: "x", AmountMinor: 0, DueDay: 32}}
	_, err := onboarding.NewService(pool).Complete(context.Background(), newUser(t, pool), key(t), in)
	var ve *auth.ValidationError
	if !errors.As(err, &ve) {
		t.Fatalf("err = %v", err)
	}
	got := map[string]string{}
	for _, f := range ve.Fields {
		got[f.Field] = f.Code
	}
	for field, code := range map[string]string{
		"recurringItems[0].name": "REQUIRED", "recurringItems[0].accountRef": "HAS_POCKETS",
		"recurringItems[0].envelopeRef": "UNKNOWN", "recurringItems[0].amountMinor": "INVALID",
		"recurringItems[0].dueDay": "INVALID",
	} {
		if got[field] != code {
			t.Errorf("%s = %q, want %q (all %v)", field, got[field], code, got)
		}
	}
}

// What a demo user filled in themselves stays as long as a session; the sample does not (ADR-0072).
func TestComplete_KeepsADemoLonger(t *testing.T) {
	pool := testdb.New(t)
	svc := onboarding.NewService(pool)
	days := func(id uuid.UUID) int {
		return count(t, pool, `SELECT round(extract(epoch FROM demo_expires_at - now()) / 86400)::int FROM users WHERE id = $1`, id)
	}
	own, sample := newDemo(t, pool), newDemo(t, pool)
	if _, err := svc.Complete(context.Background(), own, key(t), input()); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Sample(context.Background(), sample, key(t)); err != nil {
		t.Fatal(err)
	}
	if a, b := days(own), days(sample); a != 30 || b != 1 {
		t.Fatalf("days left: own %d, sample %d", a, b)
	}
}

// ADR-0073: a Budget of the wizard names its category by code.
func TestComplete_BudgetCategory(t *testing.T) {
	pool := testdb.New(t)
	svc := onboarding.NewService(pool)
	uid := newUser(t, pool)
	for code, want := range map[string]string{"nope": "UNKNOWN", "salary": "WRONG_TYPE"} {
		in := input()
		in.Envelopes[0].CategoryCode = ptr(code)
		_, err := svc.Complete(context.Background(), uid, key(t), in)
		var ve *auth.ValidationError
		if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0] != (auth.FieldError{Field: "envelopes[0].categoryCode", Code: want}) {
			t.Errorf("%s: err = %v", code, err)
		}
	}
	in := input()
	in.Envelopes[0].CategoryCode = ptr("food_drinks.coffee_snacks")
	res, err := svc.Complete(context.Background(), uid, key(t), in)
	if err != nil {
		t.Fatal(err)
	}
	if n := count(t, pool, `SELECT count(*) FROM envelopes e JOIN categories c ON c.id = e.default_category_id WHERE e.id = $1 AND c.code = 'food_drinks.coffee_snacks'`, res.Envelopes[0].ID); n != 1 {
		t.Error("the Budget has no default category")
	}
}
