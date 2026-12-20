package httpapi

import (
	"context"
	"encoding/json"
	"errors"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/getkin/kin-openapi/openapi3"
	"github.com/gin-gonic/gin"
	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
)

// A renamed path or method must not silently drop bearer protection.
func TestBearerRoutes_MatchRegisteredRoutes(t *testing.T) {
	routes := bearerRoutes()
	if !routes["GET "+basePath+"/auth/me"] {
		t.Fatalf("GET /auth/me not protected: %v", routes)
	}
	registered := map[string]bool{}
	for _, ri := range NewRouter(Deps{
		Logger: slog.New(slog.NewJSONHandler(io.Discard, nil)),
		Ready:  func(context.Context) error { return nil },
	}).Routes() {
		registered[ri.Method+" "+ri.Path] = true
	}
	for k := range routes {
		if !registered[k] {
			t.Errorf("bearer route %q is not a registered route", k)
		}
	}
}

// An operation without its own security inherits the top-level requirement.
func TestBearerRoutesOf_InheritsTopLevelSecurity(t *testing.T) {
	spec := &openapi3.T{
		Security: openapi3.SecurityRequirements{{"bearerAuth": {}}},
		Paths: openapi3.NewPaths(
			openapi3.WithPath("/things/{id}", &openapi3.PathItem{Get: &openapi3.Operation{}}),
			openapi3.WithPath("/open", &openapi3.PathItem{Get: &openapi3.Operation{Security: &openapi3.SecurityRequirements{}}}),
		),
	}
	got := bearerRoutesOf(spec)
	if !got["GET "+basePath+"/things/:id"] || got["GET "+basePath+"/open"] || len(got) != 1 {
		t.Fatalf("routes = %v", got)
	}
}

func TestOnboardedRoutes_FromContract(t *testing.T) {
	routes := onboardedRoutes()
	for _, k := range []string{
		"GET " + basePath + "/accounts",
		"POST " + basePath + "/accounts",
		"GET " + basePath + "/accounts/:id",
		"PATCH " + basePath + "/accounts/:id",
		"POST " + basePath + "/accounts/:id/archive",
		"GET " + basePath + "/cards",
		"POST " + basePath + "/cards",
		"PATCH " + basePath + "/cards/:id",
		"DELETE " + basePath + "/cards/:id",
	} {
		if !routes[k] {
			t.Errorf("%q is not marked x-requires-onboarded: %v", k, routes)
		}
	}
	if routes["GET "+basePath+"/auth/me"] {
		t.Error("GET /auth/me must not require onboarding")
	}
	if routes["GET "+basePath+"/onboarding/catalog"] {
		t.Error("GET /onboarding/catalog must not require onboarding")
	}
	if routes["POST "+basePath+"/onboarding/complete"] {
		t.Error("POST /onboarding/complete must not require onboarding")
	}
}

// A guard on a route without bearer auth would run with a zero user id.
func TestOnboardedRoutes_AreRegisteredAndBearer(t *testing.T) {
	registered := map[string]bool{}
	for _, ri := range NewRouter(Deps{
		Logger: slog.New(slog.NewJSONHandler(io.Discard, nil)),
		Ready:  func(context.Context) error { return nil },
	}).Routes() {
		registered[ri.Method+" "+ri.Path] = true
	}
	bearer := bearerRoutes()
	for k := range onboardedRoutes() {
		if !registered[k] {
			t.Errorf("onboarded route %q is not a registered route", k)
		}
		if !bearer[k] {
			t.Errorf("onboarded route %q is not a bearer route", k)
		}
	}
}

func TestOnboardedRoutesOf_DecodesBoolAndRawJSON(t *testing.T) {
	spec := &openapi3.T{
		Paths: openapi3.NewPaths(
			openapi3.WithPath("/a", &openapi3.PathItem{Get: &openapi3.Operation{Extensions: map[string]any{"x-requires-onboarded": true}}}),
			openapi3.WithPath("/b", &openapi3.PathItem{Get: &openapi3.Operation{Extensions: map[string]any{"x-requires-onboarded": json.RawMessage("true")}}}),
			openapi3.WithPath("/c", &openapi3.PathItem{Get: &openapi3.Operation{Extensions: map[string]any{"x-requires-onboarded": false}}}),
			openapi3.WithPath("/d", &openapi3.PathItem{Get: &openapi3.Operation{Extensions: map[string]any{"x-requires-onboarded": json.RawMessage("false")}}}),
			openapi3.WithPath("/e", &openapi3.PathItem{Get: &openapi3.Operation{}}),
		),
	}
	got := onboardedRoutesOf(spec)
	if !got["GET "+basePath+"/a"] || !got["GET "+basePath+"/b"] || len(got) != 2 {
		t.Fatalf("routes = %v", got)
	}
}

type meStub struct {
	AuthService
	profile auth.Profile
	err     error
	gotID   uuid.UUID
}

func (m *meStub) Me(_ context.Context, id uuid.UUID) (auth.Profile, error) {
	m.gotID = id
	return m.profile, m.err
}

func TestRequireOnboarded(t *testing.T) {
	uid := uuid.New()
	cases := []struct {
		name     string
		stub     *meStub
		path     string
		wantCode int
		wantProb string
	}{
		{"not onboarded", &meStub{}, "/api/v1/accounts", http.StatusForbidden, "ONBOARDING_REQUIRED"},
		{"user gone", &meStub{err: auth.ErrUnauthenticated}, "/api/v1/accounts", http.StatusUnauthorized, "UNAUTHENTICATED"},
		{"me fails", &meStub{err: errors.New("db down")}, "/api/v1/accounts", http.StatusInternalServerError, "INTERNAL"},
		{"onboarded", &meStub{profile: auth.Profile{IsOnboarded: true}}, "/api/v1/accounts", http.StatusOK, ""},
		{"unmarked route", &meStub{}, "/api/v1/auth/me", http.StatusOK, ""},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			gin.SetMode(gin.TestMode)
			r := gin.New()
			r.ContextWithFallback = true
			r.Use(func(c *gin.Context) { c.Set(userIDKey, uid) }, gin.HandlerFunc(requireOnboarded(tc.stub, slog.New(slog.NewJSONHandler(io.Discard, nil)))))
			r.GET("/api/v1/accounts", func(c *gin.Context) { c.Status(http.StatusOK) })
			r.GET("/api/v1/auth/me", func(c *gin.Context) { c.Status(http.StatusOK) })
			w := httptest.NewRecorder()
			r.ServeHTTP(w, httptest.NewRequest(http.MethodGet, tc.path, nil))
			if w.Code != tc.wantCode {
				t.Fatalf("status = %d, body %s", w.Code, w.Body)
			}
			if tc.wantProb != "" {
				var p struct{ Code string }
				_ = json.Unmarshal(w.Body.Bytes(), &p)
				if p.Code != tc.wantProb {
					t.Fatalf("code = %q, want %q", p.Code, tc.wantProb)
				}
			}
			if tc.path == "/api/v1/accounts" && tc.stub.gotID != uid {
				t.Fatalf("Me called with %v, want %v", tc.stub.gotID, uid)
			}
		})
	}
}
