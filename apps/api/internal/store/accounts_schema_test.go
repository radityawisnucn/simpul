package store_test

import (
	"context"
	"errors"
	"testing"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func insertUser(t *testing.T, pool *pgxpool.Pool, email string) uuid.UUID {
	t.Helper()
	var id uuid.UUID
	err := pool.QueryRow(context.Background(),
		`INSERT INTO users (email, password_hash, display_name) VALUES ($1, 'x', 'Test') RETURNING id`,
		email).Scan(&id)
	if err != nil {
		t.Fatalf("insert user: %v", err)
	}
	return id
}

type acct struct {
	user     uuid.UUID
	parent   *uuid.UUID
	name     string
	inst     string
	currency string
	budgeted bool
	archived bool
	balance  int64
	color    string
	typ      string
}

func newAcct(user uuid.UUID, name string) acct {
	return acct{user: user, name: name, inst: "BCA", currency: "IDR", budgeted: true, color: "#1F6FEB", typ: "BANK"}
}

func (a acct) insert(pool *pgxpool.Pool) (uuid.UUID, error) {
	var id uuid.UUID
	err := pool.QueryRow(context.Background(),
		`INSERT INTO accounts (user_id, parent_account_id, name, type, institution_name, currency,
		                       is_budgeted, is_archived, balance_minor, color)
		 VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10) RETURNING id`,
		a.user, a.parent, a.name, a.typ, a.inst, a.currency, a.budgeted, a.archived, a.balance, a.color).Scan(&id)
	return id, err
}

func mustInsert(t *testing.T, pool *pgxpool.Pool, a acct) uuid.UUID {
	t.Helper()
	id, err := a.insert(pool)
	if err != nil {
		t.Fatalf("insert account %q: %v", a.name, err)
	}
	return id
}

// wantPgErr asserts a PostgreSQL error with the given SQLSTATE and, when non-empty, constraint name.
func wantPgErr(t *testing.T, err error, code, constraint string) {
	t.Helper()
	var pgErr *pgconn.PgError
	if !errors.As(err, &pgErr) {
		t.Fatalf("got %v, want pg error %s %s", err, code, constraint)
	}
	if pgErr.Code != code {
		t.Fatalf("got code %s (%s), want %s", pgErr.Code, pgErr.Message, code)
	}
	if constraint != "" && pgErr.ConstraintName != constraint {
		t.Fatalf("got constraint %q, want %q", pgErr.ConstraintName, constraint)
	}
}

func TestAccountsSchema_PocketMustMatchWallet(t *testing.T) {
	pool := testdb.New(t)
	u := insertUser(t, pool, "a@example.com")
	other := insertUser(t, pool, "b@example.com")
	wallet := mustInsert(t, pool, newAcct(u, "Main"))

	cases := map[string]func(a *acct){
		"currency":   func(a *acct) { a.currency = "USD" },
		"budgeted":   func(a *acct) { a.budgeted = false },
		"other user": func(a *acct) { a.user = other },
	}
	for name, mutate := range cases {
		t.Run(name, func(t *testing.T) {
			p := newAcct(u, "Pocket")
			p.parent = &wallet
			mutate(&p)
			_, err := p.insert(pool)
			wantPgErr(t, err, "23503", "")
		})
	}

	p := newAcct(u, "Pocket")
	p.parent = &wallet
	mustInsert(t, pool, p)
}

func TestAccountsSchema_WalletFlagCascadesToPockets(t *testing.T) {
	pool := testdb.New(t)
	u := insertUser(t, pool, "a@example.com")
	wallet := mustInsert(t, pool, newAcct(u, "Main"))
	p := newAcct(u, "Pocket")
	p.parent = &wallet
	pocket := mustInsert(t, pool, p)

	if _, err := pool.Exec(context.Background(),
		`UPDATE accounts SET is_budgeted = false WHERE id = $1`, wallet); err != nil {
		t.Fatalf("flip wallet: %v", err)
	}
	var budgeted bool
	if err := pool.QueryRow(context.Background(),
		`SELECT is_budgeted FROM accounts WHERE id = $1`, pocket).Scan(&budgeted); err != nil {
		t.Fatal(err)
	}
	if budgeted {
		t.Fatal("pocket is_budgeted still true after wallet flag flipped")
	}
}

func TestAccountsSchema_NamesUnique(t *testing.T) {
	pool := testdb.New(t)
	u := insertUser(t, pool, "a@example.com")
	mustInsert(t, pool, newAcct(u, "Tabungan"))

	dup := newAcct(u, "tabungan")
	_, err := dup.insert(pool)
	wantPgErr(t, err, "23505", "ux_accounts_user_name")

	elsewhere := newAcct(u, "Tabungan")
	elsewhere.inst = "Mandiri"
	mustInsert(t, pool, elsewhere)

	w1 := mustInsert(t, pool, newAcct(u, "Main"))
	w2 := newAcct(u, "Main")
	w2.inst = "Jago"
	w2ID := mustInsert(t, pool, w2)

	p1 := newAcct(u, "Liburan")
	p1.parent = &w1
	mustInsert(t, pool, p1)
	p2 := newAcct(u, "Liburan")
	p2.parent = &w2ID
	mustInsert(t, pool, p2)

	p3 := newAcct(u, "LIBURAN")
	p3.parent = &w1
	_, err = p3.insert(pool)
	wantPgErr(t, err, "23505", "ux_accounts_pocket_name")

	// an archived account's name can be reused
	old := newAcct(u, "Lama")
	old.archived = true
	mustInsert(t, pool, old)
	mustInsert(t, pool, newAcct(u, "Lama"))
}

func TestAccountsSchema_Checks(t *testing.T) {
	pool := testdb.New(t)
	u := insertUser(t, pool, "a@example.com")

	cases := map[string]func(a *acct){
		"negative balance":      func(a *acct) { a.balance = -1 },
		"archived with balance": func(a *acct) { a.archived = true; a.balance = 100 },
		"malformed color":       func(a *acct) { a.color = "red" },
		"currency EUR":          func(a *acct) { a.currency = "EUR" },
		"type CARD":             func(a *acct) { a.typ = "CARD" },
		"blank name":            func(a *acct) { a.name = "   " },
	}
	for name, mutate := range cases {
		t.Run(name, func(t *testing.T) {
			a := newAcct(u, "Check")
			mutate(&a)
			_, err := a.insert(pool)
			wantPgErr(t, err, "23514", "")
		})
	}

	t.Run("self parent", func(t *testing.T) {
		id := mustInsert(t, pool, newAcct(u, "Self"))
		_, err := pool.Exec(context.Background(),
			`UPDATE accounts SET parent_account_id = id WHERE id = $1`, id)
		wantPgErr(t, err, "23514", "")
	})
}

func TestAccountsSchema_DeleteUserWithPockets(t *testing.T) {
	pool := testdb.New(t)
	u := insertUser(t, pool, "a@example.com")
	other := insertUser(t, pool, "b@example.com")
	mustInsert(t, pool, newAcct(other, "Keep"))

	wallet := mustInsert(t, pool, newAcct(u, "Main"))
	for _, n := range []string{"One", "Two"} {
		p := newAcct(u, n)
		p.parent = &wallet
		mustInsert(t, pool, p)
	}

	if _, err := pool.Exec(context.Background(), `DELETE FROM users WHERE id = $1`, u); err != nil {
		t.Fatalf("delete user: %v", err)
	}
	var mine, theirs int
	if err := pool.QueryRow(context.Background(),
		`SELECT count(*) FILTER (WHERE user_id = $1), count(*) FILTER (WHERE user_id = $2) FROM accounts`,
		u, other).Scan(&mine, &theirs); err != nil {
		t.Fatal(err)
	}
	if mine != 0 || theirs != 1 {
		t.Fatalf("accounts left: deleted user %d (want 0), other user %d (want 1)", mine, theirs)
	}
}
