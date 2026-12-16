package ledger_test

import (
	"context"
	"errors"
	"reflect"
	"sync"
	"sync/atomic"
	"testing"

	"github.com/google/uuid"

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
		if _, err := svc.Get(ctx, ids[0], ids[1]); !errors.Is(err, ledger.ErrNotFound) {
			t.Errorf("%s: err = %v, want ErrNotFound", name, err)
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
		{"foreign journal", other, spent, ledger.ErrNotFound},
		{"unknown journal", user, uuid.New(), ledger.ErrNotFound},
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
