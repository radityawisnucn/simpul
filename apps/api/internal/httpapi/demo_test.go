package httpapi_test

import (
	"context"
	"errors"
	"io"
	"log/slog"
	"net/http"
	"strings"
	"testing"
	"time"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/demo"
	"github.com/radityawisnucn/simpul/apps/api/internal/httpapi"
	"github.com/radityawisnucn/simpul/apps/api/internal/testdb"
)

func routerWithDemo(d httpapi.DemoStarter) http.Handler {
	return httpapi.NewRouter(httpapi.Deps{
		Logger:    slog.New(slog.NewJSONHandler(io.Discard, nil)),
		AppOrigin: "http://localhost:5050",
		Ready:     func(context.Context) error { return nil },
		Demo:      d,
	})
}

func TestPostAuthDemo_Created(t *testing.T) {
	r := routerWithDemo(demo.NewService(testdb.New(t), time.Now))
	w := do(r, http.MethodPost, "/api/v1/auth/demo")
	if w.Code != http.StatusCreated {
		t.Fatalf("%d %s", w.Code, w.Body)
	}
	if ct := w.Header().Get("Content-Type"); ct != "application/json" {
		t.Fatalf("Content-Type = %q", ct)
	}
	u := decode(t, w)["user"].(map[string]any)
	if u["isDemo"] != true || u["role"] != "DEMO" || u["email"] != nil || u["displayName"] != "Demo" {
		t.Fatalf("user = %v", u)
	}
	exp, err := time.Parse(time.RFC3339, u["demoExpiresAt"].(string))
	if err != nil {
		t.Fatal(err)
	}
	if d := time.Until(exp) - 24*time.Hour; d > time.Minute || d < -time.Minute {
		t.Fatalf("demoExpiresAt %v is not 24h from now (off by %v)", exp, d)
	}
	ratio := u["ratio"].(map[string]any)
	if ratio["needs"] != float64(50) || ratio["wants"] != float64(30) || ratio["savings"] != float64(20) {
		t.Fatalf("ratio = %v", ratio)
	}
}

func TestPostAuthDemo_TwoCallsTwoUsers(t *testing.T) {
	r := routerWithDemo(demo.NewService(testdb.New(t), time.Now))
	a := decode(t, do(r, http.MethodPost, "/api/v1/auth/demo"))["user"].(map[string]any)["id"]
	b := decode(t, do(r, http.MethodPost, "/api/v1/auth/demo"))["user"].(map[string]any)["id"]
	if a == nil || a == b {
		t.Fatalf("ids %v and %v must differ", a, b)
	}
}

type failingDemo struct{}

func (failingDemo) StartDemo(context.Context) (auth.Profile, error) {
	return auth.Profile{}, errors.New(`ERROR: relation "users" does not exist (SQLSTATE 42P01)`)
}

func TestPostAuthDemo_DatabaseError(t *testing.T) {
	w := do(routerWithDemo(failingDemo{}), http.MethodPost, "/api/v1/auth/demo")
	if w.Code != http.StatusInternalServerError || decode(t, w)["code"] != "INTERNAL" {
		t.Fatalf("%d %s", w.Code, w.Body)
	}
	if strings.Contains(w.Body.String(), "SQLSTATE") || strings.Contains(w.Body.String(), "relation") {
		t.Fatalf("internal error leaked: %s", w.Body)
	}
}
