package account_test

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func newUser(t *testing.T, pool *pgxpool.Pool, demo bool, base string) uuid.UUID {
	t.Helper()
	var id uuid.UUID
	var err error
	if demo {
		err = pool.QueryRow(context.Background(), `INSERT INTO users
			(display_name, role, base_currency, is_demo, demo_expires_at, is_onboarded, income_frequency)
			VALUES ('Demo', 'DEMO', $1, true, $2, true, 'DAILY') RETURNING id`,
			base, time.Now().Add(time.Hour)).Scan(&id)
	} else {
		email := fmt.Sprintf("u%s@example.com", uuid.NewString())
		err = pool.QueryRow(context.Background(), `INSERT INTO users
			(email, password_hash, display_name, base_currency, is_onboarded, income_frequency)
			VALUES ($1, 'x', 'User', $2, true, 'DAILY') RETURNING id`, email, base).Scan(&id)
	}
	if err != nil {
		t.Fatalf("newUser: %v", err)
	}
	return id
}

func ptr[T any](v T) *T { return &v }

func walletInput(name string) account.CreateInput {
	return account.CreateInput{
		Name: name, Type: "BANK", InstitutionName: "BCA", Currency: "IDR", IsBudgeted: ptr(true),
	}
}

func setup(t *testing.T) (*account.Service, *pgxpool.Pool) {
	t.Helper()
	pool := testdb.New(t)
	return account.NewService(pool), pool
}

func wantFields(t *testing.T, err error, want ...auth.FieldError) {
	t.Helper()
	var ve *auth.ValidationError
	if !errors.As(err, &ve) {
		t.Fatalf("want ValidationError, got %v", err)
	}
	for _, w := range want {
		found := false
		for _, f := range ve.Fields {
			if f == w {
				found = true
			}
		}
		if !found {
			t.Errorf("missing field error %+v in %+v", w, ve.Fields)
		}
	}
	if len(ve.Fields) != len(want) {
		t.Errorf("want %d field errors, got %+v", len(want), ve.Fields)
	}
}

func TestCreate_Wallet(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	a, err := svc.Create(context.Background(), uid, walletInput("Tabungan"))
	if err != nil {
		t.Fatal(err)
	}
	if a.Balance != (account.Money{AmountMinor: 0, Currency: "IDR"}) {
		t.Errorf("balance = %+v", a.Balance)
	}
	if a.Version != 0 || a.Color != account.DefaultColor || a.IsArchived || a.ParentID != nil {
		t.Errorf("unexpected account %+v", a)
	}
	if a.ID == uuid.Nil || a.Type != "BANK" || a.InstitutionName != "BCA" || !a.IsBudgeted {
		t.Errorf("unexpected account %+v", a)
	}
}

func TestCreate_TrimsAndValidates(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	ctx := context.Background()

	a, err := svc.Create(ctx, uid, walletInput("  Tabungan  "))
	if err != nil || a.Name != "Tabungan" {
		t.Fatalf("trim: %+v %v", a, err)
	}
	// 40 runes, multibyte, more than 40 bytes.
	if _, err := svc.Create(ctx, uid, walletInput(strings.Repeat("é", 40))); err != nil {
		t.Fatalf("40-rune name: %v", err)
	}

	mod := func(f func(*account.CreateInput)) account.CreateInput {
		in := walletInput("Ok")
		f(&in)
		return in
	}
	cases := []struct {
		name string
		in   account.CreateInput
		want auth.FieldError
	}{
		{"blank name", mod(func(i *account.CreateInput) { i.Name = "   " }), auth.FieldError{Field: "name", Code: "REQUIRED"}},
		{"long name", mod(func(i *account.CreateInput) { i.Name = strings.Repeat("a", 41) }), auth.FieldError{Field: "name", Code: "TOO_LONG"}},
		{"blank institution", mod(func(i *account.CreateInput) { i.InstitutionName = " " }), auth.FieldError{Field: "institutionName", Code: "REQUIRED"}},
		{"long institution", mod(func(i *account.CreateInput) { i.InstitutionName = strings.Repeat("a", 61) }), auth.FieldError{Field: "institutionName", Code: "TOO_LONG"}},
		{"bad type", mod(func(i *account.CreateInput) { i.Type = "CARD" }), auth.FieldError{Field: "type", Code: "INVALID"}},
		{"missing type", mod(func(i *account.CreateInput) { i.Type = "" }), auth.FieldError{Field: "type", Code: "REQUIRED"}},
		{"bad currency", mod(func(i *account.CreateInput) { i.Currency = "EUR" }), auth.FieldError{Field: "currency", Code: "INVALID"}},
		{"bad color", mod(func(i *account.CreateInput) { i.Color = ptr("red") }), auth.FieldError{Field: "color", Code: "INVALID"}},
		{"missing budgeted", mod(func(i *account.CreateInput) { i.IsBudgeted = nil }), auth.FieldError{Field: "isBudgeted", Code: "REQUIRED"}},
		{"long code", mod(func(i *account.CreateInput) { i.InstitutionCode = ptr(strings.Repeat("a", 41)) }), auth.FieldError{Field: "institutionCode", Code: "TOO_LONG"}},
		{"blank code", mod(func(i *account.CreateInput) { i.InstitutionCode = ptr("  ") }), auth.FieldError{Field: "institutionCode", Code: "INVALID"}},
	}
	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			_, err := svc.Create(ctx, uid, c.in)
			wantFields(t, err, c.want)
		})
	}

	t.Run("collects all errors", func(t *testing.T) {
		_, err := svc.Create(ctx, uid, account.CreateInput{})
		wantFields(t, err,
			auth.FieldError{Field: "name", Code: "REQUIRED"},
			auth.FieldError{Field: "type", Code: "REQUIRED"},
			auth.FieldError{Field: "institutionName", Code: "REQUIRED"},
			auth.FieldError{Field: "currency", Code: "REQUIRED"},
			auth.FieldError{Field: "isBudgeted", Code: "REQUIRED"},
		)
	})
}

func TestCreate_BudgetedNeedsBaseCurrency(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	idr := newUser(t, pool, false, "IDR")
	in := walletInput("Dollar")
	in.Currency = "USD"
	if _, err := svc.Create(ctx, idr, in); !errors.Is(err, account.ErrCurrencyMismatch) {
		t.Fatalf("budgeted USD for IDR user: %v", err)
	}
	in.IsBudgeted = ptr(false)
	if _, err := svc.Create(ctx, idr, in); err != nil {
		t.Fatalf("USD tracking: %v", err)
	}
	usd := newUser(t, pool, false, "USD")
	in.IsBudgeted = ptr(true)
	if _, err := svc.Create(ctx, usd, in); err != nil {
		t.Fatalf("USD user budgeted USD: %v", err)
	}
}

func TestCreate_NameTaken(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	first, err := svc.Create(ctx, uid, walletInput("Tabungan"))
	if err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Create(ctx, uid, walletInput(" tabungan ")); !errors.Is(err, account.ErrNameTaken) {
		t.Fatalf("same institution: %v", err)
	}
	other := walletInput("Tabungan")
	other.InstitutionName = "Mandiri"
	if _, err := svc.Create(ctx, uid, other); err != nil {
		t.Fatalf("other institution: %v", err)
	}
	if _, err := pool.Exec(ctx, `UPDATE accounts SET is_archived = true WHERE id = $1`, first.ID); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Create(ctx, uid, walletInput("Tabungan")); err != nil {
		t.Fatalf("after archive: %v", err)
	}
}

func TestCreate_Pocket(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	wIn := walletInput("Utama")
	wIn.InstitutionCode = ptr("bca")
	wIn.Color = ptr("#112233")
	w, err := svc.Create(ctx, uid, wIn)
	if err != nil {
		t.Fatal(err)
	}
	p, err := svc.Create(ctx, uid, account.CreateInput{Name: "Liburan", ParentID: &w.ID})
	if err != nil {
		t.Fatal(err)
	}
	if p.ParentID == nil || *p.ParentID != w.ID {
		t.Errorf("parent = %v", p.ParentID)
	}
	if p.Type != w.Type || p.InstitutionName != w.InstitutionName || p.Currency != w.Currency ||
		p.IsBudgeted != w.IsBudgeted || p.Color != "#112233" {
		t.Errorf("not inherited: %+v", p)
	}
	if p.InstitutionCode == nil || *p.InstitutionCode != "bca" {
		t.Errorf("institution code = %v", p.InstitutionCode)
	}
	own, err := svc.Create(ctx, uid, account.CreateInput{Name: "Darurat", ParentID: &w.ID, Color: ptr("#AABBCC")})
	if err != nil || own.Color != "#AABBCC" {
		t.Errorf("own color: %+v %v", own, err)
	}
}

func TestCreate_PocketRules(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w, _ := svc.Create(ctx, uid, walletInput("Utama"))
	p, err := svc.Create(ctx, uid, account.CreateInput{Name: "Liburan", ParentID: &w.ID})
	if err != nil {
		t.Fatal(err)
	}

	_, err = svc.Create(ctx, uid, account.CreateInput{Name: "Nested", ParentID: &p.ID})
	wantFields(t, err, auth.FieldError{Field: "parentAccountId", Code: "NOT_A_WALLET"})

	_, err = svc.Create(ctx, uid, account.CreateInput{
		Name: "X", ParentID: &w.ID, Type: "BANK", Currency: "IDR", InstitutionName: "BCA",
		InstitutionCode: ptr("bca"), IsBudgeted: ptr(true),
	})
	wantFields(t, err,
		auth.FieldError{Field: "type", Code: "NOT_ALLOWED"},
		auth.FieldError{Field: "currency", Code: "NOT_ALLOWED"},
		auth.FieldError{Field: "institutionName", Code: "NOT_ALLOWED"},
		auth.FieldError{Field: "institutionCode", Code: "NOT_ALLOWED"},
		auth.FieldError{Field: "isBudgeted", Code: "NOT_ALLOWED"},
	)

	if _, err := svc.Create(ctx, uid, account.CreateInput{Name: " liburan", ParentID: &w.ID}); !errors.Is(err, account.ErrNameTaken) {
		t.Errorf("same wallet: %v", err)
	}
	w2, _ := svc.Create(ctx, uid, walletInput("Kedua"))
	if _, err := svc.Create(ctx, uid, account.CreateInput{Name: "Liburan", ParentID: &w2.ID}); err != nil {
		t.Errorf("other wallet: %v", err)
	}

	w3, _ := svc.Create(ctx, uid, walletInput("Ketiga"))
	if _, err := pool.Exec(ctx, `UPDATE accounts SET is_archived = true WHERE id = $1`, w3.ID); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Create(ctx, uid, account.CreateInput{Name: "Baru", ParentID: &w3.ID}); !errors.Is(err, account.ErrArchived) {
		t.Errorf("archived parent: %v", err)
	}
}

func TestCreate_ForeignParentIs404(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	a := newUser(t, pool, false, "IDR")
	b := newUser(t, pool, false, "IDR")
	w, _ := svc.Create(ctx, a, walletInput("Utama"))
	if _, err := svc.Create(ctx, b, account.CreateInput{Name: "Mine", ParentID: &w.ID}); !errors.Is(err, account.ErrNotFound) {
		t.Fatalf("foreign parent: %v", err)
	}
	if _, err := svc.Create(ctx, b, account.CreateInput{Name: "Mine", ParentID: ptr(uuid.New())}); !errors.Is(err, account.ErrNotFound) {
		t.Fatalf("unknown parent: %v", err)
	}
	n, err := store.New(pool).CountActiveAccounts(ctx, b)
	if err != nil || n != 0 {
		t.Fatalf("count = %d, %v", n, err)
	}
}

func fill(t *testing.T, svc *account.Service, uid uuid.UUID, n int) []account.Account {
	t.Helper()
	var out []account.Account
	for i := 0; i < n; i++ {
		a, err := svc.Create(context.Background(), uid, walletInput(fmt.Sprintf("Acc %d", i)))
		if err != nil {
			t.Fatalf("fill %d: %v", i, err)
		}
		out = append(out, a)
	}
	return out
}

func TestCreate_Limit(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()

	uid := newUser(t, pool, false, "IDR")
	ws := fill(t, svc, uid, account.LimitUser)
	if _, err := svc.Create(ctx, uid, walletInput("Over")); !errors.Is(err, account.ErrLimitReached) {
		t.Fatalf("41st: %v", err)
	}
	if _, err := pool.Exec(ctx, `UPDATE accounts SET is_archived = true WHERE id = $1`, ws[0].ID); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Create(ctx, uid, walletInput("Fits")); err != nil {
		t.Fatalf("after archive: %v", err)
	}

	demo := newUser(t, pool, true, "IDR")
	dws := fill(t, svc, demo, account.LimitDemo-1)
	if _, err := svc.Create(ctx, demo, account.CreateInput{Name: "Pocket", ParentID: &dws[0].ID}); err != nil {
		t.Fatalf("pocket as 20th: %v", err)
	}
	if _, err := svc.Create(ctx, demo, walletInput("Over")); !errors.Is(err, account.ErrLimitReached) {
		t.Fatalf("demo 21st: %v", err)
	}
	if _, err := svc.Create(ctx, demo, account.CreateInput{Name: "Pocket 2", ParentID: &dws[1].ID}); !errors.Is(err, account.ErrLimitReached) {
		t.Fatalf("pocket over limit: %v", err)
	}
}

// Deterministic guard for the user-row lock: Create must block while another tx holds it.
// The test holds FOR NO KEY UPDATE, which conflicts with Create's FOR UPDATE but not with the
// FOR KEY SHARE an accounts insert takes through its user FK, so only the explicit lock can block.
func TestCreate_WaitsForUserLock(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")

	tx, err := pool.Begin(ctx)
	if err != nil {
		t.Fatal(err)
	}
	defer tx.Rollback(ctx) //nolint:errcheck
	if _, err := tx.Exec(ctx, `SELECT id FROM users WHERE id = $1 FOR NO KEY UPDATE`, uid); err != nil {
		t.Fatal(err)
	}

	done := make(chan error, 1)
	go func() {
		_, err := svc.Create(ctx, uid, walletInput("Tabungan"))
		done <- err
	}()
	select {
	case err := <-done:
		t.Fatalf("Create returned while the user row was locked: %v", err)
	case <-time.After(200 * time.Millisecond):
	}

	if err := tx.Commit(ctx); err != nil {
		t.Fatal(err)
	}
	select {
	case err := <-done:
		if err != nil {
			t.Errorf("Create after unlock: %v", err)
		}
	case <-time.After(5 * time.Second):
		t.Error("Create did not complete after the lock was released")
	}
}

// The holder locks the Wallet row (not the user row), so only Create's parent tree lock can make a Pocket
// create wait there. The commit sub-case is the real guard: without the lock Create would read the stale zero
// balance, move nothing, and leave 100 on a Wallet that now has a Pocket (the FK key-share on the parent would
// still delay the insert, so the wait alone proves nothing).
func TestCreate_PocketWaitsForParentLock(t *testing.T) {
	for _, tc := range []struct {
		name   string
		commit bool
	}{{"commit funds the parent, so its money moves", true}, {"rollback leaves it empty", false}} {
		t.Run(tc.name, func(t *testing.T) {
			svc, pool := setup(t)
			ctx, cancel := context.WithTimeout(context.Background(), 20*time.Second)
			defer cancel()
			uid := newUser(t, pool, false, "IDR")
			w := mustWallet(t, svc, uid, "Utama", "BCA", "IDR")

			tx, err := pool.Begin(ctx)
			if err != nil {
				t.Fatal(err)
			}
			defer tx.Rollback(ctx) //nolint:errcheck
			if _, err := tx.Exec(ctx, `SELECT id FROM accounts WHERE id = $1 FOR UPDATE`, w.ID); err != nil {
				t.Fatal(err)
			}
			if _, err := tx.Exec(ctx, `UPDATE accounts SET balance_minor = 100 WHERE id = $1`, w.ID); err != nil {
				t.Fatal(err)
			}
			if _, err := tx.Exec(ctx, `INSERT INTO account_envelope_balances (account_id, envelope_id, user_id, balance_minor)
				SELECT $1, id, user_id, 100 FROM envelopes WHERE user_id = $2 AND is_system`, w.ID, uid); err != nil {
				t.Fatal(err)
			}

			type created struct {
				pocket account.Account
				err    error
			}
			done := make(chan created, 1)
			go func() {
				p, err := svc.Create(ctx, uid, account.CreateInput{Name: "Liburan", ParentID: &w.ID})
				done <- created{p, err}
			}()
			select {
			case got := <-done:
				t.Fatalf("Create returned while the parent row was locked: %v", got.err)
			case <-time.After(200 * time.Millisecond):
			}

			if tc.commit {
				err = tx.Commit(ctx)
			} else {
				err = tx.Rollback(ctx)
			}
			if err != nil {
				t.Fatal(err)
			}

			select {
			case got := <-done:
				if got.err != nil {
					t.Fatalf("Create after the lock was released: %v", got.err)
				}
				want := int64(0)
				if tc.commit {
					want = 100
				}
				if got.pocket.Balance.AmountMinor != want || mustBalance(t, pool, w.ID) != 0 {
					t.Fatalf("pocket balance = %d, wallet = %d, want %d and 0", got.pocket.Balance.AmountMinor, mustBalance(t, pool, w.ID), want)
				}
			case <-time.After(5 * time.Second):
				t.Fatal("Create did not complete after the lock was released")
			}
		})
	}
}

// Smoke test: a start barrier and a warm pool make the goroutines actually overlap.
func TestCreate_ConcurrentAtLimit(t *testing.T) {
	svc, pool := setup(t)
	demo := newUser(t, pool, true, "IDR")
	fill(t, svc, demo, account.LimitDemo-1)

	var conns []*pgxpool.Conn
	for i := 0; i < 4; i++ {
		c, err := pool.Acquire(context.Background())
		if err != nil {
			t.Fatal(err)
		}
		conns = append(conns, c)
	}
	for _, c := range conns {
		c.Release()
	}

	const workers = 8
	errs := make([]error, workers)
	start := make(chan struct{})
	var wg sync.WaitGroup
	for i := 0; i < workers; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			<-start
			_, errs[i] = svc.Create(context.Background(), demo, walletInput(fmt.Sprintf("Race %d", i)))
		}()
	}
	close(start)
	wg.Wait()

	ok := 0
	for _, err := range errs {
		switch {
		case err == nil:
			ok++
		case !errors.Is(err, account.ErrLimitReached):
			t.Errorf("unexpected error: %v", err)
		}
	}
	if ok != 1 {
		t.Errorf("successes = %d, want 1", ok)
	}
	n, err := store.New(pool).CountActiveAccounts(context.Background(), demo)
	if err != nil || n != account.LimitDemo {
		t.Errorf("count = %d, %v", n, err)
	}
}

// A PATCH that rewrites a Pocket takes KEY SHARE on the user row (FK recheck) while holding the account locks.
// Create's user lock must allow that, or the two deadlock.
func TestCreate_UserLockAllowsForeignKeyChecks(t *testing.T) {
	svc, pool := setup(t)
	ctx, cancel := context.WithTimeout(context.Background(), 20*time.Second)
	defer cancel()
	uid := newUser(t, pool, false, "IDR")

	tx, err := pool.Begin(ctx)
	if err != nil {
		t.Fatal(err)
	}
	defer tx.Rollback(context.Background()) //nolint:errcheck
	if _, err := tx.Exec(ctx, `SELECT id FROM users WHERE id = $1 FOR KEY SHARE`, uid); err != nil {
		t.Fatal(err)
	}

	createCtx, stop := context.WithTimeout(ctx, 3*time.Second)
	defer stop()
	if _, err := svc.Create(createCtx, uid, walletInput("Tabungan")); err != nil {
		t.Fatalf("Create blocked behind a foreign key check: %v", err)
	}
}

// Ownership is checked before the limit: another user's id never answers 409.
func TestCreate_AtLimitForeignParentIs404(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, true, "IDR")
	other := newUser(t, pool, false, "IDR")
	foreign := mustWallet(t, svc, other, "Utama", "BCA", "IDR")
	fill(t, svc, uid, account.LimitDemo)

	_, err := svc.Create(context.Background(), uid, account.CreateInput{Name: "Saku", ParentID: &foreign.ID})
	if !errors.Is(err, account.ErrNotFound) {
		t.Fatalf("Create = %v, want ErrNotFound", err)
	}
}

func mustScan[T any](t *testing.T, pool *pgxpool.Pool, q string, args ...any) T {
	t.Helper()
	var v T
	if err := pool.QueryRow(context.Background(), q, args...).Scan(&v); err != nil {
		t.Fatalf("%s: %v", q, err)
	}
	return v
}

func mustBalance(t *testing.T, pool *pgxpool.Pool, id uuid.UUID) int64 {
	t.Helper()
	return mustScan[int64](t, pool, `SELECT balance_minor FROM accounts WHERE id = $1`, id)
}

func wantReconciled(t *testing.T, pool *pgxpool.Pool) {
	t.Helper()
	got, err := ledger.Reconcile(context.Background(), pool)
	if err != nil || len(got) != 0 {
		t.Fatalf("reconciliation: %v %v", got, err)
	}
}

func journalsOfType(t *testing.T, pool *pgxpool.Pool, uid uuid.UUID, typ string) int {
	t.Helper()
	return mustScan[int](t, pool, `SELECT count(*) FROM journal_entries WHERE user_id = $1 AND type = $2`, uid, typ)
}

// fundedWallet creates a Wallet and puts income into it through the ledger.
func fundedWallet(t *testing.T, svc *account.Service, pool *pgxpool.Pool, uid uuid.UUID, budgeted bool, income int64) account.Account {
	t.Helper()
	in := walletInput(uuid.NewString())
	in.IsBudgeted = ptr(budgeted)
	w, err := svc.Create(context.Background(), uid, in)
	if err != nil {
		t.Fatal(err)
	}
	if income > 0 {
		_, err := ledger.NewService(pool, time.Now).Income(context.Background(), uid, idempotency.Key{},
			ledger.EntryInput{AccountID: w.ID, AmountMinor: income, OccurredAt: time.Now()})
		if err != nil {
			t.Fatal(err)
		}
	}
	return w
}

func TestCreate_OpeningBalance(t *testing.T) {
	for _, tc := range []struct {
		name     string
		budgeted bool
		amount   int64
		journals int
		cells    int
	}{
		{"budgeted wallet puts it in Free Funds", true, 250_000, 1, 1},
		{"tracking wallet has no cell", false, 500, 1, 0},
		{"zero writes no journal", true, 0, 0, 0},
	} {
		t.Run(tc.name, func(t *testing.T) {
			svc, pool := setup(t)
			uid := newUser(t, pool, false, "IDR")
			in := walletInput("Jago")
			in.IsBudgeted = ptr(tc.budgeted)
			in.OpeningBalanceMinor = tc.amount

			a, err := svc.Create(context.Background(), uid, in)
			if err != nil {
				t.Fatal(err)
			}
			if a.Balance.AmountMinor != tc.amount || mustBalance(t, pool, a.ID) != tc.amount {
				t.Errorf("balance = %d (db %d), want %d", a.Balance.AmountMinor, mustBalance(t, pool, a.ID), tc.amount)
			}
			if n := journalsOfType(t, pool, uid, "OPENING_BALANCE"); n != tc.journals {
				t.Errorf("opening journals = %d, want %d", n, tc.journals)
			}
			if n := mustScan[int](t, pool, `SELECT count(*) FROM account_envelope_balances WHERE account_id = $1 AND balance_minor <> 0`, a.ID); n != tc.cells {
				t.Errorf("non-zero cells = %d, want %d", n, tc.cells)
			}
			wantReconciled(t, pool)
		})
	}
}

func TestCreate_OpeningBalanceMustBeInRange(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	for _, amount := range []int64{-1, ledger.MaxAmountMinor + 1} {
		in := walletInput("Jago")
		in.OpeningBalanceMinor = amount
		_, err := svc.Create(context.Background(), uid, in)
		wantFields(t, err, auth.FieldError{Field: "openingBalanceMinor", Code: "INVALID"})
	}
}

func TestCreate_OpeningBalanceOnAPocket(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	w := fundedWallet(t, svc, pool, uid, true, 0)

	p, err := svc.Create(context.Background(), uid, account.CreateInput{Name: "Harian", ParentID: &w.ID, OpeningBalanceMinor: 40_000})
	if err != nil {
		t.Fatal(err)
	}
	if p.Balance.AmountMinor != 40_000 || mustBalance(t, pool, w.ID) != 0 {
		t.Errorf("pocket %d, wallet %d", p.Balance.AmountMinor, mustBalance(t, pool, w.ID))
	}
	wantReconciled(t, pool)
}

// ADR-0020: the first Pocket takes over everything the Wallet holds, in one journal that nets to zero.
func TestCreate_FirstPocketMovesTheMoneyOfABudgetedWallet(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w := fundedWallet(t, svc, pool, uid, true, 100_000)
	food := mustScan[uuid.UUID](t, pool, `INSERT INTO envelopes (user_id, name, kind) VALUES ($1, 'Makan', 'NEEDS') RETURNING id`, uid)
	_, err := ledger.NewService(pool, time.Now).Expense(ctx, uid, idempotency.Key{},
		ledger.EntryInput{AccountID: w.ID, EnvelopeID: &food, AmountMinor: 30_000, OccurredAt: time.Now()})
	if err != nil {
		t.Fatal(err)
	}

	p, err := svc.Create(ctx, uid, account.CreateInput{Name: "Harian", ParentID: &w.ID})
	if err != nil {
		t.Fatal(err)
	}

	if p.Balance.AmountMinor != 70_000 || mustBalance(t, pool, p.ID) != 70_000 || mustBalance(t, pool, w.ID) != 0 {
		t.Errorf("pocket %d, wallet %d", p.Balance.AmountMinor, mustBalance(t, pool, w.ID))
	}
	if n := mustScan[int](t, pool, `SELECT count(*) FROM account_envelope_balances WHERE account_id = $1 AND balance_minor <> 0`, w.ID); n != 0 {
		t.Errorf("the Wallet keeps %d non-zero cells", n)
	}
	if got := mustScan[int64](t, pool, `SELECT balance_minor FROM account_envelope_balances WHERE account_id = $1 AND envelope_id = $2`, p.ID, food); got != -30_000 {
		t.Errorf("the Pocket's Makan cell = %d, want -30000 (a negative cell moves too)", got)
	}
	if n := journalsOfType(t, pool, uid, "ACCOUNT_TRANSFER"); n != 1 {
		t.Fatalf("ACCOUNT_TRANSFER journals = %d, want 1", n)
	}
	var postings int
	var sum int64
	if err := pool.QueryRow(ctx, `SELECT count(*), sum(p.amount_minor) FROM postings p JOIN journal_entries j ON j.id = p.journal_id
		WHERE j.type = 'ACCOUNT_TRANSFER'`).Scan(&postings, &sum); err != nil || postings != 4 || sum != 0 {
		t.Errorf("transfer postings = %d, sum = %d, err = %v, want 4 and 0", postings, sum, err)
	}
	wantReconciled(t, pool)
}

func TestCreate_FirstPocketMovesTheMoneyOfATrackingWallet(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	w := fundedWallet(t, svc, pool, uid, false, 5_000)

	p, err := svc.Create(context.Background(), uid, account.CreateInput{Name: "Harian", ParentID: &w.ID})
	if err != nil {
		t.Fatal(err)
	}
	if p.Balance.AmountMinor != 5_000 || mustBalance(t, pool, w.ID) != 0 || journalsOfType(t, pool, uid, "ACCOUNT_TRANSFER") != 1 {
		t.Errorf("pocket %d, wallet %d", p.Balance.AmountMinor, mustBalance(t, pool, w.ID))
	}
	wantReconciled(t, pool)
}

// Archived Pockets do not count (BR-48, INV-9): the Wallet is a leaf again, shows its own balance, and
// a new Pocket takes that money over like a first Pocket.
func TestCreate_PocketOnAWalletWhosePocketsAreArchivedMovesTheMoney(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w := fundedWallet(t, svc, pool, uid, true, 0)
	old := mustPocket(t, svc, uid, w.ID, "Lama")
	if err := svc.Archive(ctx, uid, old.ID); err != nil {
		t.Fatal(err)
	}
	_, err := ledger.NewService(pool, time.Now).Income(ctx, uid, idempotency.Key{},
		ledger.EntryInput{AccountID: w.ID, AmountMinor: 50_000, OccurredAt: time.Now()})
	if err != nil {
		t.Fatalf("income on the Wallet: %v", err)
	}

	for _, includeArchived := range []bool{false, true} {
		l, err := svc.List(ctx, uid, includeArchived)
		if err != nil {
			t.Fatal(err)
		}
		if got := l.Groups[0].Accounts[0].Balance.AmountMinor; got != 50_000 {
			t.Errorf("list (archived %v): wallet balance = %d, want 50000", includeArchived, got)
		}
	}
	if g, err := svc.Get(ctx, uid, w.ID); err != nil || g.Balance.AmountMinor != 50_000 || len(g.Pockets) != 0 {
		t.Errorf("get: %+v %v", g, err)
	}
	if err := svc.Archive(ctx, uid, w.ID); !errors.Is(err, account.ErrAccountNotEmpty) {
		t.Errorf("archive funded Wallet err = %v, want ErrAccountNotEmpty", err)
	}

	p, err := svc.Create(ctx, uid, account.CreateInput{Name: "Baru", ParentID: &w.ID})
	if err != nil {
		t.Fatal(err)
	}
	if p.Balance.AmountMinor != 50_000 || mustBalance(t, pool, w.ID) != 0 || journalsOfType(t, pool, uid, "ACCOUNT_TRANSFER") != 1 {
		t.Errorf("pocket %d, wallet %d", p.Balance.AmountMinor, mustBalance(t, pool, w.ID))
	}
	if g, err := svc.Get(ctx, uid, w.ID); err != nil || g.Balance.AmountMinor != 50_000 {
		t.Errorf("get after the new Pocket: %+v %v", g, err)
	}
	wantReconciled(t, pool)
}

// One active Pocket is enough to keep the Wallet a parent; its balance is the active Pocket's only.
func TestWalletWithAnArchivedAndAnActivePocket(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w := fundedWallet(t, svc, pool, uid, true, 0)
	old := mustPocket(t, svc, uid, w.ID, "Lama")
	if err := svc.Archive(ctx, uid, old.ID); err != nil {
		t.Fatal(err)
	}
	p, err := svc.Create(ctx, uid, account.CreateInput{Name: "Baru", ParentID: &w.ID, OpeningBalanceMinor: 7_000})
	if err != nil {
		t.Fatal(err)
	}

	_, err = ledger.NewService(pool, time.Now).Income(ctx, uid, idempotency.Key{},
		ledger.EntryInput{AccountID: w.ID, AmountMinor: 1_000, OccurredAt: time.Now()})
	if !errors.Is(err, ledger.ErrAccountHasPockets) {
		t.Errorf("income on the Wallet err = %v, want ErrAccountHasPockets", err)
	}
	for _, includeArchived := range []bool{false, true} {
		l, err := svc.List(ctx, uid, includeArchived)
		if err != nil {
			t.Fatal(err)
		}
		if got := l.Groups[0].Accounts[0].Balance.AmountMinor; got != p.Balance.AmountMinor || got != 7_000 {
			t.Errorf("list (archived %v): wallet balance = %d, want 7000", includeArchived, got)
		}
	}
	wantReconciled(t, pool)
}

func TestCreate_PocketOnAnEmptyWalletOrASecondPocketWritesNoJournal(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w := fundedWallet(t, svc, pool, uid, true, 0)

	for _, name := range []string{"Satu", "Dua"} {
		if _, err := svc.Create(ctx, uid, account.CreateInput{Name: name, ParentID: &w.ID}); err != nil {
			t.Fatal(err)
		}
	}
	if n := mustScan[int](t, pool, `SELECT count(*) FROM journal_entries WHERE user_id = $1`, uid); n != 0 {
		t.Errorf("journals = %d, want 0", n)
	}
}

func TestCreate_PocketWithOpeningBalanceOnAFundedWalletMakesTwoJournals(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	w := fundedWallet(t, svc, pool, uid, true, 100_000)

	p, err := svc.Create(context.Background(), uid, account.CreateInput{Name: "Harian", ParentID: &w.ID, OpeningBalanceMinor: 5_000})
	if err != nil {
		t.Fatal(err)
	}
	if p.Balance.AmountMinor != 105_000 || journalsOfType(t, pool, uid, "ACCOUNT_TRANSFER") != 1 || journalsOfType(t, pool, uid, "OPENING_BALANCE") != 1 {
		t.Errorf("pocket %d", p.Balance.AmountMinor)
	}
	wantReconciled(t, pool)
}

// The journal limit of a demo user counts the opening balance and the move (BR-41); nothing is left behind.
func TestCreate_JournalLimitRollsBackTheAccount(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, true, "IDR")
	in := walletInput("Jago")
	in.OpeningBalanceMinor = 1_000
	sql(t, pool, `INSERT INTO journal_entries (user_id, type, occurred_at)
		SELECT $1, 'INCOME', now() FROM generate_series(1, 500)`, uid)

	if _, err := svc.Create(context.Background(), uid, in); !errors.Is(err, ledger.ErrLimitReached) {
		t.Fatalf("err = %v, want ledger.ErrLimitReached", err)
	}
	if n := mustScan[int](t, pool, `SELECT count(*) FROM accounts WHERE user_id = $1`, uid); n != 0 {
		t.Errorf("accounts = %d, want 0 after the rollback", n)
	}
}

func TestCreate_SameKeyCreatesOneAccount(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	hash := func(s string) string {
		h, err := idempotency.Hash("POST", "/accounts", s)
		if err != nil {
			t.Fatal(err)
		}
		return h
	}
	in := walletInput("Jago")
	in.OpeningBalanceMinor = 1_000
	in.Key = idempotency.Key{ID: uuid.New(), Hash: hash("a")}

	first, err := svc.Create(ctx, uid, in)
	if err != nil {
		t.Fatal(err)
	}
	again, err := svc.Create(ctx, uid, in)
	if err != nil {
		t.Fatalf("replay: %v", err)
	}
	if again.ID != first.ID || again.Balance != first.Balance || !again.CreatedAt.Equal(first.CreatedAt) {
		t.Errorf("replay = %+v, want %+v", again, first)
	}
	if mustScan[int](t, pool, `SELECT count(*) FROM accounts WHERE user_id = $1`, uid) != 1 || journalsOfType(t, pool, uid, "OPENING_BALANCE") != 1 {
		t.Error("the replay created again")
	}

	other := in
	other.Key.Hash = hash("b")
	if _, err := svc.Create(ctx, uid, other); !errors.Is(err, idempotency.ErrReused) {
		t.Errorf("same key, other request: %v", err)
	}
}

// Review focus: expenses on a Wallet racing its first Pocket. Each expense lands before the move or is
// refused after it, so the Pocket ends with exactly what the successful expenses left.
func TestCreate_FirstPocketAndExpensesAtOnceStayConsistent(t *testing.T) {
	svc, pool := setup(t)
	ctx := context.Background()
	uid := newUser(t, pool, false, "IDR")
	w := fundedWallet(t, svc, pool, uid, true, 100_000)
	led := ledger.NewService(pool, time.Now)

	var spent atomic.Int64
	var pocket account.Account
	var wg sync.WaitGroup
	for range 20 {
		wg.Go(func() {
			_, err := led.Expense(ctx, uid, idempotency.Key{}, ledger.EntryInput{AccountID: w.ID, AmountMinor: 2_000, OccurredAt: time.Now()})
			switch {
			case err == nil:
				spent.Add(2_000)
			case errors.Is(err, ledger.ErrAccountHasPockets):
			default:
				t.Error(err)
			}
		})
	}
	wg.Go(func() {
		var err error
		if pocket, err = svc.Create(ctx, uid, account.CreateInput{Name: "Harian", ParentID: &w.ID}); err != nil {
			t.Error(err)
		}
	})
	wg.Wait()

	if got, want := mustBalance(t, pool, pocket.ID), 100_000-spent.Load(); got != want || mustBalance(t, pool, w.ID) != 0 {
		t.Fatalf("pocket = %d, wallet = %d, want %d and 0", got, mustBalance(t, pool, w.ID), want)
	}
	wantReconciled(t, pool)
}

func TestCreate_RejectsUnknownInstitutionCode(t *testing.T) {
	svc, pool := setup(t)
	uid := newUser(t, pool, false, "IDR")
	ctx := context.Background()

	in := walletInput("Tabungan")
	in.InstitutionCode = ptr("nope")
	_, err := svc.Create(ctx, uid, in)
	wantFields(t, err, auth.FieldError{Field: "institutionCode", Code: "UNKNOWN"})

	// A nil code and a Pocket (which inherits the code) are unaffected.
	w, err := svc.Create(ctx, uid, walletInput("Tanpa kode"))
	if err != nil {
		t.Fatalf("nil code: %v", err)
	}
	in.InstitutionCode = ptr("jago")
	jago, err := svc.Create(ctx, uid, in)
	if err != nil {
		t.Fatalf("known code: %v", err)
	}
	for _, parent := range []uuid.UUID{w.ID, jago.ID} {
		if _, err := svc.Create(ctx, uid, account.CreateInput{Name: "Liburan", ParentID: &parent}); err != nil {
			t.Fatalf("pocket of %s: %v", parent, err)
		}
	}
}
