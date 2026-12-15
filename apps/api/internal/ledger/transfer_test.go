package ledger_test

import (
	"context"
	"errors"
	"reflect"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func envTransfer(account, from, to uuid.UUID, amount int64) ledger.EnvelopeTransferInput {
	return ledger.EnvelopeTransferInput{AccountID: account, FromEnvelopeID: from, ToEnvelopeID: to, AmountMinor: amount, OccurredAt: now}
}

func TestEnvelopeTransfer_MovesBetweenCellsAndKeepsTheBalance(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	food, ff := newEnvelope(t, pool, user), freeFunds(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(acc, 600_000)); err != nil {
		t.Fatal(err)
	}

	res, err := svc.EnvelopeTransfer(ctx, user, noKey, envTransfer(acc, ff, food, 200_000))
	if err != nil {
		t.Fatal(err)
	}

	if res.Journal.Type != "ENVELOPE_TRANSFER" {
		t.Errorf("type = %s", res.Journal.Type)
	}
	wantPostings := []ledger.Posting{
		{AccountID: acc, EnvelopeID: &ff, AmountMinor: -200_000, Currency: "IDR"},
		{AccountID: acc, EnvelopeID: &food, AmountMinor: 200_000, Currency: "IDR"},
	}
	if !reflect.DeepEqual(res.Journal.Postings, wantPostings) {
		t.Errorf("postings = %+v, want %+v", res.Journal.Postings, wantPostings)
	}
	if !reflect.DeepEqual(res.Accounts, []ledger.AccountBalance{{ID: acc, BalanceMinor: 600_000}}) {
		t.Errorf("accounts = %+v", res.Accounts)
	}
	if len(res.Cells) != 2 || res.Cells[0].EnvelopeID != ff || res.Cells[0].BalanceMinor != 400_000 ||
		res.Cells[1].EnvelopeID != food || res.Cells[1].BalanceMinor != 200_000 {
		t.Errorf("cells = %+v", res.Cells)
	}
	if len(res.Warnings) != 0 || res.Warnings == nil {
		t.Errorf("warnings = %#v, want an empty list", res.Warnings)
	}
	if cell(t, pool, acc, ff) != 400_000 || cell(t, pool, acc, food) != 200_000 || balance(t, pool, acc) != 600_000 {
		t.Error("database does not match the result")
	}
	wantClean(t, pool)
}

func TestEnvelopeTransfer_OverdrawnSourceCellWarns(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	food, savings := newEnvelope(t, pool, user), newEnvelope(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(acc, 100_000)); err != nil {
		t.Fatal(err)
	}

	res, err := svc.EnvelopeTransfer(ctx, user, noKey, envTransfer(acc, food, savings, 150_000))
	if err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(res.Warnings, []string{ledger.WarningCellOverspent}) {
		t.Errorf("warnings = %v", res.Warnings)
	}
	if cell(t, pool, acc, food) != -150_000 || balance(t, pool, acc) != 100_000 {
		t.Error("cell or balance wrong")
	}
	wantClean(t, pool)
}

func TestEnvelopeTransfer_Rejects(t *testing.T) {
	svc, pool := setup(t)
	user, other := newUser(t, pool, false), newUser(t, pool, false)
	acc, tracking := newAccount(t, pool, user, true), newAccount(t, pool, user, false)
	wallet := newAccount(t, pool, user, true)
	newPocket(t, pool, user, wallet)
	food, archived, foreign := newEnvelope(t, pool, user), newEnvelope(t, pool, user), newEnvelope(t, pool, other)
	mustExec(t, pool, `UPDATE envelopes SET is_archived = true WHERE id = $1`, archived)

	tests := []struct {
		name string
		in   ledger.EnvelopeTransferInput
		want error
	}{
		{"same envelope", envTransfer(acc, food, food, 1_000), ledger.ErrSameSourceAndTarget},
		{"tracking account", envTransfer(tracking, food, archived, 1_000), ledger.ErrEnvelopeNotAllowed},
		{"archived target", envTransfer(acc, food, archived, 1_000), ledger.ErrArchived},
		{"foreign envelope", envTransfer(acc, food, foreign, 1_000), ledger.ErrNotFound},
		{"wallet with pockets", envTransfer(wallet, food, freeFunds(t, pool, user), 1_000), ledger.ErrAccountHasPockets},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			if _, err := svc.EnvelopeTransfer(context.Background(), user, noKey, tt.in); !errors.Is(err, tt.want) {
				t.Errorf("err = %v, want %v", err, tt.want)
			}
		})
	}
	t.Run("zero amount", func(t *testing.T) {
		_, err := svc.EnvelopeTransfer(context.Background(), user, noKey, envTransfer(acc, food, freeFunds(t, pool, user), 0))
		var ve *auth.ValidationError
		if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0] != (auth.FieldError{Field: "amountMinor", Code: "INVALID"}) {
			t.Errorf("err = %v", err)
		}
	})
	if n := journals(t, pool, user); n != 0 {
		t.Errorf("journals = %d, want 0", n)
	}
	wantClean(t, pool)
}

func acctTransfer(from, to uuid.UUID, amount int64) ledger.AccountTransferInput {
	return ledger.AccountTransferInput{FromAccountID: from, ToAccountID: to, AmountMinor: amount, OccurredAt: now}
}

func TestAccountTransfer_KeepsTheEnvelope(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	jago, bca := newAccount(t, pool, user, true), newAccount(t, pool, user, true)
	food, ff := newEnvelope(t, pool, user), freeFunds(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(jago, 600_000)); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.EnvelopeTransfer(ctx, user, noKey, envTransfer(jago, ff, food, 600_000)); err != nil {
		t.Fatal(err)
	}

	in := acctTransfer(jago, bca, 200_000)
	in.FromEnvelopeID = &food
	res, err := svc.AccountTransfer(ctx, user, noKey, in)
	if err != nil {
		t.Fatal(err)
	}

	if res.Journal.Type != "ACCOUNT_TRANSFER" || len(res.Journal.Postings) != 2 ||
		res.Journal.Postings[0].AmountMinor+res.Journal.Postings[1].AmountMinor != 0 {
		t.Errorf("journal = %+v", res.Journal)
	}
	if cell(t, pool, jago, food) != 400_000 || cell(t, pool, bca, food) != 200_000 ||
		cell(t, pool, jago, food)+cell(t, pool, bca, food) != 600_000 {
		t.Error("Food cells wrong")
	}
	if balance(t, pool, jago) != 400_000 || balance(t, pool, bca) != 200_000 {
		t.Error("balances wrong")
	}
	if len(res.Accounts) != 2 || res.Accounts[0].ID.String() > res.Accounts[1].ID.String() {
		t.Errorf("accounts = %+v, want ascending id", res.Accounts)
	}
	for _, a := range res.Accounts {
		if want := balance(t, pool, a.ID); a.BalanceMinor != want {
			t.Errorf("account %s = %d, want %d", a.ID, a.BalanceMinor, want)
		}
	}
	if len(res.Cells) != 2 || res.Cells[0].AccountID != jago || res.Cells[0].BalanceMinor != 400_000 ||
		res.Cells[1].AccountID != bca || res.Cells[1].EnvelopeID != food || res.Cells[1].BalanceMinor != 200_000 {
		t.Errorf("cells = %+v", res.Cells)
	}
	wantClean(t, pool)
}

func TestAccountTransfer_TargetEnvelopeDefaults(t *testing.T) {
	ctx := context.Background()
	tests := []struct {
		name                    string
		fromBudgeted, toBudget  bool
		wantSourceFF, wantToEnv bool // source cell is Free Funds; target posting has an envelope (Free Funds)
	}{
		{"tracking to budgeted lands in Free Funds", false, true, false, true},
		{"budgeted to tracking has no target envelope", true, false, true, false},
		{"budgeted without source envelope takes Free Funds", true, true, true, true},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			svc, pool := setup(t)
			user := newUser(t, pool, false)
			from, to := newAccount(t, pool, user, tt.fromBudgeted), newAccount(t, pool, user, tt.toBudget)
			ff := freeFunds(t, pool, user)
			if _, err := svc.Income(ctx, user, noKey, entry(from, 100_000)); err != nil {
				t.Fatal(err)
			}

			res, err := svc.AccountTransfer(ctx, user, noKey, acctTransfer(from, to, 30_000))
			if err != nil {
				t.Fatal(err)
			}

			p := res.Journal.Postings
			if tt.wantSourceFF != (p[0].EnvelopeID != nil && *p[0].EnvelopeID == ff) {
				t.Errorf("source posting envelope = %v", p[0].EnvelopeID)
			}
			if tt.wantToEnv != (p[1].EnvelopeID != nil && *p[1].EnvelopeID == ff) {
				t.Errorf("target posting envelope = %v", p[1].EnvelopeID)
			}
			if balance(t, pool, from) != 70_000 || balance(t, pool, to) != 30_000 {
				t.Error("balances wrong")
			}
			wantClean(t, pool)
		})
	}
}

func TestAccountTransfer_Rejects(t *testing.T) {
	svc, pool := setup(t)
	user, other := newUser(t, pool, false), newUser(t, pool, false)
	src, dst, tracking := newAccount(t, pool, user, true), newAccount(t, pool, user, true), newAccount(t, pool, user, false)
	usd := mustScan[uuid.UUID](t, pool, `INSERT INTO accounts (user_id, name, type, institution_name, currency, is_budgeted)
		VALUES ($1, 'usd', 'BANK', 'BCA', 'USD', false) RETURNING id`, user)
	archived := newAccount(t, pool, user, true)
	mustExec(t, pool, `UPDATE accounts SET is_archived = true WHERE id = $1`, archived)
	wallet := newAccount(t, pool, user, true)
	newPocket(t, pool, user, wallet)
	foreign := newAccount(t, pool, other, true)
	food := newEnvelope(t, pool, user)
	if _, err := svc.Income(context.Background(), user, noKey, entry(src, 100_000)); err != nil {
		t.Fatal(err)
	}
	toTracking := acctTransfer(src, tracking, 1_000)
	toTracking.ToEnvelopeID = &food

	tests := []struct {
		name string
		in   ledger.AccountTransferInput
		want error
	}{
		{"same account", acctTransfer(src, src, 1_000), ledger.ErrSameSourceAndTarget},
		{"currency mismatch", acctTransfer(src, usd, 1_000), ledger.ErrCurrencyMismatch},
		{"above source balance", acctTransfer(src, dst, 100_001), ledger.ErrInsufficientFunds},
		{"envelope on tracking target", toTracking, ledger.ErrEnvelopeNotAllowed},
		{"archived target", acctTransfer(src, archived, 1_000), ledger.ErrArchived},
		{"wallet with pockets as source", acctTransfer(wallet, dst, 1_000), ledger.ErrAccountHasPockets},
		{"wallet with pockets as target", acctTransfer(src, wallet, 1_000), ledger.ErrAccountHasPockets},
		{"foreign account", acctTransfer(src, foreign, 1_000), ledger.ErrNotFound},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			if _, err := svc.AccountTransfer(context.Background(), user, noKey, tt.in); !errors.Is(err, tt.want) {
				t.Errorf("err = %v, want %v", err, tt.want)
			}
			if balance(t, pool, src) != 100_000 || balance(t, pool, dst) != 0 || balance(t, pool, tracking) != 0 {
				t.Error("balances moved")
			}
			if n := journals(t, pool, user); n != 1 {
				t.Errorf("journals = %d, want 1 (the income)", n)
			}
		})
	}
	wantClean(t, pool)
}

func TestAccountTransfer_PocketToPocket(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	wallet := newAccount(t, pool, user, true)
	a, b := newPocket(t, pool, user, wallet), newPocket(t, pool, user, wallet)
	if _, err := svc.Income(ctx, user, noKey, entry(a, 80_000)); err != nil {
		t.Fatal(err)
	}

	if _, err := svc.AccountTransfer(ctx, user, noKey, acctTransfer(a, b, 50_000)); err != nil {
		t.Fatal(err)
	}

	if balance(t, pool, a) != 30_000 || balance(t, pool, b) != 50_000 {
		t.Error("balances wrong")
	}
	wantClean(t, pool)
}

func TestAccountTransfer_OverdrawnSourceCellWarns(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	jago, bca := newAccount(t, pool, user, true), newAccount(t, pool, user, true)
	food := newEnvelope(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(jago, 100_000)); err != nil {
		t.Fatal(err)
	}

	in := acctTransfer(jago, bca, 50_000)
	in.FromEnvelopeID = &food
	res, err := svc.AccountTransfer(ctx, user, noKey, in)
	if err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(res.Warnings, []string{ledger.WarningCellOverspent}) {
		t.Errorf("warnings = %v", res.Warnings)
	}
	if cell(t, pool, jago, food) != -50_000 || balance(t, pool, jago) != 50_000 || cell(t, pool, bca, food) != 50_000 {
		t.Error("cell or balance wrong")
	}
	wantClean(t, pool)
}

// TC-API-040: transfers that cross each other lock accounts in ascending id order and never deadlock.
func TestAccountTransfer_CrossedTransfersNeitherDeadlockNorLeak(t *testing.T) {
	svc, pool := setup(t)
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()
	user := newUser(t, pool, false)
	accts := []uuid.UUID{newAccount(t, pool, user, true), newAccount(t, pool, user, true), newAccount(t, pool, user, true)}
	for _, a := range accts {
		if _, err := svc.Income(ctx, user, noKey, entry(a, 1_000_000)); err != nil {
			t.Fatal(err)
		}
	}
	ring := [][2]int{{0, 1}, {1, 0}, {1, 2}, {2, 1}, {2, 0}, {0, 2}}

	var ok atomic.Int64
	var wg sync.WaitGroup
	for i := range 100 {
		wg.Go(func() {
			p := ring[i%len(ring)]
			amount := int64(10_000 + (i*3_900)%390_001)
			_, err := svc.AccountTransfer(ctx, user, noKey, acctTransfer(accts[p[0]], accts[p[1]], amount))
			switch {
			case err == nil:
				ok.Add(1)
			case !errors.Is(err, ledger.ErrInsufficientFunds):
				t.Error(err)
			}
		})
	}
	wg.Wait()

	if ok.Load() == 0 {
		t.Error("no transfer succeeded")
	}
	var sum int64
	for _, a := range accts {
		b := balance(t, pool, a)
		if b < 0 {
			t.Errorf("account %s balance = %d", a, b)
		}
		sum += b
	}
	if sum != 3_000_000 {
		t.Errorf("sum of balances = %d, want 3000000", sum)
	}
	wantClean(t, pool)
}

// A replay answers from the stored key even when occurredAt has since left the BR-05 window.
func TestEnvelopeTransfer_ReplayIgnoresTheMovedWindow(t *testing.T) {
	pool := testdb.New(t)
	clock := now
	svc := ledger.NewService(pool, func() time.Time { return clock })
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	food, ff := newEnvelope(t, pool, user), freeFunds(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(acc, 50_000)); err != nil {
		t.Fatal(err)
	}
	hash, err := idempotency.Hash("POST", "/transfers/envelope", "replay")
	if err != nil {
		t.Fatal(err)
	}
	key := idempotency.Key{ID: uuid.New(), Hash: hash}
	in := envTransfer(acc, ff, food, 7_000)
	in.OccurredAt = now.Add(4 * time.Minute)

	first, err := svc.EnvelopeTransfer(ctx, user, key, in)
	if err != nil {
		t.Fatal(err)
	}
	clock = now.Add(-6 * time.Minute)
	again, err := svc.EnvelopeTransfer(ctx, user, key, in)
	if err != nil || !reflect.DeepEqual(first, again) {
		t.Fatalf("replay = %+v err = %v, want %+v", again, err, first)
	}
	if journals(t, pool, user) != 2 {
		t.Error("the replay posted again")
	}
}

// A replay answers from the stored key even when occurredAt has since left the BR-05 window.
func TestAccountTransfer_ReplayIgnoresTheMovedWindow(t *testing.T) {
	pool := testdb.New(t)
	clock := now
	svc := ledger.NewService(pool, func() time.Time { return clock })
	ctx := context.Background()
	user := newUser(t, pool, false)
	from, to := newAccount(t, pool, user, true), newAccount(t, pool, user, true)
	if _, err := svc.Income(ctx, user, noKey, entry(from, 50_000)); err != nil {
		t.Fatal(err)
	}
	hash, err := idempotency.Hash("POST", "/transfers/account", "replay")
	if err != nil {
		t.Fatal(err)
	}
	key := idempotency.Key{ID: uuid.New(), Hash: hash}
	in := acctTransfer(from, to, 7_000)
	in.OccurredAt = now.Add(4 * time.Minute)

	first, err := svc.AccountTransfer(ctx, user, key, in)
	if err != nil {
		t.Fatal(err)
	}
	clock = now.Add(-6 * time.Minute)
	again, err := svc.AccountTransfer(ctx, user, key, in)
	if err != nil || !reflect.DeepEqual(first, again) {
		t.Fatalf("replay = %+v err = %v, want %+v", again, err, first)
	}
	if journals(t, pool, user) != 2 {
		t.Error("the replay posted again")
	}
}
