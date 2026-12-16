package ledger_test

import (
	"context"
	"errors"
	"reflect"
	"strings"
	"sync"
	"sync/atomic"
	"testing"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

func TestGet_ReturnsPostingsAndNoLinks(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user, other := newUser(t, pool, false), newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	ff := freeFunds(t, pool, user)
	res, err := svc.Income(ctx, user, noKey, entry(acc, 1_000))
	if err != nil {
		t.Fatal(err)
	}

	got, err := svc.Get(ctx, user, res.Journal.ID)
	if err != nil {
		t.Fatal(err)
	}
	want := []ledger.Posting{{AccountID: acc, EnvelopeID: &ff, AmountMinor: 1_000, Currency: "IDR"}}
	if got.Type != "INCOME" || !got.OccurredAt.Equal(now) || got.CreatedAt.IsZero() || !reflect.DeepEqual(got.Postings, want) {
		t.Errorf("detail = %+v", got)
	}
	if got.ReversedAt != nil || got.ReversalOf != nil || got.ReversedBy != nil || got.AmendsID != nil || got.AmendedBy != nil {
		t.Errorf("links = %+v, want none", got)
	}
	for name, ids := range map[string][2]uuid.UUID{"foreign": {other, res.Journal.ID}, "unknown": {user, uuid.New()}} {
		if _, err := svc.Get(ctx, ids[0], ids[1]); !errors.Is(err, ledger.ErrJournalNotFound) {
			t.Errorf("%s: err = %v, want ErrJournalNotFound", name, err)
		}
	}
}

func TestReverse_ExpenseRestoresMoneyAtTheOriginalDate(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	food := newEnvelope(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(acc, 1_000)); err != nil {
		t.Fatal(err)
	}
	in := withEnvelope(entry(acc, 400), food)
	in.OccurredAt = now.AddDate(0, -2, 0)
	spent, err := svc.Expense(ctx, user, noKey, in)
	if err != nil {
		t.Fatal(err)
	}

	res, err := svc.Reverse(ctx, user, noKey, spent.Journal.ID)
	if err != nil {
		t.Fatal(err)
	}
	want := []ledger.Posting{{AccountID: acc, EnvelopeID: &food, AmountMinor: 400, Currency: "IDR"}}
	if res.Journal.Type != "REVERSAL" || !res.Journal.OccurredAt.Equal(in.OccurredAt) || !reflect.DeepEqual(res.Journal.Postings, want) {
		t.Errorf("journal = %+v", res.Journal)
	}
	if len(res.Accounts) != 1 || res.Accounts[0].BalanceMinor != 1_000 || len(res.Cells) != 1 || res.Cells[0].BalanceMinor != 0 || len(res.Warnings) != 0 {
		t.Errorf("result = %+v", res)
	}
	if balance(t, pool, acc) != 1_000 || cell(t, pool, acc, food) != 0 {
		t.Error("database does not match the result")
	}

	orig, err := svc.Get(ctx, user, spent.Journal.ID)
	if err != nil {
		t.Fatal(err)
	}
	mirror, err := svc.Get(ctx, user, res.Journal.ID)
	if err != nil {
		t.Fatal(err)
	}
	if orig.ReversedAt == nil || orig.ReversedBy == nil || *orig.ReversedBy != mirror.ID || orig.AmendedBy != nil {
		t.Errorf("original = %+v", orig)
	}
	if mirror.ReversalOf == nil || *mirror.ReversalOf != orig.ID || mirror.ReversedAt != nil {
		t.Errorf("reversal = %+v", mirror)
	}
	wantClean(t, pool)
}

func TestReverse_TransfersMoveBack(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	a, b := newAccount(t, pool, user, true), newAccount(t, pool, user, false)
	food, ff := newEnvelope(t, pool, user), freeFunds(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(a, 1_000)); err != nil {
		t.Fatal(err)
	}
	env, err := svc.EnvelopeTransfer(ctx, user, noKey, envTransfer(a, ff, food, 600))
	if err != nil {
		t.Fatal(err)
	}
	move := acctTransfer(a, b, 250)
	move.FromEnvelopeID = &food
	moved, err := svc.AccountTransfer(ctx, user, noKey, move)
	if err != nil {
		t.Fatal(err)
	}

	if _, err := svc.Reverse(ctx, user, noKey, moved.Journal.ID); err != nil {
		t.Fatal(err)
	}
	if balance(t, pool, a) != 1_000 || balance(t, pool, b) != 0 || cell(t, pool, a, food) != 600 {
		t.Error("account transfer not undone")
	}
	res, err := svc.Reverse(ctx, user, noKey, env.Journal.ID)
	if err != nil {
		t.Fatal(err)
	}
	if cell(t, pool, a, food) != 0 || cell(t, pool, a, ff) != 1_000 || len(res.Warnings) != 0 {
		t.Errorf("envelope transfer not undone: %+v", res)
	}
	wantClean(t, pool)
}

// Reversing money that was already moved on overdraws the cell, which is allowed and warns (BR-03).
func TestReverse_OverdrawnCellWarns(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	food, ff := newEnvelope(t, pool, user), freeFunds(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(acc, 1_000)); err != nil {
		t.Fatal(err)
	}
	env, err := svc.EnvelopeTransfer(ctx, user, noKey, envTransfer(acc, ff, food, 600))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Expense(ctx, user, noKey, withEnvelope(entry(acc, 500), food)); err != nil {
		t.Fatal(err)
	}
	res, err := svc.Reverse(ctx, user, noKey, env.Journal.ID)
	if err != nil {
		t.Fatal(err)
	}
	if cell(t, pool, acc, food) != -500 || !reflect.DeepEqual(res.Warnings, []string{ledger.WarningCellOverspent}) {
		t.Errorf("res = %+v", res)
	}
	wantClean(t, pool)
}

func TestReverse_Rejects(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user, other := newUser(t, pool, false), newUser(t, pool, false)

	income := func(acc uuid.UUID) uuid.UUID {
		t.Helper()
		res, err := svc.Income(ctx, user, noKey, entry(acc, 1_000))
		if err != nil {
			t.Fatal(err)
		}
		return res.Journal.ID
	}

	spentAcc := newAccount(t, pool, user, true)
	spent := income(spentAcc)
	if _, err := svc.Expense(ctx, user, noKey, entry(spentAcc, 1)); err != nil {
		t.Fatal(err)
	}
	done := income(newAccount(t, pool, user, true))
	mirror, err := svc.Reverse(ctx, user, noKey, done)
	if err != nil {
		t.Fatal(err)
	}
	opening := mustScan[uuid.UUID](t, pool,
		`INSERT INTO journal_entries (user_id, type, occurred_at) VALUES ($1, 'OPENING_BALANCE', now()) RETURNING id`, user)

	archivedAcc := newAccount(t, pool, user, true)
	income(archivedAcc)
	// Only an empty account can be archived.
	emptied, err := svc.Expense(ctx, user, noKey, entry(archivedAcc, 1_000))
	if err != nil {
		t.Fatal(err)
	}
	mustExec(t, pool, `UPDATE accounts SET is_archived = true WHERE id = $1`, archivedAcc)

	envAcc, envelope := newAccount(t, pool, user, true), newEnvelope(t, pool, user)
	income(envAcc)
	onArchivedEnv, err := svc.Expense(ctx, user, noKey, withEnvelope(entry(envAcc, 1), envelope))
	if err != nil {
		t.Fatal(err)
	}
	mustExec(t, pool, `UPDATE envelopes SET is_archived = true WHERE id = $1`, envelope)

	wallet := newAccount(t, pool, user, true)
	onWallet := income(wallet)
	newPocket(t, pool, user, wallet)

	// Spend it all, then stop budgeting the account: the old posting's cell no longer fits it.
	toggled := newAccount(t, pool, user, true)
	beforeToggle := income(toggled)
	if _, err := svc.Expense(ctx, user, noKey, entry(toggled, 1_000)); err != nil {
		t.Fatal(err)
	}
	mustExec(t, pool, `UPDATE accounts SET is_budgeted = false WHERE id = $1`, toggled)

	before := journals(t, pool, user)
	for _, tt := range []struct {
		name string
		user uuid.UUID
		id   uuid.UUID
		want error
	}{
		{"below zero", user, spent, ledger.ErrInsufficientFunds},
		{"twice", user, done, ledger.ErrAlreadyReversed},
		{"a reversal", user, mirror.Journal.ID, ledger.ErrNotReversible},
		{"opening balance", user, opening, ledger.ErrNotReversible},
		{"archived account", user, emptied.Journal.ID, ledger.ErrArchived},
		{"archived envelope", user, onArchivedEnv.Journal.ID, ledger.ErrArchived},
		{"wallet with pockets", user, onWallet, ledger.ErrAccountHasPockets},
		{"budgeted toggled since", user, beforeToggle, ledger.ErrNotReversible},
		{"foreign journal", other, spent, ledger.ErrJournalNotFound},
		{"unknown journal", user, uuid.New(), ledger.ErrJournalNotFound},
	} {
		t.Run(tt.name, func(t *testing.T) {
			if _, err := svc.Reverse(ctx, tt.user, noKey, tt.id); !errors.Is(err, tt.want) {
				t.Errorf("err = %v, want %v", err, tt.want)
			}
		})
	}
	if got := journals(t, pool, user); got != before {
		t.Errorf("journals = %d, want %d", got, before)
	}
	if d, err := svc.Get(ctx, user, spent); err != nil || d.ReversedAt != nil {
		t.Errorf("a failed reversal marked the original: %+v %v", d, err)
	}
}

func TestReverse_ConcurrentRequestsReverseOnce(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	res, err := svc.Income(ctx, user, noKey, entry(acc, 1_000))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Income(ctx, user, noKey, entry(acc, 9_000)); err != nil {
		t.Fatal(err)
	}

	var ok atomic.Int32
	var wg sync.WaitGroup
	for range 8 {
		wg.Add(1)
		go func() {
			defer wg.Done()
			_, err := svc.Reverse(ctx, user, noKey, res.Journal.ID)
			switch {
			case err == nil:
				ok.Add(1)
			case !errors.Is(err, ledger.ErrAlreadyReversed):
				t.Errorf("err = %v", err)
			}
		}()
	}
	wg.Wait()
	if ok.Load() != 1 || balance(t, pool, acc) != 9_000 {
		t.Errorf("reversals = %d, balance = %d", ok.Load(), balance(t, pool, acc))
	}
	wantClean(t, pool)
}

// amend is the body of an income or expense amendment.
func amend(account uuid.UUID, amount int64) ledger.AmendInput {
	return ledger.AmendInput{AccountID: &account, AmountMinor: amount, OccurredAt: now}
}

func TestAmend_ExpenseReplacesAmountAndEnvelope(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	food, fun := newEnvelope(t, pool, user), newEnvelope(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(acc, 100_000)); err != nil {
		t.Fatal(err)
	}
	spent, err := svc.Expense(ctx, user, noKey, withEnvelope(entry(acc, 15_000), food))
	if err != nil {
		t.Fatal(err)
	}

	in := amend(acc, 51_000)
	in.EnvelopeID, in.OccurredAt = &fun, now.AddDate(0, -1, 0)
	res, err := svc.Amend(ctx, user, noKey, spent.Journal.ID, in)
	if err != nil {
		t.Fatal(err)
	}
	want := []ledger.Posting{{AccountID: acc, EnvelopeID: &fun, AmountMinor: -51_000, Currency: "IDR"}}
	if res.Journal.Type != "EXPENSE" || !res.Journal.OccurredAt.Equal(in.OccurredAt) || !reflect.DeepEqual(res.Journal.Postings, want) {
		t.Errorf("journal = %+v", res.Journal)
	}
	if balance(t, pool, acc) != 49_000 || cell(t, pool, acc, food) != 0 || cell(t, pool, acc, fun) != -51_000 {
		t.Error("balances are not those of the corrected expense")
	}
	if len(res.Cells) != 2 || !reflect.DeepEqual(res.Warnings, []string{ledger.WarningCellOverspent}) {
		t.Errorf("result = %+v", res)
	}
	orig, err := svc.Get(ctx, user, spent.Journal.ID)
	if err != nil {
		t.Fatal(err)
	}
	fixed, err := svc.Get(ctx, user, res.Journal.ID)
	if err != nil {
		t.Fatal(err)
	}
	if orig.ReversedAt == nil || orig.ReversedBy == nil || orig.AmendedBy == nil || *orig.AmendedBy != fixed.ID {
		t.Errorf("original = %+v", orig)
	}
	if fixed.AmendsID == nil || *fixed.AmendsID != orig.ID {
		t.Errorf("amendment = %+v", fixed)
	}
	if _, err := svc.Amend(ctx, user, noKey, orig.ID, in); !errors.Is(err, ledger.ErrAlreadyReversed) {
		t.Errorf("second amend: %v, want ErrAlreadyReversed", err)
	}
	wantClean(t, pool)
}

// The account may dip below zero between the reversal and the replacement: only the end counts.
func TestAmend_JudgesTheNetBalance(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	in, err := svc.Income(ctx, user, noKey, entry(acc, 1_000))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Expense(ctx, user, noKey, entry(acc, 900)); err != nil {
		t.Fatal(err)
	}

	before := journals(t, pool, user)
	if _, err := svc.Amend(ctx, user, noKey, in.Journal.ID, amend(acc, 899)); !errors.Is(err, ledger.ErrInsufficientFunds) {
		t.Errorf("err = %v, want ErrInsufficientFunds", err)
	}
	if d, err := svc.Get(ctx, user, in.Journal.ID); err != nil || d.ReversedAt != nil || journals(t, pool, user) != before {
		t.Errorf("a failed amend wrote: %+v %v", d, err)
	}
	if _, err := svc.Amend(ctx, user, noKey, in.Journal.ID, amend(acc, 950)); err != nil {
		t.Fatal(err)
	}
	if balance(t, pool, acc) != 50 {
		t.Errorf("balance = %d, want 50", balance(t, pool, acc))
	}
	wantClean(t, pool)
}

func TestAmend_IncomeAndTransfersMoveToOtherAccounts(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	a, b, c := newAccount(t, pool, user, true), newAccount(t, pool, user, true), newAccount(t, pool, user, false)
	food, ff := newEnvelope(t, pool, user), freeFunds(t, pool, user)
	in, err := svc.Income(ctx, user, noKey, entry(a, 1_000))
	if err != nil {
		t.Fatal(err)
	}
	fixed, err := svc.Amend(ctx, user, noKey, in.Journal.ID, amend(b, 1_000))
	if err != nil {
		t.Fatal(err)
	}
	if len(fixed.Accounts) != 2 || balance(t, pool, a) != 0 || balance(t, pool, b) != 1_000 {
		t.Errorf("income not moved: %+v", fixed)
	}

	env, err := svc.EnvelopeTransfer(ctx, user, noKey, envTransfer(b, ff, food, 600))
	if err != nil {
		t.Fatal(err)
	}
	res, err := svc.Amend(ctx, user, noKey, env.Journal.ID,
		ledger.AmendInput{AccountID: &b, FromEnvelopeID: &ff, ToEnvelopeID: &food, AmountMinor: 250, OccurredAt: now})
	if err != nil {
		t.Fatal(err)
	}
	if res.Journal.Type != "ENVELOPE_TRANSFER" || cell(t, pool, b, food) != 250 || cell(t, pool, b, ff) != 750 {
		t.Errorf("envelope transfer = %+v", res)
	}

	moved, err := svc.AccountTransfer(ctx, user, noKey, acctTransfer(b, a, 100))
	if err != nil {
		t.Fatal(err)
	}
	res, err = svc.Amend(ctx, user, noKey, moved.Journal.ID,
		ledger.AmendInput{FromAccountID: &b, FromEnvelopeID: &food, ToAccountID: &c, AmountMinor: 200, OccurredAt: now})
	if err != nil {
		t.Fatal(err)
	}
	if res.Journal.Type != "ACCOUNT_TRANSFER" || len(res.Accounts) != 3 || balance(t, pool, a) != 0 || balance(t, pool, b) != 800 ||
		balance(t, pool, c) != 200 || cell(t, pool, b, food) != 50 || cell(t, pool, b, ff) != 750 {
		t.Errorf("account transfer = %+v", res)
	}
	wantClean(t, pool)
}

func TestAmend_Rejects(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user, other := newUser(t, pool, false), newUser(t, pool, false)
	acc, foreign := newAccount(t, pool, user, true), newAccount(t, pool, other, true)
	res, err := svc.Income(ctx, user, noKey, entry(acc, 1_000))
	if err != nil {
		t.Fatal(err)
	}
	income := res.Journal.ID
	adjusted := mustScan[uuid.UUID](t, pool,
		`INSERT INTO journal_entries (user_id, type, occurred_at) VALUES ($1, 'ADJUSTMENT', now()) RETURNING id`, user)
	ff := freeFunds(t, pool, user)

	before := journals(t, pool, user)
	for name, tt := range map[string]struct {
		user uuid.UUID
		id   uuid.UUID
		in   ledger.AmendInput
		want error
	}{
		"foreign journal": {other, income, amend(foreign, 1), ledger.ErrJournalNotFound},
		"foreign account": {user, income, amend(foreign, 1), ledger.ErrNotFound},
		"adjustment":      {user, adjusted, amend(acc, 1), ledger.ErrNotReversible},
	} {
		if _, err := svc.Amend(ctx, tt.user, noKey, tt.id, tt.in); !errors.Is(err, tt.want) {
			t.Errorf("%s: err = %v, want %v", name, err, tt.want)
		}
	}
	for name, tt := range map[string]struct {
		in   ledger.AmendInput
		want []auth.FieldError
	}{
		"no account": {ledger.AmendInput{AmountMinor: 1, OccurredAt: now}, []auth.FieldError{{Field: "accountId", Code: "REQUIRED"}}},
		"ids of another type": {
			ledger.AmendInput{AccountID: &acc, EnvelopeID: &ff, ToAccountID: &acc, AmountMinor: 1, OccurredAt: now},
			[]auth.FieldError{{Field: "envelopeId", Code: "NOT_ALLOWED"}, {Field: "toAccountId", Code: "NOT_ALLOWED"}},
		},
		"amount": {amend(acc, 0), []auth.FieldError{{Field: "amountMinor", Code: "INVALID"}}},
	} {
		_, err := svc.Amend(ctx, user, noKey, income, tt.in)
		var ve *auth.ValidationError
		if !errors.As(err, &ve) || !reflect.DeepEqual(ve.Fields, tt.want) {
			t.Errorf("%s: err = %v", name, err)
		}
	}
	if got := journals(t, pool, user); got != before {
		t.Errorf("journals = %d, want %d", got, before)
	}
}

// A replacement over the demo limit takes its reversal down with it (BR-41).
func TestAmend_DemoLimitCountsBothJournals(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, true)
	acc := newAccount(t, pool, user, true)
	res, err := svc.Income(ctx, user, noKey, entry(acc, 1_000))
	if err != nil {
		t.Fatal(err)
	}
	mustExec(t, pool, `INSERT INTO journal_entries (user_id, type, occurred_at)
		SELECT $1, 'ADJUSTMENT', now() FROM generate_series(1, $2)`, user, ledger.DemoJournalLimit-2)

	if _, err := svc.Amend(ctx, user, noKey, res.Journal.ID, amend(acc, 2_000)); !errors.Is(err, ledger.ErrLimitReached) {
		t.Errorf("err = %v, want ErrLimitReached", err)
	}
	if got := journals(t, pool, user); got != ledger.DemoJournalLimit-1 || balance(t, pool, acc) != 1_000 {
		t.Errorf("journals = %d, balance = %d", got, balance(t, pool, acc))
	}
}

func TestAdjust_PostsTheDifferenceToFreeFunds(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	food, ff := newEnvelope(t, pool, user), freeFunds(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(acc, 100_000)); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.EnvelopeTransfer(ctx, user, noKey, envTransfer(acc, ff, food, 90_000)); err != nil {
		t.Fatal(err)
	}

	res, err := svc.Adjust(ctx, user, noKey, acc, ledger.AdjustInput{BalanceMinor: 34_500})
	if err != nil {
		t.Fatal(err)
	}
	want := []ledger.Posting{{AccountID: acc, EnvelopeID: &ff, AmountMinor: -65_500, Currency: "IDR"}}
	if res.Journal.Type != "ADJUSTMENT" || !res.Journal.OccurredAt.Equal(now) || !reflect.DeepEqual(res.Journal.Postings, want) {
		t.Errorf("journal = %+v", res.Journal)
	}
	if balance(t, pool, acc) != 34_500 || cell(t, pool, acc, ff) != -55_500 || cell(t, pool, acc, food) != 90_000 ||
		!reflect.DeepEqual(res.Warnings, []string{ledger.WarningCellOverspent}) {
		t.Errorf("result = %+v", res)
	}
	if _, err := svc.Adjust(ctx, user, noKey, acc, ledger.AdjustInput{BalanceMinor: 0}); err != nil || balance(t, pool, acc) != 0 {
		t.Errorf("adjust to zero: %v", err)
	}
	wantClean(t, pool)
}

func TestAdjust_TrackingAccountHasNoCell(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, false)
	res, err := svc.Adjust(ctx, user, noKey, acc, ledger.AdjustInput{BalanceMinor: 500})
	if err != nil {
		t.Fatal(err)
	}
	if len(res.Cells) != 0 || res.Journal.Postings[0].EnvelopeID != nil || balance(t, pool, acc) != 500 {
		t.Errorf("result = %+v", res)
	}
	wantClean(t, pool)
}

func TestAdjust_Rejects(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user, other := newUser(t, pool, false), newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	long := strings.Repeat("a", 141)
	for name, tt := range map[string]struct {
		in   ledger.AdjustInput
		want auth.FieldError
	}{
		"no difference": {ledger.AdjustInput{}, auth.FieldError{Field: "balanceMinor", Code: "UNCHANGED"}},
		"negative":      {ledger.AdjustInput{BalanceMinor: -1}, auth.FieldError{Field: "balanceMinor", Code: "INVALID"}},
		"too large":     {ledger.AdjustInput{BalanceMinor: ledger.MaxAmountMinor + 1}, auth.FieldError{Field: "balanceMinor", Code: "INVALID"}},
		"long note":     {ledger.AdjustInput{BalanceMinor: 1, Note: &long}, auth.FieldError{Field: "note", Code: "TOO_LONG"}},
	} {
		_, err := svc.Adjust(ctx, user, noKey, acc, tt.in)
		var ve *auth.ValidationError
		if !errors.As(err, &ve) || !reflect.DeepEqual(ve.Fields, []auth.FieldError{tt.want}) {
			t.Errorf("%s: err = %v", name, err)
		}
	}
	if _, err := svc.Adjust(ctx, other, noKey, acc, ledger.AdjustInput{BalanceMinor: 1}); !errors.Is(err, ledger.ErrNotFound) {
		t.Errorf("foreign: err = %v, want ErrNotFound", err)
	}
	newPocket(t, pool, user, acc)
	if _, err := svc.Adjust(ctx, user, noKey, acc, ledger.AdjustInput{BalanceMinor: 1}); !errors.Is(err, ledger.ErrAccountHasPockets) {
		t.Errorf("pockets: err = %v, want ErrAccountHasPockets", err)
	}
	if got := journals(t, pool, user); got != 0 {
		t.Errorf("journals = %d, want 0", got)
	}
}

// The difference is taken under the account lock, so the same target is reached only once.
func TestAdjust_ConcurrentRequestsPostOnce(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)

	var ok atomic.Int32
	var wg sync.WaitGroup
	for range 8 {
		wg.Add(1)
		go func() {
			defer wg.Done()
			_, err := svc.Adjust(ctx, user, noKey, acc, ledger.AdjustInput{BalanceMinor: 700})
			var ve *auth.ValidationError
			switch {
			case err == nil:
				ok.Add(1)
			case !errors.As(err, &ve):
				t.Errorf("err = %v", err)
			}
		}()
	}
	wg.Wait()
	if ok.Load() != 1 || balance(t, pool, acc) != 700 {
		t.Errorf("adjustments = %d, balance = %d", ok.Load(), balance(t, pool, acc))
	}
	wantClean(t, pool)
}
