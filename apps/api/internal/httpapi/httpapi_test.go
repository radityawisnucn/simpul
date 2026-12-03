package httpapi_test

import (
	"context"
	"encoding/json"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/gin-gonic/gin"

	"github.com/radityawisnucn/simpul/apps/api/internal/httpapi"
)

func init() { gin.SetMode(gin.TestMode) }

func newRouter() *gin.Engine {
	return httpapi.NewRouter(httpapi.Deps{
		Logger:    slog.New(slog.NewJSONHandler(io.Discard, nil)),
		AppOrigin: "http://localhost:5050",
		Ready:     func(context.Context) error { return nil },
	})
}

func do(r http.Handler, method, path string) *httptest.ResponseRecorder {
	w := httptest.NewRecorder()
	r.ServeHTTP(w, httptest.NewRequest(method, path, nil))
	return w
}

func decode(t *testing.T, w *httptest.ResponseRecorder) map[string]any {
	t.Helper()
	var m map[string]any
	if err := json.Unmarshal(w.Body.Bytes(), &m); err != nil {
		t.Fatalf("body %q: %v", w.Body.String(), err)
	}
	return m
}

func TestHealthLive_OK(t *testing.T) {
	w := do(newRouter(), http.MethodGet, "/api/v1/health/live")
	if w.Code != http.StatusOK {
		t.Fatalf("status = %d", w.Code)
	}
	if decode(t, w)["status"] != "ok" {
		t.Fatalf("body = %s", w.Body)
	}
	if w.Header().Get("X-Request-Id") == "" {
		t.Fatal("missing X-Request-Id")
	}
}

func TestNotFound_IsProblemJSON(t *testing.T) {
	r := newRouter()
	cases := []struct {
		method, path string
		status       int
		code         string
	}{
		{http.MethodGet, "/api/v1/nope", http.StatusNotFound, "NOT_FOUND"},
		{http.MethodDelete, "/api/v1/health/live", http.StatusMethodNotAllowed, "METHOD_NOT_ALLOWED"},
	}
	for _, tc := range cases {
		w := do(r, tc.method, tc.path)
		if w.Code != tc.status {
			t.Fatalf("%s %s: status = %d", tc.method, tc.path, w.Code)
		}
		if ct := w.Header().Get("Content-Type"); ct != "application/problem+json" {
			t.Fatalf("%s %s: Content-Type = %q", tc.method, tc.path, ct)
		}
		p := decode(t, w)
		if p["code"] != tc.code || p["requestId"] != w.Header().Get("X-Request-Id") {
			t.Fatalf("%s %s: body = %s", tc.method, tc.path, w.Body)
		}
	}
}

func TestOpenAPI_Served(t *testing.T) {
	w := do(newRouter(), http.MethodGet, "/api/v1/openapi.yaml")
	if w.Code != http.StatusOK {
		t.Fatalf("status = %d", w.Code)
	}
	if decode(t, w)["openapi"] != "3.0.3" {
		t.Fatalf("not the contract: %.80s", w.Body)
	}
}

func TestProblem_HasEveryRFC9457Field(t *testing.T) {
	w := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/api/v1/nope", nil)
	req.Header.Set("X-Request-Id", "shape-1")
	newRouter().ServeHTTP(w, req)

	if ct := w.Header().Get("Content-Type"); ct != "application/problem+json" {
		t.Fatalf("Content-Type = %q", ct)
	}
	want := map[string]any{
		"type": "about:blank", "title": "Not Found", "status": float64(404),
		"code": "NOT_FOUND", "detail": "no route for GET /api/v1/nope", "requestId": "shape-1",
	}
	got := decode(t, w)
	for k, v := range want {
		if got[k] != v {
			t.Errorf("%s = %v, want %v", k, got[k], v)
		}
	}
}
