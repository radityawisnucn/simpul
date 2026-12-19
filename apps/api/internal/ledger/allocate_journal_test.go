package ledger_test

import (
	"context"
	"errors"
	"slices"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

func alloc(account uuid.UUID, lines ...ledger.AllocationLine) ledger.AllocateInput {
	return ledger.AllocateInput{AccountID: account, OccurredAt: now, Lines: lines}
}

// BR-04: one negative Free Funds posting for the total and one positive posting per line.
func TestAllocateJournal_PostsOneJournalAndReturnsIt(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 1_000_000)
	food, savings, ff := newEnvelope(t, pool, user), newEnvelope(t, pool, user), freeFunds(t, pool, user)

	d, err := svc.AllocateJournal(ctx, user, noKey, alloc(acc, line(food, 300_000), line(savings, 200_000)))
	if err != nil {
		t.Fatal(err)
	}
	if d.Type != "ALLOCATION" || !d.OccurredAt.Equal(now) || d.CreatedAt.IsZero() || len(d.Postings) != 3 {
		t.Fatalf("journal = %+v", d)
	}
	got := map[uuid.UUID]int64{}
	for _, p := range d.Postings {
		if p.AccountID != acc || p.Currency != "IDR" || p.EnvelopeID == nil {
			t.Errorf("posting = %+v", p)
			continue
		}
		got[*p.EnvelopeID] = p.AmountMinor
	}
	if got[ff] != -500_000 || got[food] != 300_000 || got[savings] != 200_000 {
		t.Errorf("postings = %v", got)
	}
	if cell(t, pool, acc, ff) != 500_000 || balance(t, pool, acc) != 1_000_000 {
		t.Errorf("free funds %d, balance %d", cell(t, pool, acc, ff), balance(t, pool, acc))
	}
	if read, err := svc.Get(ctx, user, d.ID); err != nil || read.ID != d.ID || len(read.Postings) != 3 {
		t.Errorf("Get = %+v %v", read, err)
	}
	wantClean(t, pool)
}

func TestAllocateJournal_OccurredAtDefaultsToNow(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 1_000)
	in := alloc(acc, line(newEnvelope(t, pool, user), 100))
	in.OccurredAt = time.Time{}
	d, err := svc.AllocateJournal(context.Background(), user, noKey, in)
	if err != nil || !d.OccurredAt.Equal(now) {
		t.Fatalf("occurredAt = %v, %v", d.OccurredAt, err)
	}
}

func TestAllocateJournal_AboveFreeFundsWritesNothing(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 1_000)
	food, ff := newEnvelope(t, pool, user), freeFunds(t, pool, user)
	// Money in a Budget is not Free Funds: spending the cell of food must not fund the allocation.
	if _, err := svc.AllocateJournal(context.Background(), user, noKey, alloc(acc, line(food, 600))); err != nil {
		t.Fatal(err)
	}
	before := journals(t, pool, user)
	_, err := svc.AllocateJournal(context.Background(), user, noKey, alloc(acc, line(food, 300), line(newEnvelope(t, pool, user), 101)))
	if !errors.Is(err, ledger.ErrInsufficientFunds) {
		t.Fatalf("err = %v, want ErrInsufficientFunds", err)
	}
	if journals(t, pool, user) != before || cell(t, pool, acc, ff) != 400 || cell(t, pool, acc, food) != 600 {
		t.Error("a refused allocation changed something")
	}
	// Exactly the Free Funds left is fine.
	if _, err := svc.AllocateJournal(context.Background(), user, noKey, alloc(acc, line(food, 400))); err != nil {
		t.Fatal(err)
	}
	wantClean(t, pool)
}

func TestAllocateJournal_Rejects(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user, other := newUser(t, pool, false), newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 1_000_000)
	food, ff := newEnvelope(t, pool, user), freeFunds(t, pool, user)
	archived := newEnvelope(t, pool, user)
	mustExec(t, pool, `UPDATE envelopes SET is_archived = true WHERE id = $1`, archived)
	tracking := newAccount(t, pool, user, false)
	wallet := newAccount(t, pool, user, true)
	newPocket(t, pool, user, wallet)
	foreignAcc, foreignEnv := newAccount(t, pool, other, true), newEnvelope(t, pool, other)
	archivedAcc := newAccount(t, pool, user, true)
	mustExec(t, pool, `UPDATE accounts SET is_archived = true WHERE id = $1`, archivedAcc)

	before := journals(t, pool, user)
	for name, tt := range map[string]struct {
		in   ledger.AllocateInput
		want error
	}{
		"foreign account":          {alloc(foreignAcc, line(food, 1)), ledger.ErrNotFound},
		"foreign envelope":         {alloc(acc, line(foreignEnv, 1)), ledger.ErrNotFound},
		"unknown envelope":         {alloc(acc, line(uuid.New(), 1)), ledger.ErrNotFound},
		"archived envelope":        {alloc(acc, line(archived, 1)), ledger.ErrArchived},
		"archived account":         {alloc(archivedAcc, line(food, 1)), ledger.ErrArchived},
		"tracking account":         {alloc(tracking, line(food, 1)), ledger.ErrEnvelopeNotAllowed},
		"wallet with pockets":      {alloc(wallet, line(food, 1)), ledger.ErrAccountHasPockets},
		"funds of an empty wallet": {alloc(newAccount(t, pool, user, true), line(food, 1)), ledger.ErrInsufficientFunds},
	} {
		if _, err := svc.AllocateJournal(ctx, user, noKey, tt.in); !errors.Is(err, tt.want) {
			t.Errorf("%s: err = %v, want %v", name, err, tt.want)
		}
	}

	many := make([]ledger.AllocationLine, 31)
	for i := range many {
		many[i] = line(food, 1)
	}
	future := alloc(acc, line(food, 1))
	future.OccurredAt = now.Add(time.Hour)
	for name, tt := range map[string]struct {
		in   ledger.AllocateInput
		want []auth.FieldError
	}{
		"no lines":       {alloc(acc), []auth.FieldError{{Field: "lines", Code: "INVALID"}}},
		"31 lines":       {alloc(acc, many...), []auth.FieldError{{Field: "lines", Code: "INVALID"}}},
		"zero amount":    {alloc(acc, line(food, 0)), []auth.FieldError{{Field: "lines[0].amountMinor", Code: "INVALID"}}},
		"huge amount":    {alloc(acc, line(food, ledger.MaxAmountMinor+1)), []auth.FieldError{{Field: "lines[0].amountMinor", Code: "INVALID"}}},
		"missing budget": {alloc(acc, line(uuid.Nil, 1)), []auth.FieldError{{Field: "lines[0].envelopeId", Code: "REQUIRED"}}},
		"free funds":     {alloc(acc, line(food, 1), line(ff, 1)), []auth.FieldError{{Field: "lines[1].envelopeId", Code: "NOT_ALLOWED"}}},
		"same budget":    {alloc(acc, line(food, 1), line(food, 2)), []auth.FieldError{{Field: "lines[1].envelopeId", Code: "DUPLICATE"}}},
		"future":         {future, []auth.FieldError{{Field: "occurredAt", Code: "INVALID"}}},
	} {
		_, err := svc.AllocateJournal(ctx, user, noKey, tt.in)
		var ve *auth.ValidationError
		if !errors.As(err, &ve) || !slices.Equal(ve.Fields, tt.want) {
			t.Errorf("%s: err = %v, want %v", name, err, tt.want)
		}
	}
	if journals(t, pool, user) != before {
		t.Errorf("journals = %d, want %d", journals(t, pool, user), before)
	}
}

func TestAllocateJournal_IdempotentReplay(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 1_000)
	food := newEnvelope(t, pool, user)
	h := func(v string) string {
		hash, err := idempotency.Hash("POST", "/allocations", v)
		if err != nil {
			t.Fatal(err)
		}
		return hash
	}
	key := idempotency.Key{ID: uuid.New(), Hash: h("a")}

	first, err := svc.AllocateJournal(ctx, user, key, alloc(acc, line(food, 100)))
	if err != nil {
		t.Fatal(err)
	}
	again, err := svc.AllocateJournal(ctx, user, key, alloc(acc, line(food, 100)))
	if err != nil || again.ID != first.ID || !again.OccurredAt.Equal(first.OccurredAt) || len(again.Postings) != 2 {
		t.Fatalf("replay = %+v %v", again, err)
	}
	if n := mustScan[int](t, pool, `SELECT count(*) FROM journal_entries WHERE user_id = $1 AND type = 'ALLOCATION'`, user); n != 1 || cell(t, pool, acc, food) != 100 {
		t.Errorf("%d allocations, food cell %d", n, cell(t, pool, acc, food))
	}
	_, err = svc.AllocateJournal(ctx, user, idempotency.Key{ID: key.ID, Hash: h("b")}, alloc(acc, line(food, 200)))
	if !errors.Is(err, idempotency.ErrReused) {
		t.Errorf("same key, other request: %v", err)
	}
}

// Review focus: two allocations at once never overdraw Free Funds.
func TestAllocateJournal_ConcurrentRequestsNeverOverdrawFreeFunds(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 1_000)
	food, ff := newEnvelope(t, pool, user), freeFunds(t, pool, user)

	var ok, refused atomic.Int32
	var wg sync.WaitGroup
	for range 20 {
		wg.Add(1)
		go func() {
			defer wg.Done()
			_, err := svc.AllocateJournal(ctx, user, noKey, alloc(acc, line(food, 100)))
			switch {
			case err == nil:
				ok.Add(1)
			case errors.Is(err, ledger.ErrInsufficientFunds):
				refused.Add(1)
			default:
				t.Errorf("err = %v", err)
			}
		}()
	}
	wg.Wait()
	if ok.Load() != 10 || refused.Load() != 10 || cell(t, pool, acc, ff) != 0 || cell(t, pool, acc, food) != 1_000 {
		t.Errorf("ok %d refused %d free funds %d food %d", ok.Load(), refused.Load(), cell(t, pool, acc, ff), cell(t, pool, acc, food))
	}
	wantClean(t, pool)
}

func TestAllocateJournal_VoidRestoresTheCells(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 1_000)
	food, ff := newEnvelope(t, pool, user), freeFunds(t, pool, user)
	d, err := svc.AllocateJournal(ctx, user, noKey, alloc(acc, line(food, 700)))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Reverse(ctx, user, noKey, d.ID); err != nil {
		t.Fatal(err)
	}
	if cell(t, pool, acc, ff) != 1_000 || cell(t, pool, acc, food) != 0 {
		t.Errorf("free funds %d, food %d", cell(t, pool, acc, ff), cell(t, pool, acc, food))
	}
	wantClean(t, pool)
}

// BR-07: an ALLOCATION is amended with the body of POST /allocations; Free Funds is judged on the net.
func TestAmend_Allocation(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := fundedAccount(t, svc, pool, user, 1_000)
	food, savings, ff := newEnvelope(t, pool, user), newEnvelope(t, pool, user), freeFunds(t, pool, user)
	orig, err := svc.AllocateJournal(ctx, user, noKey, alloc(acc, line(food, 900)))
	if err != nil {
		t.Fatal(err)
	}
	amendWith := func(lines ...ledger.AllocationLine) ledger.AmendInput {
		return ledger.AmendInput{AccountID: &acc, OccurredAt: now, Lines: lines, Note: nil}
	}

	// 1000 in total: the old 900 is given back first, so 1000 fits although only 100 is free now.
	res, err := svc.Amend(ctx, user, noKey, orig.ID, amendWith(line(food, 400), line(savings, 600)))
	if err != nil {
		t.Fatal(err)
	}
	if res.Journal.Type != "ALLOCATION" || len(res.Journal.Postings) != 3 {
		t.Fatalf("amended = %+v", res.Journal)
	}
	if cell(t, pool, acc, ff) != 0 || cell(t, pool, acc, food) != 400 || cell(t, pool, acc, savings) != 600 {
		t.Errorf("free funds %d food %d savings %d", cell(t, pool, acc, ff), cell(t, pool, acc, food), cell(t, pool, acc, savings))
	}
	d, err := svc.Get(ctx, user, res.Journal.ID)
	if err != nil || d.AmendsID == nil || *d.AmendsID != orig.ID {
		t.Errorf("amends = %+v %v", d.AmendsID, err)
	}

	// Above the net Free Funds: refused, the first amendment stays as it was.
	before := journals(t, pool, user)
	_, err = svc.Amend(ctx, user, noKey, res.Journal.ID, amendWith(line(food, 1_001)))
	if !errors.Is(err, ledger.ErrInsufficientFunds) {
		t.Fatalf("err = %v, want ErrInsufficientFunds", err)
	}
	if journals(t, pool, user) != before || cell(t, pool, acc, food) != 400 {
		t.Error("a refused amend changed something")
	}

	// The body has the allocation shape: lines are required, and an amount is not allowed.
	for name, tt := range map[string]struct {
		in   ledger.AmendInput
		want []auth.FieldError
	}{
		"no lines":   {amendWith(), []auth.FieldError{{Field: "lines", Code: "INVALID"}}},
		"an amount":  {ledger.AmendInput{AccountID: &acc, OccurredAt: now, AmountMinor: 5, Lines: []ledger.AllocationLine{line(food, 1)}}, []auth.FieldError{{Field: "amountMinor", Code: "NOT_ALLOWED"}}},
		"no account": {ledger.AmendInput{OccurredAt: now, Lines: []ledger.AllocationLine{line(food, 1)}}, []auth.FieldError{{Field: "accountId", Code: "REQUIRED"}}},
		"duplicate":  {amendWith(line(food, 1), line(food, 2)), []auth.FieldError{{Field: "lines[1].envelopeId", Code: "DUPLICATE"}}},
	} {
		_, err := svc.Amend(ctx, user, noKey, res.Journal.ID, tt.in)
		var ve *auth.ValidationError
		if !errors.As(err, &ve) || !slices.Equal(ve.Fields, tt.want) {
			t.Errorf("%s: err = %v, want %v", name, err, tt.want)
		}
	}
	// Lines on another type are not allowed.
	income, err := svc.Income(ctx, user, noKey, entry(acc, 10))
	if err != nil {
		t.Fatal(err)
	}
	in := amend(acc, 10)
	in.Lines = []ledger.AllocationLine{line(food, 1)}
	_, err = svc.Amend(ctx, user, noKey, income.Journal.ID, in)
	var ve *auth.ValidationError
	if !errors.As(err, &ve) || !slices.Equal(ve.Fields, []auth.FieldError{{Field: "lines", Code: "NOT_ALLOWED"}}) {
		t.Errorf("lines on income: %v", err)
	}
	wantClean(t, pool)
}
