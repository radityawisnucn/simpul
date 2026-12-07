package auth

import (
	"context"
	"crypto"
	"crypto/rand"
	"crypto/rsa"
	"encoding/json"
	"errors"
	"reflect"
	"testing"
	"time"

	"github.com/coreos/go-oidc/v3/oidc"
	"github.com/go-jose/go-jose/v4"
)

func must(t *testing.T, err error) {
	t.Helper()
	if err != nil {
		t.Fatal(err)
	}
}

const testClientID = "web-client.apps.googleusercontent.com"

func newTestKey(t *testing.T) *rsa.PrivateKey {
	t.Helper()
	k, err := rsa.GenerateKey(rand.Reader, 2048)
	must(t, err)
	return k
}

func signToken(t *testing.T, key *rsa.PrivateKey, claims map[string]any) string {
	t.Helper()
	signer, err := jose.NewSigner(jose.SigningKey{Algorithm: jose.RS256, Key: key}, nil)
	must(t, err)
	payload, err := json.Marshal(claims)
	must(t, err)
	obj, err := signer.Sign(payload)
	must(t, err)
	s, err := obj.CompactSerialize()
	must(t, err)
	return s
}

func validClaims() map[string]any {
	return map[string]any{
		"iss":            "https://accounts.google.com",
		"aud":            testClientID,
		"sub":            "1234567890",
		"email":          "Ada@Example.com",
		"email_verified": true,
		"name":           "Ada",
		"exp":            time.Now().Add(time.Hour).Unix(),
		"iat":            time.Now().Unix(),
	}
}

func TestGoogleVerifier(t *testing.T) {
	key := newTestKey(t)
	v := NewGoogleVerifier([]string{"other-client", testClientID}, &oidc.StaticKeySet{PublicKeys: []crypto.PublicKey{&key.PublicKey}})

	t.Run("valid with both issuer forms", func(t *testing.T) {
		for _, iss := range []string{"https://accounts.google.com", "accounts.google.com"} {
			c := validClaims()
			c["iss"] = iss
			iat := time.Now().Add(-90 * time.Second).Truncate(time.Second)
			c["iat"] = iat.Unix()
			id, err := v.Verify(context.Background(), signToken(t, key, c))
			must(t, err)
			if !id.IssuedAt.Equal(iat) {
				t.Fatalf("IssuedAt = %v, want %v", id.IssuedAt, iat)
			}
			id.IssuedAt = time.Time{}
			if want := (GoogleIdentity{Sub: "1234567890", Email: "ada@example.com", Name: "Ada"}); !reflect.DeepEqual(id, want) {
				t.Fatalf("got %+v want %+v", id, want)
			}
		}
	})

	t.Run("audience list containing a client id", func(t *testing.T) {
		c := validClaims()
		c["aud"] = []string{"x", testClientID}
		_, err := v.Verify(context.Background(), signToken(t, key, c))
		must(t, err)
	})

	rejects := map[string]func(c map[string]any){
		"wrong audience":   func(c map[string]any) { c["aud"] = "someone-else" },
		"unverified email": func(c map[string]any) { c["email_verified"] = false },
		"missing email":    func(c map[string]any) { delete(c, "email") },
		"expired":          func(c map[string]any) { c["exp"] = time.Now().Add(-time.Hour).Unix() },
		"other issuer":     func(c map[string]any) { c["iss"] = "https://evil.example.com" },
	}
	for name, mutate := range rejects {
		t.Run(name, func(t *testing.T) {
			c := validClaims()
			mutate(c)
			_, err := v.Verify(context.Background(), signToken(t, key, c))
			if !errors.Is(err, ErrInvalidCredentials) {
				t.Fatalf("want ErrInvalidCredentials, got %v", err)
			}
		})
	}

	t.Run("signed by another key", func(t *testing.T) {
		_, err := v.Verify(context.Background(), signToken(t, newTestKey(t), validClaims()))
		if !errors.Is(err, ErrInvalidCredentials) {
			t.Fatalf("want ErrInvalidCredentials, got %v", err)
		}
	})

	t.Run("garbage token", func(t *testing.T) {
		_, err := v.Verify(context.Background(), "not-a-jwt")
		if !errors.Is(err, ErrInvalidCredentials) {
			t.Fatalf("want ErrInvalidCredentials, got %v", err)
		}
	})

	t.Run("no client ids rejects everything", func(t *testing.T) {
		empty := NewGoogleVerifier(nil, &oidc.StaticKeySet{PublicKeys: []crypto.PublicKey{&key.PublicKey}})
		_, err := empty.Verify(context.Background(), signToken(t, key, validClaims()))
		if !errors.Is(err, ErrInvalidCredentials) {
			t.Fatalf("want ErrInvalidCredentials, got %v", err)
		}
	})
}
