package auth_test

import (
	"context"
	"testing"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
)

func (f *fixture) rows(t *testing.T, query string, args ...any) int {
	t.Helper()
	var n int
	if err := f.pool.QueryRow(context.Background(), query, args...).Scan(&n); err != nil {
		t.Fatal(err)
	}
	return n
}

// Spec 8.6: reset OTPs go 24 hours after they expire.
func TestPurgeResetOTPs_DeletesOnlyThoseExpiredMoreThanADayAgo(t *testing.T) {
	f := newFixture(t)
	u := f.register(t, "otp@mail.com", auth.ClientAndroid).User
	for _, expires := range []time.Duration{-(24*time.Hour + time.Minute), -(24*time.Hour - time.Minute), time.Hour} {
		if _, err := f.pool.Exec(context.Background(),
			`INSERT INTO password_reset_otps (user_id, code_hash, expires_at) VALUES ($1, repeat('a', 64), $2)`,
			u.ID, f.now.Add(expires)); err != nil {
			t.Fatal(err)
		}
	}
	n, err := f.svc.PurgeResetOTPs(context.Background())
	if err != nil || n != 1 {
		t.Fatalf("PurgeResetOTPs = %d, %v, want 1", n, err)
	}
	if left := f.rows(t, `SELECT count(*) FROM password_reset_otps`); left != 2 {
		t.Fatalf("%d OTPs left, want 2", left)
	}
}

// Spec 8.6: refresh tokens go 7 days after they expire or are revoked; reuse detection needs the
// recent ones, so a token that is only a few days past is kept.
func TestPurgeRefreshTokens_DeletesSevenDaysAfterExpiryOrRevocation(t *testing.T) {
	f := newFixture(t)
	u := f.register(t, "tok@mail.com", auth.ClientAndroid).User
	if _, err := f.pool.Exec(context.Background(), `DELETE FROM refresh_tokens WHERE user_id = $1`, u.ID); err != nil { // the login token is not under test
		t.Fatal(err)
	}
	add := func(expires time.Duration, revoked *time.Duration) {
		t.Helper()
		var revokedAt *time.Time
		if revoked != nil {
			r := f.now.Add(*revoked)
			revokedAt = &r
		}
		if _, err := f.pool.Exec(context.Background(),
			`INSERT INTO refresh_tokens (user_id, family_id, token_hash, client, expires_at, revoked_at)
			 VALUES ($1, gen_random_uuid(), md5(random()::text) || md5(random()::text), 'android', $2, $3)`,
			u.ID, f.now.Add(expires), revokedAt); err != nil {
			t.Fatal(err)
		}
	}
	old, recent := -(7*oneDay + time.Minute), -(7*oneDay - time.Minute)
	add(old, nil)           // expired 7 days and a minute ago: deleted
	add(recent, nil)        // expired 7 days less a minute ago: kept
	add(30*oneDay, &old)    // revoked 7 days and a minute ago, still unexpired: deleted
	add(30*oneDay, &recent) // revoked 7 days less a minute ago: kept
	add(30*oneDay, nil)     // live: kept
	n, err := f.svc.PurgeRefreshTokens(context.Background())
	if err != nil || n != 2 {
		t.Fatalf("PurgeRefreshTokens = %d, %v, want 2", n, err)
	}
	if left := f.rows(t, `SELECT count(*) FROM refresh_tokens WHERE user_id = $1`, u.ID); left != 3 {
		t.Fatalf("%d tokens left, want 3", left)
	}
}

// Spec 8.6: the audit log is kept 180 days, rows without a user (ACCOUNT_DELETED) included.
func TestPurgeAudit_DeletesRowsOlderThan180Days(t *testing.T) {
	f := newFixture(t)
	u := f.register(t, "aud@mail.com", auth.ClientAndroid).User
	for _, row := range []struct {
		user *uuid.UUID
		age  time.Duration
	}{{nil, 180*oneDay + time.Minute}, {&u.ID, 180*oneDay + time.Minute}, {&u.ID, 180*oneDay - time.Minute}, {nil, oneDay}} {
		if _, err := f.pool.Exec(context.Background(),
			`INSERT INTO audit_log (user_id, action, created_at) VALUES ($1, 'PASSWORD_RESET', $2)`,
			row.user, f.now.Add(-row.age)); err != nil {
			t.Fatal(err)
		}
	}
	n, err := f.svc.PurgeAudit(context.Background())
	if err != nil || n != 2 {
		t.Fatalf("PurgeAudit = %d, %v, want 2", n, err)
	}
	if left := f.rows(t, `SELECT count(*) FROM audit_log WHERE action = 'PASSWORD_RESET'`); left != 2 {
		t.Fatalf("%d audit rows left, want 2", left)
	}
}

const oneDay = 24 * time.Hour
