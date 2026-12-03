package platform_test

import (
	"encoding/json"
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

func TestWriteProblem_Shape(t *testing.T) {
	w := httptest.NewRecorder()
	newEngine(func(c *gin.Context) {
		platform.WriteProblem(c, http.StatusBadRequest, "VALIDATION_FAILED", "amount must be positive")
	}).ServeHTTP(w, httptest.NewRequest(http.MethodGet, "/x", nil))

	if w.Code != http.StatusBadRequest {
		t.Fatalf("status = %d", w.Code)
	}
	if ct := w.Header().Get("Content-Type"); ct != "application/problem+json" {
		t.Fatalf("Content-Type = %q", ct)
	}
	var p map[string]any
	if err := json.Unmarshal(w.Body.Bytes(), &p); err != nil {
		t.Fatal(err)
	}
	want := map[string]any{
		"type": "about:blank", "title": "Bad Request", "status": float64(400),
		"code": "VALIDATION_FAILED", "detail": "amount must be positive",
		"requestId": w.Header().Get("X-Request-Id"),
	}
	for k, v := range want {
		if p[k] != v {
			t.Errorf("%s = %v, want %v", k, p[k], v)
		}
	}
}

func TestCORS_AllowsAppOrigin(t *testing.T) {
	r := gin.New()
	r.Use(platform.CORS("http://localhost:5000"))
	r.GET("/x", ok)

	w := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodOptions, "/x", nil)
	req.Header.Set("Origin", "http://localhost:5000")
	req.Header.Set("Access-Control-Request-Method", "POST")
	r.ServeHTTP(w, req)
	if w.Code != http.StatusNoContent {
		t.Fatalf("preflight status = %d", w.Code)
	}
	if got := w.Header().Get("Access-Control-Allow-Origin"); got != "http://localhost:5000" {
		t.Fatalf("Allow-Origin = %q", got)
	}
}

func TestCORS_IgnoresOtherOrigin(t *testing.T) {
	r := gin.New()
	r.Use(platform.CORS("http://localhost:5000"))
	r.GET("/x", ok)

	w := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/x", nil)
	req.Header.Set("Origin", "https://evil.example")
	r.ServeHTTP(w, req)
	if got := w.Header().Get("Access-Control-Allow-Origin"); got != "" {
		t.Fatalf("Allow-Origin = %q, want empty", got)
	}
}
