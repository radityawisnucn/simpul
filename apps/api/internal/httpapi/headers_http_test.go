package httpapi_test

import (
	"context"
	"io"
	"log/slog"
	"net/http"
	"testing"

	"github.com/radityawisnucn/simpul/apps/api/internal/httpapi"
)

func headerRouter(secure bool) http.Handler {
	return httpapi.NewRouter(httpapi.Deps{
		Logger:       slog.New(slog.NewJSONHandler(io.Discard, nil)),
		AppOrigin:    appOrigin,
		Ready:        func(context.Context) error { return nil },
		Tokens:       stubTokens{},
		CookieSecure: secure,
	})
}

func TestAPIHeaders_OnNotFoundAndMethodNotAllowed(t *testing.T) {
	r := headerRouter(true)
	for _, w := range []*http.Header{
		hdr(send(r, http.MethodGet, "/api/v1/nope", "")),
		hdr(send(r, http.MethodDelete, "/api/v1/health/live", "")),
	} {
		if w.Get("X-Content-Type-Options") != "nosniff" || w.Get("Referrer-Policy") != "no-referrer" || w.Get("Strict-Transport-Security") == "" {
			t.Fatalf("missing security headers: %v", *w)
		}
	}
}

func TestAPIHeaders_NoHSTSForLocalHTTP(t *testing.T) {
	if got := send(headerRouter(false), http.MethodGet, "/api/v1/health/live", "").Header().Get("Strict-Transport-Security"); got != "" {
		t.Fatalf("HSTS = %q", got)
	}
}

// Authenticated responses are never cached, even the 401 of a bad token.
func TestBearerRoutes_AreNoStoreEvenWhen401(t *testing.T) {
	r := headerRouter(true)
	for name, token := range map[string]string{"no token": "", "bad token": "Bearer nope"} {
		var w = send(r, http.MethodGet, "/api/v1/accounts", "", authHeader(token)...)
		if w.Code != http.StatusUnauthorized || w.Header().Get("Cache-Control") != "no-store" {
			t.Errorf("%s: status %d, Cache-Control %q", name, w.Code, w.Header().Get("Cache-Control"))
		}
	}
}

func TestPublicRoutes_AreNotForcedNoStore(t *testing.T) {
	r := headerRouter(true)
	for _, path := range []string{"/api/v1/health/live", "/api/v1/openapi.yaml"} {
		if got := send(r, http.MethodGet, path, "").Header().Get("Cache-Control"); got == "no-store" {
			t.Errorf("%s: Cache-Control = no-store", path)
		}
	}
}

func hdr(w interface{ Header() http.Header }) *http.Header { h := w.Header(); return &h }

func authHeader(v string) []string {
	if v == "" {
		return nil
	}
	return []string{"Authorization", v}
}

// The parameter binder runs before the auth middleware, so its 400 must carry no-store on its own.
func TestBearerRoutes_BinderErrorsAreNoStoreToo(t *testing.T) {
	r := httpapi.NewRouter(httpapi.Deps{
		Logger: slog.New(slog.NewJSONHandler(io.Discard, nil)), AppOrigin: appOrigin, Ready: func(context.Context) error { return nil },
		Auth: onboardedAuth{}, Tokens: stubTokens{}, CookieSecure: true,
	})
	for name, auth := range map[string][]string{"valid token": {"Authorization", "Bearer user-a"}, "no token": nil} {
		w := send(r, http.MethodGet, "/api/v1/journals?from=notadate", "", append([]string{"X-Client", "android"}, auth...)...)
		if w.Code != http.StatusBadRequest || w.Header().Get("Cache-Control") != "no-store" {
			t.Errorf("%s: status %d, Cache-Control %q", name, w.Code, w.Header().Get("Cache-Control"))
		}
	}
}
