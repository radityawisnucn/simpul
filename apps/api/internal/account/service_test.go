package account_test

import (
	"context"
	"errors"
	"fmt"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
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

	if _, err := pool.Exec(ctx, `UPDATE accounts SET balance_minor = 5000 WHERE id = $1`, w2.ID); err != nil {
		t.Fatal(err)
	}
	if _, err := svc.Create(ctx, uid, account.CreateInput{Name: "Baru", ParentID: &w2.ID}); !errors.Is(err, account.ErrAccountNotEmpty) {
		t.Errorf("non-empty parent: %v", err)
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
// balance and succeed (the FK key-share on the parent would still delay the insert, so the wait alone proves nothing).
func TestCreate_PocketWaitsForParentLock(t *testing.T) {
	for _, tc := range []struct {
		name   string
		commit bool
	}{{"commit makes the parent non-empty", true}, {"rollback lets it create", false}} {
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

			done := make(chan error, 1)
			go func() {
				_, err := svc.Create(ctx, uid, account.CreateInput{Name: "Liburan", ParentID: &w.ID})
				done <- err
			}()
			select {
			case err := <-done:
				t.Fatalf("Create returned while the parent row was locked: %v", err)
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
			case err := <-done:
				if tc.commit && !errors.Is(err, account.ErrAccountNotEmpty) {
					t.Fatalf("Create after commit: err = %v, want ErrAccountNotEmpty", err)
				}
				if !tc.commit && err != nil {
					t.Fatalf("Create after rollback: %v", err)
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
