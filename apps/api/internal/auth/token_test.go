package auth

import (
	"errors"
	"regexp"
	"testing"
	"time"

	"github.com/golang-jwt/jwt/v5"
	"github.com/google/uuid"
)

var secret = []byte("0123456789abcdef0123456789abcdef")

func fixedNow(at time.Time) func() time.Time { return func() time.Time { return at } }

func TestAccessToken_RoundTrip(t *testing.T) {
	now := time.Date(2026, 12, 4, 10, 0, 0, 0, time.UTC)
	tk := NewTokens(secret, fixedNow(now))
	id := uuid.New()
	s, exp, err := tk.IssueAccess(id)
	if err != nil {
		t.Fatal(err)
	}
	if !exp.Equal(now.Add(AccessTTL)) {
		t.Fatalf("exp = %v", exp)
	}
	got, err := tk.ParseAccess(s)
	if err != nil || got != id {
		t.Fatalf("got %v err %v", got, err)
	}
}

func TestAccessToken_Expired(t *testing.T) {
	now := time.Date(2026, 12, 4, 10, 0, 0, 0, time.UTC)
	s, _, _ := NewTokens(secret, fixedNow(now)).IssueAccess(uuid.New())
	late := NewTokens(secret, fixedNow(now.Add(AccessTTL+time.Second)))
	if _, err := late.ParseAccess(s); !errors.Is(err, ErrUnauthenticated) {
		t.Fatalf("err = %v", err)
	}
}

func TestAccessToken_RejectsOtherSecret(t *testing.T) {
	now := fixedNow(time.Now())
	s, _, _ := NewTokens(secret, now).IssueAccess(uuid.New())
	if _, err := NewTokens([]byte("another-secret-another-secret-xx"), now).ParseAccess(s); !errors.Is(err, ErrUnauthenticated) {
		t.Fatalf("err = %v", err)
	}
}

func signed(t *testing.T, m jwt.SigningMethod, key any, iss string) string {
	t.Helper()
	now := time.Now()
	s, err := jwt.NewWithClaims(m, jwt.RegisteredClaims{
		Subject: uuid.NewString(), Issuer: iss,
		IssuedAt: jwt.NewNumericDate(now), ExpiresAt: jwt.NewNumericDate(now.Add(time.Minute)),
	}).SignedString(key)
	if err != nil {
		t.Fatal(err)
	}
	return s
}

func signedSub(t *testing.T, sub string) string {
	t.Helper()
	now := time.Now()
	s, err := jwt.NewWithClaims(jwt.SigningMethodHS256, jwt.RegisteredClaims{
		Subject: sub, Issuer: "simpul",
		IssuedAt: jwt.NewNumericDate(now), ExpiresAt: jwt.NewNumericDate(now.Add(time.Minute)),
	}).SignedString(secret)
	if err != nil {
		t.Fatal(err)
	}
	return s
}

func TestAccessToken_RejectsForgeries(t *testing.T) {
	tk := NewTokens(secret, time.Now)
	cases := map[string]string{
		"HS512":        signed(t, jwt.SigningMethodHS512, secret, "simpul"),
		"alg none":     signed(t, jwt.SigningMethodNone, jwt.UnsafeAllowNoneSignatureType, "simpul"),
		"wrong issuer": signed(t, jwt.SigningMethodHS256, secret, "evil"),
		"nil subject":  signedSub(t, uuid.Nil.String()),
		"garbage":      "not-a-jwt",
		"empty":        "",
	}
	for name, s := range cases {
		if _, err := tk.ParseAccess(s); !errors.Is(err, ErrUnauthenticated) {
			t.Errorf("%s: err = %v", name, err)
		}
	}
}

func TestNewRefreshToken(t *testing.T) {
	raw, hash, err := NewRefreshToken()
	if err != nil {
		t.Fatal(err)
	}
	if !regexp.MustCompile(`^[A-Za-z0-9_-]{43}$`).MatchString(raw) {
		t.Fatalf("raw = %q", raw)
	}
	if !regexp.MustCompile(`^[0-9a-f]{64}$`).MatchString(hash) || hash != HashRefreshToken(raw) {
		t.Fatalf("hash = %q", hash)
	}
	raw2, _, _ := NewRefreshToken()
	if raw == raw2 {
		t.Fatal("tokens must differ")
	}
}
