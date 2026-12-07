package httpapi_test

import (
	"context"
	"net/http"
	"net/http/httptest"
	"regexp"
	"sync"
	"testing"

	"github.com/radityawisnucn/simpul/apps/api/internal/mail"
)

type fakeMailer struct {
	mu   sync.Mutex
	sent []mail.Message
}

func (m *fakeMailer) Send(_ context.Context, msg mail.Message) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.sent = append(m.sent, msg)
	return nil
}

var sixDigits = regexp.MustCompile(`\b\d{6}\b`)

func noStoreWant(t *testing.T, w interface{ Get(string) string }) {
	t.Helper()
	if got := w.Get("Cache-Control"); got != "no-store" {
		t.Fatalf("Cache-Control = %q, want no-store", got)
	}
}

func TestForgot_SameAnswerForKnownAndUnknownEmail(t *testing.T) {
	e := newAuthEnv(t, true)
	send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "android")

	known := send(e.r, http.MethodPost, "/api/v1/auth/password/forgot", `{"email":"user@mail.com"}`)
	unknown := send(e.r, http.MethodPost, "/api/v1/auth/password/forgot", `{"email":"nobody@mail.com"}`)
	if known.Code != http.StatusAccepted || unknown.Code != http.StatusAccepted {
		t.Fatalf("status = %d, %d", known.Code, unknown.Code)
	}
	if known.Body.String() != unknown.Body.String() || known.Body.Len() != 0 {
		t.Fatalf("bodies differ or not empty: %q vs %q", known.Body, unknown.Body)
	}
	for _, h := range []string{"Content-Type", "Cache-Control", "Content-Length"} {
		if known.Header().Get(h) != unknown.Header().Get(h) {
			t.Fatalf("header %s differs: %q vs %q", h, known.Header().Get(h), unknown.Header().Get(h))
		}
	}
	noStoreWant(t, known.Header())
	if len(e.mail.sent) != 1 {
		t.Fatalf("mails = %d, want 1", len(e.mail.sent))
	}
}

func TestForgot_MalformedEmail(t *testing.T) {
	e := newAuthEnv(t, true)
	w := send(e.r, http.MethodPost, "/api/v1/auth/password/forgot", `{"email":"not-an-email"}`)
	wantProblem(t, w, http.StatusBadRequest, "VALIDATION_FAILED")
	noStoreWant(t, w.Header())
}

func TestReset(t *testing.T) {
	e := newAuthEnv(t, true)
	send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "android")
	send(e.r, http.MethodPost, "/api/v1/auth/password/forgot", `{"email":"user@mail.com"}`)
	code := sixDigits.FindString(e.mail.sent[0].Text)
	if code == "" {
		t.Fatalf("no code in %q", e.mail.sent[0].Text)
	}
	const next = "brand new password 77"
	reset := func(code string) *httptest.ResponseRecorder {
		return send(e.r, http.MethodPost, "/api/v1/auth/password/reset",
			`{"email":"user@mail.com","code":"`+code+`","newPassword":"`+next+`"}`)
	}

	wrong := "000000"
	if code == wrong {
		wrong = "111111"
	}
	w := reset(wrong)
	wantProblem(t, w, http.StatusUnauthorized, "OTP_INVALID")
	noStoreWant(t, w.Header())

	w = reset(code)
	if w.Code != http.StatusNoContent {
		t.Fatalf("reset: %d %s", w.Code, w.Body)
	}
	noStoreWant(t, w.Header())
	w = send(e.r, http.MethodPost, "/api/v1/auth/login", `{"email":"user@mail.com","password":"`+next+`"}`, "X-Client", "android")
	if w.Code != http.StatusOK {
		t.Fatalf("login with new password: %d %s", w.Code, w.Body)
	}
}

func TestDeleteMe(t *testing.T) {
	e := newAuthEnv(t, true)
	del := func(access, body string, h ...string) *httptest.ResponseRecorder {
		return send(e.r, http.MethodDelete, "/api/v1/me", body, append([]string{"Authorization", "Bearer " + access}, h...)...)
	}

	t.Run("web clears the cookie and the old access token stops working", func(t *testing.T) {
		reg := decode(t, send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "web"))
		access := reg["accessToken"].(string)
		w := del(access, `{"password":"`+testPassword+`"}`, "X-Client", "web")
		if w.Code != http.StatusNoContent {
			t.Fatalf("%d %s", w.Code, w.Body)
		}
		noStoreWant(t, w.Header())
		if c := refreshCookie(t, w); c.Value != "" || c.MaxAge >= 0 {
			t.Fatalf("cookie not cleared: %+v", c)
		}
		wantProblem(t, send(e.r, http.MethodGet, "/api/v1/auth/me", "", "Authorization", "Bearer "+access),
			http.StatusUnauthorized, "UNAUTHENTICATED")
	})

	t.Run("android sets no cookie", func(t *testing.T) {
		reg := decode(t, send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "android"))
		w := del(reg["accessToken"].(string), `{"password":"`+testPassword+`"}`, "X-Client", "android")
		if w.Code != http.StatusNoContent || w.Header().Get("Set-Cookie") != "" {
			t.Fatalf("%d cookie=%q", w.Code, w.Header().Get("Set-Cookie"))
		}
	})

	t.Run("wrong password", func(t *testing.T) {
		reg := decode(t, send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "android"))
		access := reg["accessToken"].(string)
		wantProblem(t, del(access, `{"password":"nope nope nope nope"}`), http.StatusUnauthorized, "INVALID_CREDENTIALS")
		wantProblem(t, del(access, `{"password":""}`), http.StatusBadRequest, "VALIDATION_FAILED")
	})

	t.Run("demo is restricted", func(t *testing.T) {
		d := decode(t, send(e.r, http.MethodPost, "/api/v1/auth/demo", "", "X-Client", "android"))
		w := del(d["accessToken"].(string), `{"password":"whatever whatever"}`)
		wantProblem(t, w, http.StatusForbidden, "DEMO_RESTRICTED")
		noStoreWant(t, w.Header())
	})

	t.Run("no token", func(t *testing.T) {
		w := send(e.r, http.MethodDelete, "/api/v1/me", `{"password":"x"}`)
		wantProblem(t, w, http.StatusUnauthorized, "UNAUTHENTICATED")
		noStoreWant(t, w.Header())
	})
}
