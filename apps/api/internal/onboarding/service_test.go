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
