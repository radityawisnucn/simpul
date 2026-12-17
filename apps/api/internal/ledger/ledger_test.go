package ledger_test

import (
	"context"
	"errors"
	"math/rand/v2"
	"reflect"
	"slices"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

var now = time.Date(2026, 12, 15, 10, 0, 0, 0, time.UTC)

func setup(t *testing.T) (*ledger.Service, *pgxpool.Pool) {
	t.Helper()
	pool := testdb.New(t)
	return ledger.NewService(pool, func() time.Time { return now }), pool
}

func mustExec(t *testing.T, pool *pgxpool.Pool, sql string, args ...any) {
	t.Helper()
	if _, err := pool.Exec(context.Background(), sql, args...); err != nil {
		t.Fatalf("%s: %v", sql, err)
	}
}

func mustScan[T any](t *testing.T, pool *pgxpool.Pool, sql string, args ...any) T {
	t.Helper()
	var v T
	if err := pool.QueryRow(context.Background(), sql, args...).Scan(&v); err != nil {
		t.Fatalf("%s: %v", sql, err)
	}
	return v
}

func newUser(t *testing.T, pool *pgxpool.Pool, demo bool) uuid.UUID {
	t.Helper()
	if demo {
		return mustScan[uuid.UUID](t, pool, `INSERT INTO users (display_name, role, is_demo, demo_expires_at, is_onboarded, income_frequency)
			VALUES ('Demo', 'DEMO', true, now() + interval '1 hour', true, 'DAILY') RETURNING id`)
	}
	return mustScan[uuid.UUID](t, pool, `INSERT INTO users (email, password_hash, display_name, is_onboarded, income_frequency)
		VALUES ($1, 'x', 'User', true, 'DAILY') RETURNING id`, uuid.NewString()+"@example.com")
}

func newAccount(t *testing.T, pool *pgxpool.Pool, user uuid.UUID, budgeted bool) uuid.UUID {
	t.Helper()
	return mustScan[uuid.UUID](t, pool, `INSERT INTO accounts (user_id, name, type, institution_name, currency, is_budgeted)
		VALUES ($1, $2, 'BANK', 'BCA', 'IDR', $3) RETURNING id`, user, uuid.NewString(), budgeted)
}

func newPocket(t *testing.T, pool *pgxpool.Pool, user, wallet uuid.UUID) uuid.UUID {
	t.Helper()
	return mustScan[uuid.UUID](t, pool, `INSERT INTO accounts (user_id, parent_account_id, name, type, institution_name, currency, is_budgeted)
		VALUES ($1, $2, $3, 'BANK', 'BCA', 'IDR', true) RETURNING id`, user, wallet, uuid.NewString())
}

func newEnvelope(t *testing.T, pool *pgxpool.Pool, user uuid.UUID) uuid.UUID {
	t.Helper()
	return mustScan[uuid.UUID](t, pool, `INSERT INTO envelopes (user_id, name, kind) VALUES ($1, $2, 'NEEDS') RETURNING id`, user, uuid.NewString())
}

func freeFunds(t *testing.T, pool *pgxpool.Pool, user uuid.UUID) uuid.UUID {
	t.Helper()
	return mustScan[uuid.UUID](t, pool, `SELECT id FROM envelopes WHERE user_id = $1 AND is_system`, user)
}

func balance(t *testing.T, pool *pgxpool.Pool, account uuid.UUID) int64 {
	t.Helper()
	return mustScan[int64](t, pool, `SELECT balance_minor FROM accounts WHERE id = $1`, account)
}

// cell is 0 when the cell does not exist yet.
func cell(t *testing.T, pool *pgxpool.Pool, account, envelope uuid.UUID) int64 {
	t.Helper()
	return mustScan[int64](t, pool,
		`SELECT COALESCE(sum(balance_minor), 0)::bigint FROM account_envelope_balances WHERE account_id = $1 AND envelope_id = $2`, account, envelope)
}

func journals(t *testing.T, pool *pgxpool.Pool, user uuid.UUID) int {
	t.Helper()
	return mustScan[int](t, pool, `SELECT count(*) FROM journal_entries WHERE user_id = $1`, user)
}

func wantClean(t *testing.T, pool *pgxpool.Pool) {
	t.Helper()
	got, err := ledger.Reconcile(context.Background(), pool)
	if err != nil {
		t.Fatal(err)
	}
	if len(got) != 0 {
		t.Fatalf("reconciliation found %v", got)
	}
}

func entry(account uuid.UUID, amount int64) ledger.EntryInput {
	return ledger.EntryInput{AccountID: account, AmountMinor: amount, OccurredAt: now}
}

func withEnvelope(in ledger.EntryInput, envelope uuid.UUID) ledger.EntryInput {
	in.EnvelopeID = &envelope
	return in
}

var noKey = idempotency.Key{}

func TestIncome_BudgetedAccountGoesToFreeFunds(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	ff := freeFunds(t, pool, user)

	in := entry(acc, 100_000)
	in.Note = ptr(" gaji ")
	res, err := svc.Income(context.Background(), user, noKey, in)
	if err != nil {
		t.Fatal(err)
	}

	if res.Journal.Type != "INCOME" || res.Journal.Note == nil || *res.Journal.Note != "gaji" || !res.Journal.OccurredAt.Equal(now) {
		t.Errorf("journal = %+v", res.Journal)
	}
	want := ledger.Posting{AccountID: acc, EnvelopeID: &ff, AmountMinor: 100_000, Currency: "IDR"}
	if len(res.Journal.Postings) != 1 || !reflect.DeepEqual(res.Journal.Postings[0], want) {
		t.Errorf("postings = %+v, want [%+v]", res.Journal.Postings, want)
	}
	if res.Account.BalanceMinor != 100_000 || res.Cell == nil || res.Cell.EnvelopeID != ff || res.Cell.BalanceMinor != 100_000 {
		t.Errorf("balances = %+v %+v", res.Account, res.Cell)
	}
	if len(res.Warnings) != 0 || res.Warnings == nil {
		t.Errorf("warnings = %#v, want an empty list", res.Warnings)
	}
	if balance(t, pool, acc) != 100_000 || cell(t, pool, acc, ff) != 100_000 {
		t.Error("database does not match the result")
	}
	wantClean(t, pool)
}

func TestIncome_TrackingAccountHasNoCell(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, false)

	res, err := svc.Income(context.Background(), user, noKey, entry(acc, 5_000))
	if err != nil {
		t.Fatal(err)
	}
	if res.Cell != nil || res.Journal.Postings[0].EnvelopeID != nil || res.Account.BalanceMinor != 5_000 {
		t.Errorf("result = %+v", res)
	}
	wantClean(t, pool)
}

// TC-API-013: an expense above the cell but within the account makes the cell negative and warns.
func TestExpense_AboveTheCellWarnsOverspent(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	food, ff := newEnvelope(t, pool, user), freeFunds(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(acc, 100_000)); err != nil {
		t.Fatal(err)
	}

	res, err := svc.Expense(ctx, user, noKey, withEnvelope(entry(acc, 30_000), food))
	if err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(res.Warnings, []string{ledger.WarningCellOverspent}) {
		t.Errorf("warnings = %v", res.Warnings)
	}
	if res.Journal.Type != "EXPENSE" || res.Journal.Postings[0].AmountMinor != -30_000 {
		t.Errorf("journal = %+v", res.Journal)
	}
	if res.Account.BalanceMinor != 70_000 || res.Cell.BalanceMinor != -30_000 {
		t.Errorf("balances = %+v %+v", res.Account, res.Cell)
	}
	if cell(t, pool, acc, food) != -30_000 || cell(t, pool, acc, ff) != 100_000 {
		t.Error("cells in the database do not match")
	}
	wantClean(t, pool)
}

func TestExpense_WithoutEnvelopeTakesFreeFunds(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	ff := freeFunds(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(acc, 100_000)); err != nil {
		t.Fatal(err)
	}

	res, err := svc.Expense(ctx, user, noKey, entry(acc, 40_000))
	if err != nil {
		t.Fatal(err)
	}
	if len(res.Warnings) != 0 || res.Cell.EnvelopeID != ff || cell(t, pool, acc, ff) != 60_000 {
		t.Errorf("result = %+v", res)
	}
	wantClean(t, pool)
}

// TC-API-012: BR-03, an expense above the account balance changes nothing.
func TestExpense_AboveTheAccountBalanceChangesNothing(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	if _, err := svc.Income(ctx, user, noKey, entry(acc, 10_000)); err != nil {
		t.Fatal(err)
	}

	_, err := svc.Expense(ctx, user, noKey, entry(acc, 10_001))
	if !errors.Is(err, ledger.ErrInsufficientFunds) {
		t.Fatalf("err = %v, want ErrInsufficientFunds", err)
	}
	if balance(t, pool, acc) != 10_000 || journals(t, pool, user) != 1 ||
		mustScan[int](t, pool, `SELECT count(*) FROM postings WHERE user_id = $1`, user) != 1 {
		t.Error("a rejected expense left something behind")
	}
	if _, err := svc.Expense(ctx, user, noKey, entry(acc, 10_000)); err != nil {
		t.Fatalf("spending exactly the balance must work: %v", err)
	}
	wantClean(t, pool)
}

// TC-API-014, INV-5.
func TestExpense_EnvelopeOnTrackingAccountIsRejected(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, false)
	env := newEnvelope(t, pool, user)

	_, err := svc.Expense(context.Background(), user, noKey, withEnvelope(entry(acc, 1_000), env))
	if !errors.Is(err, ledger.ErrEnvelopeNotAllowed) {
		t.Fatalf("err = %v, want ErrEnvelopeNotAllowed", err)
	}
}

func TestEntry_RejectsWhatCannotTakePostings(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user, other := newUser(t, pool, false), newUser(t, pool, false)
	acc, foreign := newAccount(t, pool, user, true), newAccount(t, pool, other, true)
	archivedAcc := newAccount(t, pool, user, true)
	wallet := newAccount(t, pool, user, true)
	pocket := newPocket(t, pool, user, wallet)
	archivedEnv, foreignEnv := newEnvelope(t, pool, user), newEnvelope(t, pool, other)
	mustExec(t, pool, `UPDATE accounts SET is_archived = true WHERE id = $1`, archivedAcc)
	mustExec(t, pool, `UPDATE envelopes SET is_archived = true WHERE id = $1`, archivedEnv)

	tests := []struct {
		name string
		in   ledger.EntryInput
		want error
	}{
		{"foreign account", entry(foreign, 1_000), ledger.ErrNotFound},
		{"unknown account", entry(uuid.New(), 1_000), ledger.ErrNotFound},
		{"foreign envelope", withEnvelope(entry(acc, 1_000), foreignEnv), ledger.ErrNotFound},
		{"archived account", entry(archivedAcc, 1_000), ledger.ErrArchived},
		{"archived envelope", withEnvelope(entry(acc, 1_000), archivedEnv), ledger.ErrArchived},
		{"wallet that has pockets (INV-9)", entry(wallet, 1_000), ledger.ErrAccountHasPockets},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			if _, err := svc.Expense(ctx, user, noKey, tt.in); !errors.Is(err, tt.want) {
				t.Errorf("Expense err = %v, want %v", err, tt.want)
			}
			if tt.in.EnvelopeID == nil {
				if _, err := svc.Income(ctx, user, noKey, tt.in); !errors.Is(err, tt.want) {
					t.Errorf("Income err = %v, want %v", err, tt.want)
				}
			}
		})
	}
	if _, err := svc.Income(ctx, user, noKey, entry(pocket, 1_000)); err != nil {
		t.Fatalf("a Pocket takes postings: %v", err)
	}
	if n := journals(t, pool, user); n != 1 {
		t.Errorf("journals = %d, want only the Pocket income", n)
	}
	wantClean(t, pool)
}

// Archived Pockets do not count (BR-48, INV-9): a Wallet whose Pockets are all archived is a leaf again.
func TestEntry_WalletWithOnlyArchivedPocketsTakesPostings(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	wallet := newAccount(t, pool, user, true)
	pocket := newPocket(t, pool, user, wallet)
	mustExec(t, pool, `UPDATE accounts SET is_archived = true WHERE id = $1`, pocket)

	if _, err := svc.Income(ctx, user, noKey, entry(wallet, 5_000)); err != nil {
		t.Fatalf("income: %v", err)
	}
	if _, err := svc.Expense(ctx, user, noKey, entry(wallet, 1_000)); err != nil {
		t.Fatalf("expense: %v", err)
	}
	if got := balance(t, pool, wallet); got != 4_000 {
		t.Errorf("wallet balance = %d, want 4000", got)
	}
	wantClean(t, pool)
}

func TestEntry_ValidatesTheRequest(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	env := newEnvelope(t, pool, user)

	at := func(f func(*ledger.EntryInput)) ledger.EntryInput {
		in := entry(acc, 1_000)
		f(&in)
		return in
	}
	tests := []struct {
		name         string
		in           ledger.EntryInput
		income       bool
		field, code  string
		wantNoReject bool
	}{
		{"zero amount", at(func(in *ledger.EntryInput) { in.AmountMinor = 0 }), false, "amountMinor", "INVALID", false},
		{"negative amount", at(func(in *ledger.EntryInput) { in.AmountMinor = -5 }), false, "amountMinor", "INVALID", false},
		{"amount above the cap", at(func(in *ledger.EntryInput) { in.AmountMinor = ledger.MaxAmountMinor + 1 }), false, "amountMinor", "INVALID", false},
		{"older than five years", at(func(in *ledger.EntryInput) { in.OccurredAt = now.AddDate(-5, 0, -1) }), false, "occurredAt", "INVALID", false},
		{"more than five minutes ahead", at(func(in *ledger.EntryInput) { in.OccurredAt = now.Add(6 * time.Minute) }), false, "occurredAt", "INVALID", false},
		{"missing date", at(func(in *ledger.EntryInput) { in.OccurredAt = time.Time{} }), false, "occurredAt", "INVALID", false},
		{"note over 140", at(func(in *ledger.EntryInput) { in.Note = ptr(strings.Repeat("é", 141)) }), false, "note", "TOO_LONG", false},
		{"income names an envelope", withEnvelope(entry(acc, 1_000), env), true, "envelopeId", "NOT_ALLOWED", false},
		{"cap and five minutes ahead are fine", at(func(in *ledger.EntryInput) {
			in.AmountMinor = ledger.MaxAmountMinor
			in.OccurredAt = now.Add(5 * time.Minute)
		}), true, "", "", true},
		{"exactly five years back is fine", at(func(in *ledger.EntryInput) { in.OccurredAt = now.AddDate(-5, 0, 0) }), true, "", "", true},
		{"140 characters are fine", at(func(in *ledger.EntryInput) { in.Note = ptr(strings.Repeat("é", 140)) }), true, "", "", true},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			var err error
			if tt.income {
				_, err = svc.Income(context.Background(), user, noKey, tt.in)
			} else {
				_, err = svc.Expense(context.Background(), user, noKey, tt.in)
			}
			if tt.wantNoReject {
				if err != nil {
					t.Fatalf("err = %v", err)
				}
				return
			}
			var ve *auth.ValidationError
			if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0] != (auth.FieldError{Field: tt.field, Code: tt.code}) {
				t.Fatalf("err = %v, want field error %s/%s", err, tt.field, tt.code)
			}
		})
	}
}

func TestEntry_WhitespaceNoteIsNull(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, false)
	in := entry(acc, 1_000)
	in.Note = ptr("   ")

	res, err := svc.Income(context.Background(), user, noKey, in)
	if err != nil || res.Journal.Note != nil {
		t.Fatalf("note = %v err = %v, want null", res.Journal.Note, err)
	}
}

// BR-41: a demo user holds at most 500 journals.
func TestEntry_DemoUserStopsAt500Journals(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, true)
	acc := newAccount(t, pool, user, false)
	mustExec(t, pool, `INSERT INTO journal_entries (user_id, type, occurred_at)
		SELECT $1, 'INCOME', now() FROM generate_series(1, 499)`, user)

	if _, err := svc.Income(ctx, user, noKey, entry(acc, 1_000)); err != nil {
		t.Fatalf("journal 500: %v", err)
	}
	if _, err := svc.Income(ctx, user, noKey, entry(acc, 1_000)); !errors.Is(err, ledger.ErrLimitReached) {
		t.Fatalf("journal 501: err = %v, want ErrLimitReached", err)
	}
	if balance(t, pool, acc) != 1_000 {
		t.Error("the rejected journal changed the balance")
	}

	// A normal user has no such limit.
	normal := newUser(t, pool, false)
	nacc := newAccount(t, pool, normal, false)
	mustExec(t, pool, `INSERT INTO journal_entries (user_id, type, occurred_at)
		SELECT $1, 'INCOME', now() FROM generate_series(1, 500)`, normal)
	if _, err := svc.Income(ctx, normal, noKey, entry(nacc, 1_000)); err != nil {
		t.Fatalf("normal user: %v", err)
	}
}

func TestEntry_SameKeyPostsOnce(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	h := func(s string) string {
		v, err := idempotency.Hash("POST", "/journals/income", s)
		if err != nil {
			t.Fatal(err)
		}
		return v
	}
	key := idempotency.Key{ID: uuid.New(), Hash: h("a")}

	first, err := svc.Income(ctx, user, key, entry(acc, 7_000))
	if err != nil {
		t.Fatal(err)
	}
	again, err := svc.Income(ctx, user, key, entry(acc, 7_000))
	if err != nil || !reflect.DeepEqual(first, again) {
		t.Fatalf("replay = %+v err=%v, want %+v", again, err, first)
	}
	if balance(t, pool, acc) != 7_000 || journals(t, pool, user) != 1 {
		t.Error("the replay posted again")
	}
	_, err = svc.Income(ctx, user, idempotency.Key{ID: key.ID, Hash: h("b")}, entry(acc, 9_000))
	if !errors.Is(err, idempotency.ErrReused) {
		t.Fatalf("other request, same key: err = %v", err)
	}
	// A rejected request leaves no key behind, so the client may fix it and retry with the same key.
	bad := idempotency.Key{ID: uuid.New(), Hash: h("c")}
	if _, err := svc.Expense(ctx, user, bad, entry(acc, 99_000)); !errors.Is(err, ledger.ErrInsufficientFunds) {
		t.Fatal(err)
	}
	if _, err := svc.Expense(ctx, user, bad, entry(acc, 1_000)); err != nil {
		t.Fatalf("retry after a rejected request: %v", err)
	}
}

// A replay answers from the stored key even when occurredAt has since left the BR-05 window.
func TestEntry_ReplayIgnoresTheMovedWindow(t *testing.T) {
	pool := testdb.New(t)
	clock := now
	svc := ledger.NewService(pool, func() time.Time { return clock })
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	hash, err := idempotency.Hash("POST", "/journals/income", "replay")
	if err != nil {
		t.Fatal(err)
	}
	key := idempotency.Key{ID: uuid.New(), Hash: hash}
	in := entry(acc, 7_000)
	in.OccurredAt = now.Add(4 * time.Minute)

	first, err := svc.Income(ctx, user, key, in)
	if err != nil {
		t.Fatal(err)
	}
	for _, later := range []time.Time{now.Add(-6 * time.Minute), now.AddDate(5, 0, 1)} {
		clock = later
		again, err := svc.Income(ctx, user, key, in)
		if err != nil || !reflect.DeepEqual(first, again) {
			t.Fatalf("clock %v: replay = %+v err = %v, want %+v", later, again, err, first)
		}
	}
	if journals(t, pool, user) != 1 {
		t.Error("the replay posted again")
	}
}

// Review focus: an expense may not overdraw under load.
func TestExpense_ManyAtOnceNeverOverdraw(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	if _, err := svc.Income(ctx, user, noKey, entry(acc, 100_000)); err != nil {
		t.Fatal(err)
	}

	var ok, short atomic.Int64
	var wg sync.WaitGroup
	for range 50 {
		wg.Go(func() {
			_, err := svc.Expense(ctx, user, noKey, entry(acc, 3_000))
			switch {
			case err == nil:
				ok.Add(1)
			case errors.Is(err, ledger.ErrInsufficientFunds):
				short.Add(1)
			default:
				t.Error(err)
			}
		})
	}
	wg.Wait()

	if ok.Load() != 33 || short.Load() != 17 || balance(t, pool, acc) != 1_000 {
		t.Fatalf("ok=%d short=%d balance=%d, want 33, 17, 1000", ok.Load(), short.Load(), balance(t, pool, acc))
	}
	wantClean(t, pool)
}

// Review focus: a Budget archived while an expense on it waits for the account lock must be seen as archived.
func TestExpense_RereadsTheEnvelopeAfterTheAccountLock(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	env := newEnvelope(t, pool, user)
	if _, err := svc.Income(ctx, user, noKey, entry(acc, 10_000)); err != nil {
		t.Fatal(err)
	}

	holder, err := pool.Begin(ctx) // stands in for an archive that holds every account lock
	if err != nil {
		t.Fatal(err)
	}
	defer func() { _ = holder.Rollback(ctx) }()
	if _, err := holder.Exec(ctx, `SELECT id FROM accounts WHERE id = $1 FOR UPDATE`, acc); err != nil {
		t.Fatal(err)
	}

	done := make(chan error, 1)
	go func() {
		_, err := svc.Expense(ctx, user, noKey, withEnvelope(entry(acc, 1_000), env))
		done <- err
	}()
	time.Sleep(200 * time.Millisecond) // the expense is now blocked on the account lock
	if _, err := holder.Exec(ctx, `UPDATE envelopes SET is_archived = true WHERE id = $1`, env); err != nil {
		t.Fatal(err)
	}
	if err := holder.Commit(ctx); err != nil {
		t.Fatal(err)
	}

	if err := <-done; !errors.Is(err, ledger.ErrArchived) {
		t.Fatalf("err = %v, want ErrArchived", err)
	}
	if cell(t, pool, acc, env) != 0 {
		t.Error("money was posted to an archived Budget")
	}
}

// Reconcile (INV-1, 2a, 2b, 4, 7, 8, 9) and the expected balances after 1,000 random operations (TC-API-041). Allocation joins this test in TKT-15.
func TestRandomOperationsReconcile(t *testing.T) {
	for name, seed := range map[string]uint64{"fixed": 1, "random": rand.Uint64()} {
		t.Run("seed="+name, func(t *testing.T) {
			t.Logf("seed = %d (rand.NewPCG(%d, 2))", seed, seed)
			randomOperations(t, rand.New(rand.NewPCG(seed, 2)))
		})
	}
}

func randomOperations(t *testing.T, rng *rand.Rand) {
	svc, pool := setup(t)
	ctx := context.Background()
	user := newUser(t, pool, false)
	budgeted := []uuid.UUID{newAccount(t, pool, user, true), newAccount(t, pool, user, true)}
	accts := append([]uuid.UUID{newAccount(t, pool, user, false)}, budgeted...)
	envs := []uuid.UUID{freeFunds(t, pool, user), newEnvelope(t, pool, user), newEnvelope(t, pool, user)}
	want := map[uuid.UUID]int64{}

	// live holds the journals that can still be corrected, with what each did to the account balances.
	type posted struct {
		id    uuid.UUID
		typ   string
		delta map[uuid.UUID]int64
	}
	var live []posted
	apply := func(delta map[uuid.UUID]int64, sign int64) {
		for id, d := range delta {
			want[id] += sign * d
		}
	}
	record := func(j ledger.Journal, delta map[uuid.UUID]int64) {
		apply(delta, 1)
		live = append(live, posted{j.ID, j.Type, delta})
	}
	// someEnvelope is nil half of the time and always nil on the tracking account.
	someEnvelope := func(a uuid.UUID) *uuid.UUID {
		if a == accts[0] || rng.IntN(2) == 0 {
			return nil
		}
		return ptr(envs[rng.IntN(len(envs))])
	}

	for done := 0; done < 1000; {
		amount := rng.Int64N(50_000) + 1
		switch op := rng.IntN(7); op {
		case 0:
			done++
			a := accts[rng.IntN(len(accts))]
			res, err := svc.Income(ctx, user, noKey, entry(a, amount))
			if err != nil {
				t.Fatal(err)
			}
			record(res.Journal, map[uuid.UUID]int64{a: amount})
		case 1:
			done++
			a := accts[rng.IntN(len(accts))]
			in := entry(a, amount)
			if a != accts[0] && rng.IntN(3) > 0 {
				in = withEnvelope(in, envs[rng.IntN(len(envs))])
			}
			switch res, err := svc.Expense(ctx, user, noKey, in); {
			case err == nil:
				record(res.Journal, map[uuid.UUID]int64{a: -amount})
			case errors.Is(err, ledger.ErrInsufficientFunds):
			default:
				t.Fatal(err)
			}
		case 2:
			from, to := rng.IntN(len(envs)), rng.IntN(len(envs))
			if from == to {
				continue // a redraw, not an operation
			}
			done++
			res, err := svc.EnvelopeTransfer(ctx, user, noKey, envTransfer(budgeted[rng.IntN(2)], envs[from], envs[to], amount))
			if err != nil {
				t.Fatal(err)
			}
			record(res.Journal, nil)
		case 3:
			from, to := rng.IntN(len(accts)), rng.IntN(len(accts))
			if from == to {
				continue // a redraw, not an operation
			}
			done++
			in := acctTransfer(accts[from], accts[to], amount)
			if accts[from] != accts[0] && rng.IntN(2) == 0 {
				in.FromEnvelopeID = ptr(envs[rng.IntN(len(envs))])
			}
			if accts[to] != accts[0] && rng.IntN(2) == 0 {
				in.ToEnvelopeID = ptr(envs[rng.IntN(len(envs))])
			}
			switch res, err := svc.AccountTransfer(ctx, user, noKey, in); {
			case err == nil:
				record(res.Journal, map[uuid.UUID]int64{accts[from]: -amount, accts[to]: amount})
			case errors.Is(err, ledger.ErrInsufficientFunds):
			default:
				t.Fatal(err)
			}
		case 4:
			if len(live) == 0 {
				continue
			}
			done++
			i := rng.IntN(len(live))
			switch _, err := svc.Reverse(ctx, user, noKey, live[i].id); {
			case err == nil:
				apply(live[i].delta, -1)
				live = slices.Delete(live, i, i+1)
			case errors.Is(err, ledger.ErrInsufficientFunds):
			default:
				t.Fatal(err)
			}
		case 5:
			if len(live) == 0 {
				continue
			}
			i := rng.IntN(len(live))
			old := live[i]
			in := ledger.AmendInput{AmountMinor: amount, OccurredAt: now}
			var delta map[uuid.UUID]int64
			switch a, b := rng.IntN(len(accts)), rng.IntN(len(accts)); old.typ {
			case "INCOME":
				in.AccountID, delta = &accts[a], map[uuid.UUID]int64{accts[a]: amount}
			case "EXPENSE":
				in.AccountID, in.EnvelopeID, delta = &accts[a], someEnvelope(accts[a]), map[uuid.UUID]int64{accts[a]: -amount}
			case "ENVELOPE_TRANSFER":
				from := rng.IntN(len(envs))
				in.AccountID, in.FromEnvelopeID, in.ToEnvelopeID = &budgeted[rng.IntN(2)], &envs[from], &envs[(from+1)%len(envs)]
			case "ACCOUNT_TRANSFER":
				if a == b {
					continue
				}
				in.FromAccountID, in.ToAccountID = &accts[a], &accts[b]
				in.FromEnvelopeID, in.ToEnvelopeID = someEnvelope(accts[a]), someEnvelope(accts[b])
				delta = map[uuid.UUID]int64{accts[a]: -amount, accts[b]: amount}
			default:
				continue // an adjustment is not amendable
			}
			done++
			switch res, err := svc.Amend(ctx, user, noKey, old.id, in); {
			case err == nil:
				apply(old.delta, -1)
				live = slices.Delete(live, i, i+1)
				record(res.Journal, delta)
			case errors.Is(err, ledger.ErrInsufficientFunds):
			default:
				t.Fatal(err)
			}
		default:
			a := accts[rng.IntN(len(accts))]
			target := rng.Int64N(100_000)
			if target == want[a] {
				continue
			}
			done++
			res, err := svc.Adjust(ctx, user, noKey, a, ledger.AdjustInput{BalanceMinor: target})
			if err != nil {
				t.Fatal(err)
			}
			record(res.Journal, map[uuid.UUID]int64{a: target - want[a]})
		}
	}
	for _, id := range accts {
		if got := balance(t, pool, id); got != want[id] {
			t.Errorf("account %s balance = %d, want %d", id, got, want[id])
		}
	}
	wantClean(t, pool)
}

func TestReconcile_ReportsABrokenBalance(t *testing.T) {
	svc, pool := setup(t)
	user := newUser(t, pool, false)
	acc := newAccount(t, pool, user, true)
	if _, err := svc.Income(context.Background(), user, noKey, entry(acc, 1_000)); err != nil {
		t.Fatal(err)
	}
	mustExec(t, pool, `UPDATE accounts SET balance_minor = balance_minor + 1 WHERE id = $1`, acc)
	mustExec(t, pool, `UPDATE account_envelope_balances SET balance_minor = balance_minor + 1 WHERE account_id = $1`, acc)

	got, err := ledger.Reconcile(context.Background(), pool)
	if err != nil {
		t.Fatal(err)
	}
	if len(got["INV-1"]) != 1 || got["INV-1"][0] != acc.String() || len(got["INV-2a"]) != 1 || len(got) != 2 {
		t.Fatalf("Reconcile = %v, want INV-1 and INV-2a for %s", got, acc)
	}
}

func TestReconcile_ReportsAWalletThatHoldsMoneyAndHasPockets(t *testing.T) {
	_, pool := setup(t)
	user := newUser(t, pool, false)
	wallet := newAccount(t, pool, user, true)
	newPocket(t, pool, user, wallet)
	mustExec(t, pool, `UPDATE accounts SET balance_minor = 5 WHERE id = $1`, wallet)

	got, err := ledger.Reconcile(context.Background(), pool)
	if err != nil {
		t.Fatal(err)
	}
	if !reflect.DeepEqual(got["INV-9"], []string{wallet.String()}) {
		t.Fatalf("Reconcile = %v", got)
	}
}

func ptr[T any](v T) *T { return &v }

// INV-7: an archived account or Budget holds nothing in any cell.
func TestReconcile_ReportsAnArchivedAccountOrBudgetThatHoldsMoney(t *testing.T) {
	_, pool := setup(t)
	user := newUser(t, pool, false)
	acc, other := newAccount(t, pool, user, true), newAccount(t, pool, user, true)
	env, otherEnv := newEnvelope(t, pool, user), newEnvelope(t, pool, user)
	for _, c := range [][2]uuid.UUID{{acc, otherEnv}, {other, env}} {
		mustExec(t, pool, `INSERT INTO account_envelope_balances (account_id, envelope_id, user_id, balance_minor) VALUES ($1, $2, $3, 5)`, c[0], c[1], user)
	}
	mustExec(t, pool, `UPDATE accounts SET is_archived = true WHERE id = $1`, acc)
	mustExec(t, pool, `UPDATE envelopes SET is_archived = true WHERE id = $1`, env)

	got, err := ledger.Reconcile(context.Background(), pool)
	if err != nil {
		t.Fatal(err)
	}
	want := map[string]bool{acc.String(): true, env.String(): true}
	if len(got["INV-7"]) != 2 || !want[got["INV-7"][0]] || !want[got["INV-7"][1]] {
		t.Fatalf("INV-7 = %v, want %v", got["INV-7"], want)
	}
}
