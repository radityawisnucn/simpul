package platform_test

import (
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/gin-gonic/gin"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
)

func headersRouter(hsts bool) *gin.Engine {
	r := gin.New()
	r.Use(platform.SecureHeaders(hsts))
	r.GET("/x", func(c *gin.Context) { c.Status(http.StatusOK) })
	return r
}

func TestSecureHeaders_AlwaysNosniffAndNoReferrer(t *testing.T) {
	for _, path := range []string{"/x", "/missing"} {
		w := httptest.NewRecorder()
		headersRouter(false).ServeHTTP(w, httptest.NewRequest(http.MethodGet, path, nil))
		if got := w.Header().Get("X-Content-Type-Options"); got != "nosniff" {
			t.Errorf("%s: X-Content-Type-Options = %q", path, got)
		}
		if got := w.Header().Get("Referrer-Policy"); got != "no-referrer" {
			t.Errorf("%s: Referrer-Policy = %q", path, got)
		}
	}
}

func TestSecureHeaders_HSTSOnlyWhenEnabled(t *testing.T) {
	w := httptest.NewRecorder()
	headersRouter(false).ServeHTTP(w, httptest.NewRequest(http.MethodGet, "/x", nil))
	if got := w.Header().Get("Strict-Transport-Security"); got != "" {
		t.Fatalf("HSTS set over plain http: %q", got)
	}
	w = httptest.NewRecorder()
	headersRouter(true).ServeHTTP(w, httptest.NewRequest(http.MethodGet, "/x", nil))
	if got := w.Header().Get("Strict-Transport-Security"); got != "max-age=31536000; includeSubDomains" {
		t.Fatalf("HSTS = %q", got)
	}
}
