package platform_test

import (
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
)

func init() { gin.SetMode(gin.TestMode) }

func newEngine(handlers ...gin.HandlerFunc) *gin.Engine {
	r := gin.New()
	r.Use(platform.RequestID())
	r.GET("/x", handlers...)
	return r
}

func ok(c *gin.Context) { c.Status(http.StatusNoContent) }

func TestRequestID_EchoesClientValue(t *testing.T) {
	w := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/x", nil)
	req.Header.Set("X-Request-Id", "abc-123")
	newEngine(ok).ServeHTTP(w, req)
	if got := w.Header().Get("X-Request-Id"); got != "abc-123" {
		t.Fatalf("X-Request-Id = %q", got)
	}
}

func TestRequestID_GeneratesWhenMissing(t *testing.T) {
	w := httptest.NewRecorder()
	newEngine(ok).ServeHTTP(w, httptest.NewRequest(http.MethodGet, "/x", nil))
	if _, err := uuid.Parse(w.Header().Get("X-Request-Id")); err != nil {
		t.Fatalf("generated id is not a UUID: %q", w.Header().Get("X-Request-Id"))
	}
}

func TestRequestID_AvailableInContext(t *testing.T) {
	var seen string
	w := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/x", nil)
	req.Header.Set("X-Request-Id", "ctx-1")
	newEngine(func(c *gin.Context) { seen = platform.RequestIDFrom(c.Request.Context()); ok(c) }).ServeHTTP(w, req)
	if seen != "ctx-1" {
		t.Fatalf("RequestIDFrom = %q", seen)
	}
}

func TestCORS_AllowsAppOrigin(t *testing.T) {
	r := gin.New()
	r.Use(platform.CORS("http://localhost:5050", false))
	r.GET("/x", ok)

	w := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodOptions, "/x", nil)
	req.Header.Set("Origin", "http://localhost:5050")
	req.Header.Set("Access-Control-Request-Method", "POST")
	r.ServeHTTP(w, req)
	if w.Code != http.StatusNoContent {
		t.Fatalf("preflight status = %d", w.Code)
	}
	if got := w.Header().Get("Access-Control-Allow-Origin"); got != "http://localhost:5050" {
		t.Fatalf("Allow-Origin = %q", got)
	}
}

func TestCORS_IgnoresOtherOrigin(t *testing.T) {
	r := gin.New()
	r.Use(platform.CORS("http://localhost:5050", false))
	r.GET("/x", ok)

	w := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/x", nil)
	req.Header.Set("Origin", "https://evil.example")
	r.ServeHTTP(w, req)
	if got := w.Header().Get("Access-Control-Allow-Origin"); got != "" {
		t.Fatalf("Allow-Origin = %q, want empty", got)
	}
}

func TestCORS_VaryOriginOnEveryResponse(t *testing.T) {
	r := gin.New()
	r.Use(platform.CORS("http://localhost:5050", false))
	r.GET("/x", ok)

	for _, origin := range []string{"", "https://evil.example", "http://localhost:5050"} {
		w := httptest.NewRecorder()
		req := httptest.NewRequest(http.MethodGet, "/x", nil)
		if origin != "" {
			req.Header.Set("Origin", origin)
		}
		r.ServeHTTP(w, req)
		if got := w.Header().Values("Vary"); len(got) != 1 || got[0] != "Origin" {
			t.Errorf("origin %q: Vary = %v, want [Origin]", origin, got)
		}
	}
}

func corsOrigin(allowLocal bool, origin string) string {
	r := gin.New()
	r.Use(platform.CORS("https://app.example.test", allowLocal))
	r.GET("/x", ok)
	w := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/x", nil)
	req.Header.Set("Origin", origin)
	r.ServeHTTP(w, req)
	if allowed := w.Header().Get("Access-Control-Allow-Origin"); allowed != "" && w.Header().Get("Access-Control-Allow-Credentials") != "true" {
		panic("allowed origin without credentials")
	}
	return w.Header().Get("Access-Control-Allow-Origin")
}

func TestCORS_LocalhostAnyPortAllowedOnlyInLocal(t *testing.T) {
	if got := corsOrigin(true, "http://localhost:3000"); got != "http://localhost:3000" {
		t.Fatalf("local: Allow-Origin = %q", got)
	}
	if got := corsOrigin(false, "http://localhost:3000"); got != "" {
		t.Fatalf("not local: Allow-Origin = %q", got)
	}
	if got := corsOrigin(true, "https://app.example.test"); got != "https://app.example.test" {
		t.Fatalf("app origin stays allowed: %q", got)
	}
}

func TestCORS_RejectsLookalikeLocalOrigins(t *testing.T) {
	for _, o := range []string{
		"http://localhost.evil.com", "http://localhost:80@evil.com", "https://localhost:3000",
		"http://localhost:", "http://localhost:3000.evil.com", "http://localhost:30a", "http://localhost:123456", "http://evil.com/http://localhost:3000",
	} {
		if got := corsOrigin(true, o); got != "" {
			t.Errorf("origin %q was allowed", o)
		}
	}
}

func TestCORS_NeverWildcard(t *testing.T) {
	for _, o := range []string{"http://localhost:3000", "https://app.example.test", "https://evil.example"} {
		if got := corsOrigin(true, o); got == "*" {
			t.Errorf("origin %q got a wildcard", o)
		}
	}
}
