package httpapi_test

import (
	"bytes"
	"context"
	"log/slog"
	"net/http"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/httpapi"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

// Values that must never reach a log line (CLAUDE.md: no emails, tokens, OTPs or passwords in logs).
const (
	leakEmail    = "leak.sentinel@example.com"
	leakPassword = "S3ntinelPassw0rd-xyz"
	leakCode     = "654321"
	leakToken    = "sentinel-token-abc"
)

type syncBuffer struct {
	mu sync.Mutex
	b  bytes.Buffer
}

func (s *syncBuffer) Write(p []byte) (int, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.b.Write(p)
}
func (s *syncBuffer) String() string { s.mu.Lock(); defer s.mu.Unlock(); return s.b.String() }

func debugLogger(buf *syncBuffer) *slog.Logger {
	return slog.New(slog.NewJSONHandler(buf, &slog.HandlerOptions{Level: slog.LevelDebug}))
}

func assertNoLeaks(t *testing.T, logs string) {
	t.Helper()
	for _, secret := range []string{leakEmail, leakPassword, leakCode, leakToken, strings.ToUpper(leakEmail)} {
		if strings.Contains(logs, secret) {
			t.Errorf("log holds %q:\n%s", secret, logs)
		}
	}
}

func TestLogs_AuthFlowsNeverContainSecrets(t *testing.T) {
	var buf syncBuffer
	log := debugLogger(&buf)
	pool := testdb.New(t)
	now := time.Now
	tokens := auth.NewTokens([]byte("test-secret-test-secret-test-secret"), now)
	svc := auth.NewService(pool, tokens, now).WithMailer(&fakeMailer{}).WithLogger(log)
	r := httpapi.NewRouter(httpapi.Deps{
		Logger: log, AppOrigin: appOrigin, Ready: func(context.Context) error { return nil },
		Auth: svc, Tokens: tokens,
	})
	android := []string{"X-Client", "android"}
	post := func(path, body string) { send(r, http.MethodPost, "/api/v1"+path, body, android...) }

	post("/auth/register", `{"email":"`+leakEmail+`","password":"`+leakPassword+`","displayName":"Rani"}`)
	post("/auth/login", `{"email":"`+leakEmail+`","password":"wrong-`+leakPassword+`"}`)
	post("/auth/password/forgot", `{"email":"`+leakEmail+`"}`)
	post("/auth/password/reset", `{"email":"`+leakEmail+`","code":"`+leakCode+`","newPassword":"`+leakPassword+`"}`)
	// Malformed bodies: the binder error text can quote the offending value.
	post("/auth/login", `{"email":5,"password":"`+leakPassword+`"}`)
	post("/auth/register", `{"email":"`+leakEmail+`","password":"`+leakPassword+`","displayName":{"x":"`+leakEmail+`"}}`)
	post("/auth/login", `{"email":"`+leakEmail+`","password":`)
	send(r, http.MethodGet, "/api/v1/accounts?email="+leakEmail+"&token="+leakToken, "", "Authorization", "Bearer "+leakToken)

	if buf.String() == "" {
		t.Fatal("nothing was logged, the test is not looking at anything")
	}
	assertNoLeaks(t, buf.String())
}

// panicAuth panics with a message that holds user data, as a service bug could.
type panicAuth struct{ httpapi.AuthService }

func (panicAuth) Me(context.Context, uuid.UUID) (auth.Profile, error) {
	panic("boom for " + leakEmail)
}

func TestLogs_PanicValueIsNotLogged(t *testing.T) {
	var buf syncBuffer
	r := httpapi.NewRouter(httpapi.Deps{
		Logger: debugLogger(&buf), AppOrigin: appOrigin, Ready: func(context.Context) error { return nil },
		Auth: panicAuth{}, Tokens: stubTokens{},
	})
	w := send(r, http.MethodGet, "/api/v1/auth/me", "", "Authorization", "Bearer user-a")
	if w.Code != http.StatusInternalServerError || decode(t, w)["code"] != "INTERNAL" {
		t.Fatalf("status %d %s", w.Code, w.Body)
	}
	if !strings.Contains(buf.String(), `"msg":"panic"`) {
		t.Fatalf("panic was not logged:\n%s", buf.String())
	}
	assertNoLeaks(t, buf.String())
}

func TestLogs_AccessLogHasOnlyRequestFacts(t *testing.T) {
	var buf syncBuffer
	r := httpapi.NewRouter(httpapi.Deps{Logger: debugLogger(&buf), AppOrigin: appOrigin, Ready: func(context.Context) error { return nil }})
	send(r, http.MethodGet, "/api/v1/health/live?email="+leakEmail, "", "Authorization", "Bearer "+leakToken, "X-Request-Id", "req-1")
	line := buf.String()
	for _, want := range []string{`"msg":"request"`, `"method":"GET"`, `"path":"/api/v1/health/live"`, `"status":200`, `"requestId":"req-1"`} {
		if !strings.Contains(line, want) {
			t.Errorf("access log lacks %s:\n%s", want, line)
		}
	}
	assertNoLeaks(t, line)
}

// onboardedAuth lets a stub token reach the parameter binder of an onboarded route.
type onboardedAuth struct{ httpapi.AuthService }

func (onboardedAuth) Me(context.Context, uuid.UUID) (auth.Profile, error) {
	return auth.Profile{Role: "USER", IsOnboarded: true}, nil
}

// The binder's error text quotes the rejected value ("parsing time \"...\""), so it stays out of the log.
func TestLogs_RejectedQueryValueIsNotLogged(t *testing.T) {
	var buf syncBuffer
	r := httpapi.NewRouter(httpapi.Deps{
		Logger: debugLogger(&buf), AppOrigin: appOrigin, Ready: func(context.Context) error { return nil },
		Auth: onboardedAuth{}, Tokens: stubTokens{},
	})
	w := send(r, http.MethodGet, "/api/v1/journals?from="+leakEmail, "", "Authorization", "Bearer user-a", "X-Client", "android")
	if w.Code != http.StatusBadRequest {
		t.Fatalf("status %d %s", w.Code, w.Body)
	}
	if !strings.Contains(buf.String(), "invalid request") {
		t.Fatalf("rejection was not logged:\n%s", buf.String())
	}
	assertNoLeaks(t, buf.String())
}
