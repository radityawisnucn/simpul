package httpapi_test

import (
	"context"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
)

// fakeGoogle treats the ID token as a key into its identities.
type fakeGoogle map[string]auth.GoogleIdentity

func (f fakeGoogle) Verify(_ context.Context, tok string) (auth.GoogleIdentity, error) {
	id, ok := f[tok]
	if !ok {
		return auth.GoogleIdentity{}, auth.ErrInvalidCredentials
	}
	return id, nil
}

const googleBody = `{"idToken":"good"}`

func TestGoogle_WebSetsCookieAndAndroidReturnsRefreshToken(t *testing.T) {
	e := newAuthEnv(t, true)
	web := send(e.r, http.MethodPost, "/api/v1/auth/google", googleBody, "X-Client", "web")
	if web.Code != http.StatusOK {
		t.Fatalf("web: %d %s", web.Code, web.Body)
	}
	if _, ok := decode(t, web)["refreshToken"]; ok {
		t.Fatalf("web body has refreshToken: %s", web.Body)
	}
	if got := web.Header().Get("Cache-Control"); got != "no-store" {
		t.Fatalf("Cache-Control = %q, want no-store", got)
	}
	if refreshCookie(t, web).Value == "" {
		t.Fatal("empty cookie value")
	}

	and := send(e.r, http.MethodPost, "/api/v1/auth/google", googleBody, "X-Client", "android")
	if and.Code != http.StatusOK {
		t.Fatalf("android: %d %s", and.Code, and.Body)
	}
	b := decode(t, and)
	if b["refreshToken"] == nil || b["user"].(map[string]any)["hasGoogle"] != true {
		t.Fatalf("body = %v", b)
	}
	if sc := and.Header().Get("Set-Cookie"); sc != "" {
		t.Fatalf("android got Set-Cookie %q", sc)
	}
}

func TestGoogle_BadToken(t *testing.T) {
	e := newAuthEnv(t, true)
	wantProblem(t, send(e.r, http.MethodPost, "/api/v1/auth/google", `{"idToken":"nope"}`, "X-Client", "android"),
		http.StatusUnauthorized, "INVALID_CREDENTIALS")
}

func TestGoogle_EmptyToken(t *testing.T) {
	e := newAuthEnv(t, true)
	w := send(e.r, http.MethodPost, "/api/v1/auth/google", `{"idToken":""}`, "X-Client", "android")
	if w.Code >= 500 {
		t.Fatalf("empty idToken gave %d %s", w.Code, w.Body)
	}
	wantProblem(t, w, http.StatusUnauthorized, "INVALID_CREDENTIALS")
}

func TestPasswordChange(t *testing.T) {
	e := newAuthEnv(t, true)
	change := func(access, body string) *httptest.ResponseRecorder {
		return send(e.r, http.MethodPost, "/api/v1/auth/password/change", body, "Authorization", "Bearer "+access)
	}

	t.Run("demo is restricted", func(t *testing.T) {
		demo := decode(t, send(e.r, http.MethodPost, "/api/v1/auth/demo", "", "X-Client", "android"))
		wantProblem(t, change(demo["accessToken"].(string), `{"newPassword":"another long password 1"}`),
			http.StatusForbidden, "DEMO_RESTRICTED")
	})

	t.Run("google-only user sets a first password", func(t *testing.T) {
		g := decode(t, send(e.r, http.MethodPost, "/api/v1/auth/google", googleBody, "X-Client", "android"))
		w := change(g["accessToken"].(string), `{"newPassword":"another long password 1"}`)
		if w.Code != http.StatusNoContent {
			t.Fatalf("%d %s", w.Code, w.Body)
		}
		if got := w.Header().Get("Cache-Control"); got != "no-store" {
			t.Fatalf("Cache-Control = %q, want no-store", got)
		}
		w = send(e.r, http.MethodPost, "/api/v1/auth/login", `{"email":"g@mail.com","password":"another long password 1"}`, "X-Client", "android")
		if w.Code != http.StatusOK {
			t.Fatalf("login: %d %s", w.Code, w.Body)
		}
	})

	t.Run("user with password must send current", func(t *testing.T) {
		reg := decode(t, send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "android"))
		access := reg["accessToken"].(string)
		for _, body := range []string{`{"newPassword":"another long password 1"}`, `{"currentPassword":"","newPassword":"another long password 1"}`} {
			p := wantProblem(t, change(access, body), http.StatusBadRequest, "VALIDATION_FAILED")
			errs := p["errors"].([]any)
			f := errs[0].(map[string]any)
			if len(errs) != 1 || f["field"] != "currentPassword" || f["code"] != "REQUIRED" {
				t.Fatalf("errors = %v", errs)
			}
		}
		wantProblem(t, change(access, `{"currentPassword":"wrong wrong wrong","newPassword":"another long password 1"}`),
			http.StatusUnauthorized, "INVALID_CREDENTIALS")
		if w := change(access, `{"currentPassword":"`+testPassword+`","newPassword":"another long password 1"}`); w.Code != http.StatusNoContent {
			t.Fatalf("%d %s", w.Code, w.Body)
		}
	})

	t.Run("needs bearer", func(t *testing.T) {
		wantProblem(t, send(e.r, http.MethodPost, "/api/v1/auth/password/change", `{"newPassword":"x"}`),
			http.StatusUnauthorized, "UNAUTHENTICATED")
	})
}
