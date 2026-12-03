package httpapi_test

import (
	"context"
	"errors"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/radityawisnucn/simpul/apps/api/internal/httpapi"
)

func routerWithReady(ready func(context.Context) error) http.Handler {
	return httpapi.NewRouter(httpapi.Deps{
		Logger:    slog.New(slog.NewJSONHandler(io.Discard, nil)),
		AppOrigin: "http://localhost:5050",
		Ready:     ready,
	})
}

func TestHealthReady_OK(t *testing.T) {
	w := do(routerWithReady(func(context.Context) error { return nil }), http.MethodGet, "/api/v1/health/ready")
	if w.Code != http.StatusOK || decode(t, w)["status"] != "ok" {
		t.Fatalf("%d %s", w.Code, w.Body)
	}
}

func TestHealthReady_DatabaseDown(t *testing.T) {
	w := do(routerWithReady(func(context.Context) error { return errors.New("connection refused") }),
		http.MethodGet, "/api/v1/health/ready")
	if w.Code != http.StatusServiceUnavailable || decode(t, w)["code"] != "NOT_READY" {
		t.Fatalf("%d %s", w.Code, w.Body)
	}
	if w.Header().Get("Content-Type") != "application/problem+json" {
		t.Fatalf("Content-Type = %q", w.Header().Get("Content-Type"))
	}
}

func TestHealthReady_TimesOutWithin2s(t *testing.T) {
	hang := func(ctx context.Context) error { <-ctx.Done(); return ctx.Err() }
	start := time.Now()
	w := do(routerWithReady(hang), http.MethodGet, "/api/v1/health/ready")
	if elapsed := time.Since(start); elapsed > 3*time.Second {
		t.Fatalf("took %v, want about 2s", elapsed)
	}
	if w.Code != http.StatusServiceUnavailable {
		t.Fatalf("status = %d", w.Code)
	}
}

func TestHealthReady_ProblemCarriesClientRequestID(t *testing.T) {
	r := routerWithReady(func(context.Context) error { return errors.New("down") })
	w := httptest.NewRecorder()
	req := httptest.NewRequest(http.MethodGet, "/api/v1/health/ready", nil)
	req.Header.Set("X-Request-Id", "client-7")
	r.ServeHTTP(w, req)
	if got := decode(t, w)["requestId"]; got != "client-7" {
		t.Fatalf("problem requestId = %v, want client-7", got)
	}
}

func TestHandlers_ReceiveRequestCancellation(t *testing.T) {
	var cancelled bool
	r := routerWithReady(func(ctx context.Context) error {
		<-ctx.Done()
		cancelled = errors.Is(ctx.Err(), context.Canceled)
		return ctx.Err()
	})
	ctx, cancel := context.WithCancel(context.Background())
	req := httptest.NewRequest(http.MethodGet, "/api/v1/health/ready", nil).WithContext(ctx)
	cancel()
	r.ServeHTTP(httptest.NewRecorder(), req)
	if !cancelled {
		t.Fatal("handler context did not see the request cancellation")
	}
}
