package auth_test

import (
	"context"
	"errors"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

func ptr(s string) *string { return &s }

func (f *fixture) count(t *testing.T, table string, userID uuid.UUID) int {
	t.Helper()
	col := "user_id"
	if table == "users" {
		col = "id"
	}
	var n int
	if err := f.pool.QueryRow(context.Background(),
		`SELECT count(*) FROM `+table+` WHERE `+col+` = $1`, userID).Scan(&n); err != nil {
		t.Fatal(err)
	}
	return n
}

var deleteTables = []string{"users", "refresh_tokens", "password_reset_otps"}

// TC-API-007
func TestDelete_RemovesOnlyThatUser(t *testing.T) {
	f := newFixture(t)
	m := f.withMailer()
	a := f.register(t, "a@mail.com", auth.ClientWeb)
	b := f.register(t, "b@mail.com", auth.ClientWeb)
	f.requestCode(t, m, "a@mail.com")
	f.requestCode(t, m, "b@mail.com")
	before := map[string]int{}
	for _, tbl := range deleteTables {
		if f.count(t, tbl, a.User.ID) == 0 || f.count(t, tbl, b.User.ID) == 0 {
			t.Fatalf("seed: no %s rows", tbl)
		}
		before[tbl] = f.count(t, tbl, b.User.ID)
	}

	if err := f.svc.DeleteAccount(context.Background(), a.User.ID, auth.DeleteInput{Password: ptr(goodPassword)}); err != nil {
		t.Fatal(err)
	}

	for _, tbl := range deleteTables {
		if n := f.count(t, tbl, a.User.ID); n != 0 {
			t.Errorf("%s rows of A = %d, want 0", tbl, n)
		}
		if n := f.count(t, tbl, b.User.ID); n != before[tbl] {
			t.Errorf("%s rows of B = %d, want %d", tbl, n, before[tbl])
		}
	}
	var n int
	if err := f.pool.QueryRow(context.Background(),
		`SELECT count(*) FROM audit_log WHERE action = 'ACCOUNT_DELETED' AND user_id IS NULL AND entity = 'user' AND entity_id = $1`,
		a.User.ID).Scan(&n); err != nil {
		t.Fatal(err)
	}
	var all int
	if err := f.pool.QueryRow(context.Background(),
		`SELECT count(*) FROM audit_log WHERE action = 'ACCOUNT_DELETED'`).Scan(&all); err != nil {
		t.Fatal(err)
	}
	if n != 1 || all != 1 {
		t.Fatalf("ACCOUNT_DELETED rows: matching = %d, all = %d, want 1 and 1", n, all)
	}
}

func TestDelete_WrongPasswordKeepsUser(t *testing.T) {
	f := newFixture(t)
	s := f.register(t, "a@mail.com", auth.ClientWeb)
	err := f.svc.DeleteAccount(context.Background(), s.User.ID, auth.DeleteInput{Password: ptr("not the password 1")})
	if !errors.Is(err, auth.ErrInvalidCredentials) {
		t.Fatalf("err = %v", err)
	}
	if f.count(t, "users", s.User.ID) != 1 {
		t.Fatal("user deleted")
	}
}

func assertRequired(t *testing.T, err error, field string) {
	t.Helper()
	var ve *auth.ValidationError
	if !errors.As(err, &ve) || len(ve.Fields) != 1 || ve.Fields[0] != (auth.FieldError{Field: field, Code: "REQUIRED"}) {
		t.Fatalf("err = %v, want %s REQUIRED", err, field)
	}
}

func TestDelete_PasswordUserNeedsPassword(t *testing.T) {
	f := newFixture(t)
	s := f.register(t, "a@mail.com", auth.ClientWeb)
	// Also linked to Google: the password is still required.
	f.withGoogle(fakeVerifier{"tok": {Sub: "sub-1", Email: "a@mail.com", IssuedAt: *f.now}})
	if _, err := f.svc.GoogleSignIn(context.Background(), "tok", "", auth.ClientWeb, ""); err != nil {
		t.Fatal(err)
	}
	// Linking cleared the password; set a new one.
	if err := f.svc.SetPassword(context.Background(), s.User.ID, nil, goodPassword); err != nil {
		t.Fatal(err)
	}
	for _, in := range []auth.DeleteInput{{}, {Password: ptr("")}, {GoogleIDToken: ptr("tok")}} {
		assertRequired(t, f.svc.DeleteAccount(context.Background(), s.User.ID, in), "password")
	}
	if f.count(t, "users", s.User.ID) != 1 {
		t.Fatal("user deleted")
	}
}

func TestDelete_DemoRestricted(t *testing.T) {
	f := newFixture(t)
	s := f.register(t, "a@mail.com", auth.ClientWeb)
	if _, err := f.pool.Exec(context.Background(),
		`UPDATE users SET is_demo = true, demo_expires_at = $2 WHERE id = $1`, s.User.ID, f.now.Add(time.Hour)); err != nil {
		t.Fatal(err)
	}
	err := f.svc.DeleteAccount(context.Background(), s.User.ID, auth.DeleteInput{Password: ptr(goodPassword)})
	if !errors.Is(err, auth.ErrDemoRestricted) {
		t.Fatalf("err = %v", err)
	}
}

func TestDelete_UnknownUser(t *testing.T) {
	f := newFixture(t)
	err := f.svc.DeleteAccount(context.Background(), uuid.New(), auth.DeleteInput{Password: ptr(goodPassword)})
	if !errors.Is(err, auth.ErrUnauthenticated) {
		t.Fatalf("err = %v", err)
	}
}

// googleOnly creates a Google-only user through sign-in and returns its id.
func (f *fixture) googleOnly(t *testing.T, ids fakeVerifier) uuid.UUID {
	t.Helper()
	ids["signin"] = auth.GoogleIdentity{Sub: "sub-1", Email: "g@mail.com", IssuedAt: *f.now}
	f.withGoogle(ids)
	s, err := f.svc.GoogleSignIn(context.Background(), "signin", "", auth.ClientWeb, "")
	if err != nil {
		t.Fatal(err)
	}
	return s.User.ID
}

func TestDelete_GoogleOnly(t *testing.T) {
	f := newFixture(t)
	now := *f.now
	id := f.googleOnly(t, fakeVerifier{
		"fresh":  {Sub: "sub-1", Email: "g@mail.com", IssuedAt: now.Add(-4 * time.Minute)},
		"old":    {Sub: "sub-1", Email: "g@mail.com", IssuedAt: now.Add(-6 * time.Minute)},
		"future": {Sub: "sub-1", Email: "g@mail.com", IssuedAt: now.Add(2 * time.Minute)},
		"other":  {Sub: "sub-2", Email: "g@mail.com", IssuedAt: now},
	})

	for _, in := range []auth.DeleteInput{{}, {GoogleIDToken: ptr("")}, {Password: ptr(goodPassword)}} {
		assertRequired(t, f.svc.DeleteAccount(context.Background(), id, in), "googleIdToken")
	}
	for _, tok := range []string{"old", "future", "other", "unknown"} {
		err := f.svc.DeleteAccount(context.Background(), id, auth.DeleteInput{GoogleIDToken: ptr(tok)})
		if !errors.Is(err, auth.ErrInvalidCredentials) {
			t.Fatalf("%s: err = %v", tok, err)
		}
	}
	if f.count(t, "users", id) != 1 {
		t.Fatal("user deleted by a rejected token")
	}

	if err := f.svc.DeleteAccount(context.Background(), id, auth.DeleteInput{GoogleIDToken: ptr("fresh")}); err != nil {
		t.Fatal(err)
	}
	if f.count(t, "users", id) != 0 {
		t.Fatal("user kept")
	}
}

func TestDelete_GoogleOnlyWithoutVerifier(t *testing.T) {
	f := newFixture(t)
	id := f.googleOnly(t, fakeVerifier{})
	f.svc.WithGoogle(nil)
	err := f.svc.DeleteAccount(context.Background(), id, auth.DeleteInput{GoogleIDToken: ptr("signin")})
	if !errors.Is(err, auth.ErrInvalidCredentials) {
		t.Fatalf("err = %v", err)
	}
}

func TestDelete_ConcurrentDoubleDelete(t *testing.T) {
	f := newFixture(t)
	s := f.register(t, "a@mail.com", auth.ClientWeb)
	errs := make([]error, 2)
	var wg sync.WaitGroup
	for i := range errs {
		wg.Add(1)
		go func() {
			defer wg.Done()
			errs[i] = f.svc.DeleteAccount(context.Background(), s.User.ID, auth.DeleteInput{Password: ptr(goodPassword)})
		}()
	}
	wg.Wait()
	var ok, unauth int
	for _, err := range errs {
		switch {
		case err == nil:
			ok++
		case errors.Is(err, auth.ErrUnauthenticated):
			unauth++
		default:
			t.Fatalf("unexpected error: %v", err)
		}
	}
	if ok != 1 || unauth != 1 {
		t.Fatalf("nil = %d, ErrUnauthenticated = %d, want 1 and 1 (%v)", ok, unauth, errs)
	}
	var rows int
	if err := f.pool.QueryRow(context.Background(),
		`SELECT count(*) FROM audit_log WHERE action = 'ACCOUNT_DELETED'`).Scan(&rows); err != nil || rows != 1 {
		t.Fatalf("ACCOUNT_DELETED rows = %d, %v, want 1", rows, err)
	}
}

// Deleting a user who has journals must pass the append-only triggers (INV-6) and take every row with it.
func TestDelete_RemovesJournalsPostingsAndKeys(t *testing.T) {
	f := newFixture(t)
	ctx := context.Background()
	u := f.register(t, "a@mail.com", auth.ClientWeb)
	var acc uuid.UUID
	if err := f.pool.QueryRow(ctx, `INSERT INTO accounts (user_id, name, type, institution_name, currency, is_budgeted)
		VALUES ($1, 'Utama', 'BANK', 'Bank', 'IDR', true) RETURNING id`, u.User.ID).Scan(&acc); err != nil {
		t.Fatal(err)
	}
	hash, err := idempotency.Hash("POST", "/journals/income", "x")
	if err != nil {
		t.Fatal(err)
	}
	_, err = ledger.NewService(f.pool, time.Now).Income(ctx, u.User.ID, idempotency.Key{ID: uuid.New(), Hash: hash},
		ledger.EntryInput{AccountID: acc, AmountMinor: 10_000, OccurredAt: time.Now()})
	if err != nil {
		t.Fatal(err)
	}
	for _, tbl := range []string{"journal_entries", "postings", "idempotency_keys"} {
		if f.count(t, tbl, u.User.ID) == 0 {
			t.Fatalf("seed: no %s rows", tbl)
		}
	}

	if err := f.svc.DeleteAccount(ctx, u.User.ID, auth.DeleteInput{Password: ptr(goodPassword)}); err != nil {
		t.Fatal(err)
	}
	for _, tbl := range []string{"journal_entries", "postings", "idempotency_keys", "accounts", "account_envelope_balances", "envelopes"} {
		if n := f.count(t, tbl, u.User.ID); n != 0 {
			t.Errorf("%s rows left = %d", tbl, n)
		}
	}
}

// The ledger takes an account lock, then needs the user row (foreign key); deleting the user must not
// take the user row first in a way that waits for that account lock, or the two deadlock (HANDOFF, TKT-08 notes).
func TestDelete_DoesNotDeadlockWithAPostingInFlight(t *testing.T) {
	f := newFixture(t)
	ctx, cancel := context.WithTimeout(context.Background(), 20*time.Second)
	defer cancel()
	u := f.register(t, "a@mail.com", auth.ClientWeb)
	var acc uuid.UUID
	if err := f.pool.QueryRow(ctx, `INSERT INTO accounts (user_id, name, type, institution_name, currency, is_budgeted)
		VALUES ($1, 'Utama', 'BANK', 'Bank', 'IDR', false) RETURNING id`, u.User.ID).Scan(&acc); err != nil {
		t.Fatal(err)
	}

	posting, err := f.pool.Begin(ctx) // a ledger write that holds the account lock
	if err != nil {
		t.Fatal(err)
	}
	defer func() { _ = posting.Rollback(ctx) }()
	if _, err := posting.Exec(ctx, `SELECT id FROM accounts WHERE id = $1 FOR UPDATE`, acc); err != nil {
		t.Fatal(err)
	}

	deleted := make(chan error, 1)
	go func() { deleted <- f.svc.DeleteAccount(ctx, u.User.ID, auth.DeleteInput{Password: ptr(goodPassword)}) }()
	time.Sleep(300 * time.Millisecond) // the delete is now waiting

	// The journal's foreign key to the user row is where the ledger meets the delete.
	if _, err := posting.Exec(ctx, `INSERT INTO journal_entries (user_id, type, occurred_at) VALUES ($1, 'INCOME', now())`, u.User.ID); err != nil {
		t.Fatalf("posting while a delete waits: %v", err)
	}
	if err := posting.Commit(ctx); err != nil {
		t.Fatal(err)
	}
	if err := <-deleted; err != nil {
		t.Fatalf("DeleteAccount: %v", err)
	}
	if f.count(t, "users", u.User.ID) != 0 || f.count(t, "journal_entries", u.User.ID) != 0 {
		t.Error("the user or its journal is left")
	}
}
