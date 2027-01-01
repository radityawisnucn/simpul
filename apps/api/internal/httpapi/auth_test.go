package httpapi_test

import (
	"context"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"reflect"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/card"
	"github.com/radityawisnucn/simpul/apps/api/internal/catalog"
	"github.com/radityawisnucn/simpul/apps/api/internal/category"
	"github.com/radityawisnucn/simpul/apps/api/internal/demo"
	"github.com/radityawisnucn/simpul/apps/api/internal/envelope"
	"github.com/radityawisnucn/simpul/apps/api/internal/export"
	"github.com/radityawisnucn/simpul/apps/api/internal/fx"
	"github.com/radityawisnucn/simpul/apps/api/internal/httpapi"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/onboarding"
	"github.com/radityawisnucn/simpul/apps/api/internal/recurring"
	"github.com/radityawisnucn/simpul/apps/api/internal/report"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
	"github.com/radityawisnucn/simpul/apps/api/internal/wealth"
)

const (
	appOrigin    = "http://localhost:5050"
	testPassword = "correct horse battery 42"
	registerBody = `{"email":"User@Mail.com","password":"` + testPassword + `","displayName":"Rani"}`
)

type authEnv struct {
	pool   *pgxpool.Pool
	r      http.Handler
	tokens *auth.Tokens
	now    *time.Time
	mail   *fakeMailer
}

func newAuthEnv(t *testing.T, cookieSecure bool) *authEnv {
	t.Helper()
	pool := testdb.New(t)
	now := time.Now()
	e := &authEnv{pool: pool, now: &now, mail: &fakeMailer{}}
	clock := func() time.Time { return *e.now }
	ledgerSvc := ledger.NewService(pool, clock)
	e.tokens = auth.NewTokens([]byte("test-secret-test-secret-test-secret"), clock)
	svc := auth.NewService(pool, e.tokens, clock).WithGoogle(fakeGoogle{"good": {Sub: "sub-1", Email: "g@mail.com", Name: "Gita"}}).WithMailer(e.mail)
	accounts := account.NewService(pool).WithClock(clock)
	e.r = httpapi.NewRouter(httpapi.Deps{
		Logger:       slog.New(slog.NewJSONHandler(io.Discard, nil)),
		AppOrigin:    appOrigin,
		Ready:        func(context.Context) error { return nil },
		Auth:         svc,
		Accounts:     accounts,
		Cards:        card.NewService(pool, testCardCipher(t)),
		Wealth:       wealth.NewService(pool, accounts, clock),
		Catalog:      catalog.Source{},
		Categories:   category.NewService(pool),
		Envelopes:    envelope.NewService(pool, clock),
		Export:       export.NewService(pool, clock),
		Fx:           fx.NewService(pool, nil, clock, slog.New(slog.NewJSONHandler(io.Discard, nil))),
		Journals:     ledgerSvc,
		Market:       fakeMarket{},
		Reconciler:   ledgerSvc,
		Recurring:    recurring.NewService(pool, ledgerSvc, clock),
		Reports:      report.NewService(pool, clock),
		Onboarding:   onboarding.NewService(pool).WithCards(card.NewService(pool, testCardCipher(t))),
		Tokens:       e.tokens,
		Demo:         demo.NewService(pool, svc, clock),
		CookieSecure: cookieSecure,
	})
	return e
}

// send performs a request; headers are name/value pairs.
func send(r http.Handler, method, path, body string, headers ...string) *httptest.ResponseRecorder {
	var rd io.Reader
	if body != "" {
		rd = strings.NewReader(body)
	}
	req := httptest.NewRequest(method, path, rd)
	if body != "" {
		req.Header.Set("Content-Type", "application/json")
	}
	for i := 0; i+1 < len(headers); i += 2 {
		req.Header.Add(headers[i], headers[i+1])
	}
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)
	return w
}

func refreshCookie(t *testing.T, w *httptest.ResponseRecorder) *http.Cookie {
	t.Helper()
	for _, c := range w.Result().Cookies() {
		if c.Name == "simpul_refresh" {
			return c
		}
	}
	t.Fatalf("no simpul_refresh cookie in %q", w.Header().Values("Set-Cookie"))
	return nil
}

func wantProblem(t *testing.T, w *httptest.ResponseRecorder, status int, code string) map[string]any {
	t.Helper()
	if w.Code != status {
		t.Fatalf("status = %d, want %d: %s", w.Code, status, w.Body)
	}
	p := decode(t, w)
	if p["code"] != code {
		t.Fatalf("code = %v, want %s: %s", p["code"], code, w.Body)
	}
	return p
}

func TestRegister_Android201(t *testing.T) {
	e := newAuthEnv(t, true)
	w := send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "android")
	if w.Code != http.StatusCreated {
		t.Fatalf("%d %s", w.Code, w.Body)
	}
	b := decode(t, w)
	if b["accessToken"] == "" || b["accessToken"] == nil || b["refreshToken"] == nil || b["accessTokenExpiresAt"] == nil {
		t.Fatalf("body = %v", b)
	}
	u := b["user"].(map[string]any)
	if u["email"] != "user@mail.com" || u["hasPassword"] != true {
		t.Fatalf("user = %v", u)
	}
	if sc := w.Header().Get("Set-Cookie"); sc != "" {
		t.Fatalf("android got Set-Cookie %q", sc)
	}
	if cc := w.Header().Get("Cache-Control"); cc != "no-store" {
		t.Fatalf("Cache-Control = %q", cc)
	}
}

func TestRegister_WebSetsCookie(t *testing.T) {
	for _, secure := range []bool{true, false} {
		e := newAuthEnv(t, secure)
		w := send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "web")
		if w.Code != http.StatusCreated {
			t.Fatalf("secure=%v: %d %s", secure, w.Code, w.Body)
		}
		if _, ok := decode(t, w)["refreshToken"]; ok {
			t.Fatalf("secure=%v: web body has refreshToken: %s", secure, w.Body)
		}
		sc := w.Header().Get("Set-Cookie")
		for _, part := range []string{"simpul_refresh=", "HttpOnly", "SameSite=Strict", "Path=/api/v1/auth"} {
			if !strings.Contains(sc, part) {
				t.Fatalf("secure=%v: Set-Cookie %q lacks %q", secure, sc, part)
			}
		}
		if strings.Contains(sc, "Secure") != secure {
			t.Fatalf("secure=%v: Set-Cookie %q", secure, sc)
		}
		if refreshCookie(t, w).Value == "" {
			t.Fatal("empty cookie value")
		}
	}
}

func TestRegister_MissingXClient(t *testing.T) {
	e := newAuthEnv(t, true)
	wantProblem(t, send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody), http.StatusBadRequest, "VALIDATION_FAILED")
}

func TestRegister_InvalidXClient(t *testing.T) {
	e := newAuthEnv(t, true)
	for _, path := range []string{"/api/v1/auth/register", "/api/v1/auth/login", "/api/v1/auth/refresh", "/api/v1/auth/demo"} {
		w := send(e.r, http.MethodPost, path, registerBody, "X-Client", "ios")
		wantProblem(t, w, http.StatusBadRequest, "VALIDATION_FAILED")
	}
}

func TestRegister_WeakPassword(t *testing.T) {
	e := newAuthEnv(t, true)
	w := send(e.r, http.MethodPost, "/api/v1/auth/register",
		`{"email":"user@mail.com","password":"short","displayName":"Rani"}`, "X-Client", "android")
	p := wantProblem(t, w, http.StatusBadRequest, "VALIDATION_FAILED")
	want := []any{map[string]any{"field": "password", "code": "TOO_SHORT"}}
	if !reflect.DeepEqual(p["errors"], want) {
		t.Fatalf("errors = %v", p["errors"])
	}
}

func TestRegister_Duplicate(t *testing.T) {
	e := newAuthEnv(t, true)
	send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "android")
	w := send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "android")
	wantProblem(t, w, http.StatusConflict, "EMAIL_TAKEN")
}

// TC-API-002: wrong password and unknown email are indistinguishable.
func TestLogin_IdenticalFailures(t *testing.T) {
	e := newAuthEnv(t, true)
	send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "android")

	wrong := send(e.r, http.MethodPost, "/api/v1/auth/login",
		`{"email":"user@mail.com","password":"not the password 1"}`, "X-Client", "android")
	unknown := send(e.r, http.MethodPost, "/api/v1/auth/login",
		`{"email":"nobody@mail.com","password":"not the password 1"}`, "X-Client", "android")
	a := wantProblem(t, wrong, http.StatusUnauthorized, "INVALID_CREDENTIALS")
	b := wantProblem(t, unknown, http.StatusUnauthorized, "INVALID_CREDENTIALS")
	delete(a, "requestId")
	delete(b, "requestId")
	if !reflect.DeepEqual(a, b) {
		t.Fatalf("bodies differ:\n%v\n%v", a, b)
	}

	ok := send(e.r, http.MethodPost, "/api/v1/auth/login",
		`{"email":"user@mail.com","password":"`+testPassword+`"}`, "X-Client", "android")
	if ok.Code != http.StatusOK || decode(t, ok)["refreshToken"] == nil {
		t.Fatalf("%d %s", ok.Code, ok.Body)
	}
}

func TestRefresh_WebCookieFlow(t *testing.T) {
	e := newAuthEnv(t, true)
	reg := send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "web")
	c := refreshCookie(t, reg)
	cookie := "simpul_refresh=" + c.Value

	w := send(e.r, http.MethodPost, "/api/v1/auth/refresh", "",
		"X-Client", "web", "Cookie", cookie)
	wantProblem(t, w, http.StatusForbidden, "FORBIDDEN")

	w = send(e.r, http.MethodPost, "/api/v1/auth/refresh", "",
		"X-Client", "web", "Cookie", cookie, "X-Requested-With", "simpul", "Origin", "http://evil.test")
	wantProblem(t, w, http.StatusForbidden, "FORBIDDEN")

	w = send(e.r, http.MethodPost, "/api/v1/auth/refresh", "",
		"X-Client", "web", "Cookie", cookie, "X-Requested-With", "simpul", "Origin", appOrigin)
	if w.Code != http.StatusOK {
		t.Fatalf("%d %s", w.Code, w.Body)
	}
	if _, has := decode(t, w)["refreshToken"]; has {
		t.Fatalf("web body has refreshToken: %s", w.Body)
	}
	if next := refreshCookie(t, w); next.Value == "" || next.Value == c.Value {
		t.Fatalf("cookie not rotated: %q", next.Value)
	}
}

// TC-API-005.
func TestRefresh_ReuseHTTP(t *testing.T) {
	e := newAuthEnv(t, true)
	reg := decode(t, send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "android"))
	body := `{"refreshToken":"` + reg["refreshToken"].(string) + `"}`

	if w := send(e.r, http.MethodPost, "/api/v1/auth/refresh", body, "X-Client", "android"); w.Code != http.StatusOK {
		t.Fatalf("first refresh: %d %s", w.Code, w.Body)
	}
	w := send(e.r, http.MethodPost, "/api/v1/auth/refresh", body, "X-Client", "android")
	wantProblem(t, w, http.StatusUnauthorized, "REFRESH_REUSED")
}

func TestRefresh_AndroidWithoutToken(t *testing.T) {
	e := newAuthEnv(t, true)
	wantProblem(t, send(e.r, http.MethodPost, "/api/v1/auth/refresh", "", "X-Client", "android"),
		http.StatusUnauthorized, "UNAUTHENTICATED")
}

func TestLogout_ClearsCookie(t *testing.T) {
	e := newAuthEnv(t, true)
	reg := send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "web")
	cookie := "simpul_refresh=" + refreshCookie(t, reg).Value
	web := []string{"X-Client", "web", "Cookie", cookie, "X-Requested-With", "simpul", "Origin", appOrigin}

	w := send(e.r, http.MethodPost, "/api/v1/auth/logout", "", web...)
	if w.Code != http.StatusNoContent {
		t.Fatalf("%d %s", w.Code, w.Body)
	}
	if sc := w.Header().Get("Set-Cookie"); !strings.Contains(sc, "simpul_refresh=") || !strings.Contains(sc, "Max-Age=0") {
		t.Fatalf("Set-Cookie = %q", sc)
	}
	wantProblem(t, send(e.r, http.MethodPost, "/api/v1/auth/refresh", "", web...), http.StatusUnauthorized, "UNAUTHENTICATED")
}

func TestLogout_WebNeedsCSRFHeaders(t *testing.T) {
	e := newAuthEnv(t, true)
	wantProblem(t, send(e.r, http.MethodPost, "/api/v1/auth/logout", "", "X-Client", "web"), http.StatusForbidden, "FORBIDDEN")
}

func TestMe(t *testing.T) {
	e := newAuthEnv(t, true)
	reg := decode(t, send(e.r, http.MethodPost, "/api/v1/auth/register", registerBody, "X-Client", "android"))
	access := reg["accessToken"].(string)

	w := send(e.r, http.MethodGet, "/api/v1/auth/me", "", "Authorization", "Bearer "+access)
	if w.Code != http.StatusOK {
		t.Fatalf("%d %s", w.Code, w.Body)
	}
	if me := decode(t, w); me["email"] != "user@mail.com" || me["id"] != reg["user"].(map[string]any)["id"] {
		t.Fatalf("me = %v", me)
	}

	stranger, _, err := e.tokens.IssueAccess(uuid.New())
	if err != nil {
		t.Fatal(err)
	}
	for name, h := range map[string][]string{
		"no header":    nil,
		"garbage":      {"Authorization", "Bearer x"},
		"not bearer":   {"Authorization", "Basic " + access},
		"deleted user": {"Authorization", "Bearer " + stranger},
	} {
		t.Run(name, func(t *testing.T) {
			wantProblem(t, send(e.r, http.MethodGet, "/api/v1/auth/me", "", h...), http.StatusUnauthorized, "UNAUTHENTICATED")
		})
	}

	*e.now = e.now.Add(auth.AccessTTL + time.Second)
	wantProblem(t, send(e.r, http.MethodGet, "/api/v1/auth/me", "", "Authorization", "Bearer "+access),
		http.StatusUnauthorized, "UNAUTHENTICATED")
}

func TestNoStore_OnBinderErrors(t *testing.T) {
	e := newAuthEnv(t, true)
	w := send(e.r, http.MethodPost, "/api/v1/auth/login", `{"email":"a@b.c","password":"x"}`)
	wantProblem(t, w, http.StatusBadRequest, "VALIDATION_FAILED")
	if cc := w.Header().Get("Cache-Control"); cc != "no-store" {
		t.Fatalf("Cache-Control = %q", cc)
	}
}

// meMustNotRun fails the test if a request reaches the handler: the middleware alone must reject.
type meMustNotRun struct {
	httpapi.AuthService
	t *testing.T
}

func (m meMustNotRun) Me(context.Context, uuid.UUID) (auth.Profile, error) {
	m.t.Error("Me called: requireUser let the request through")
	return auth.Profile{}, auth.ErrUnauthenticated
}

func TestRequireUser_RejectsBeforeHandler(t *testing.T) {
	now := time.Now()
	tokens := auth.NewTokens([]byte("test-secret-test-secret-test-secret"), func() time.Time { return now })
	expired, _, err := auth.NewTokens([]byte("test-secret-test-secret-test-secret"),
		func() time.Time { return now.Add(-auth.AccessTTL - time.Second) }).IssueAccess(uuid.New())
	if err != nil {
		t.Fatal(err)
	}
	r := httpapi.NewRouter(httpapi.Deps{
		Logger:    slog.New(slog.NewJSONHandler(io.Discard, nil)),
		AppOrigin: appOrigin,
		Ready:     func(context.Context) error { return nil },
		Auth:      meMustNotRun{t: t},
		Tokens:    tokens,
	})
	for name, h := range map[string][]string{
		"no header": nil,
		"garbage":   {"Authorization", "Bearer x"},
		"expired":   {"Authorization", "Bearer " + expired},
	} {
		t.Run(name, func(t *testing.T) {
			wantProblem(t, send(r, http.MethodGet, "/api/v1/auth/me", "", h...), http.StatusUnauthorized, "UNAUTHENTICATED")
		})
	}
}
