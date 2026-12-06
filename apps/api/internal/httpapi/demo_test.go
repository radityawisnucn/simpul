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
	"github.com/radityawisnucn/simpul/apps/api/internal/httpapi"
)

func routerWithDemo(d httpapi.DemoStarter) http.Handler {
	return httpapi.NewRouter(httpapi.Deps{
		Logger:    slog.New(slog.NewJSONHandler(io.Discard, nil)),
		AppOrigin: appOrigin,
		Ready:     func(context.Context) error { return nil },
		Demo:      d,
	})
}

func TestPostAuthDemo_Created(t *testing.T) {
	e := newAuthEnv(t, true)
	w := send(e.r, http.MethodPost, "/api/v1/auth/demo", "", "X-Client", "android")
	if w.Code != http.StatusCreated {
		t.Fatalf("%d %s", w.Code, w.Body)
	}
	if ct := w.Header().Get("Content-Type"); ct != "application/json" {
		t.Fatalf("Content-Type = %q", ct)
	}
	b := decode(t, w)
	access, _ := b["accessToken"].(string)
	if access == "" || b["refreshToken"] == nil {
		t.Fatalf("no session: %s", w.Body)
	}
	me := send(e.r, http.MethodGet, "/api/v1/auth/me", "", "Authorization", "Bearer "+access)
	if me.Code != http.StatusOK {
		t.Fatalf("me: %d %s", me.Code, me.Body)
	}
	u := decode(t, me)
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

func TestPostAuthDemo_WebSetsCookie(t *testing.T) {
	e := newAuthEnv(t, true)
	w := send(e.r, http.MethodPost, "/api/v1/auth/demo", "", "X-Client", "web")
	if w.Code != http.StatusCreated {
		t.Fatalf("%d %s", w.Code, w.Body)
	}
	if _, has := decode(t, w)["refreshToken"]; has {
		t.Fatalf("web body has refreshToken: %s", w.Body)
	}
	refreshCookie(t, w)
}

func TestPostAuthDemo_TwoCallsTwoUsers(t *testing.T) {
	e := newAuthEnv(t, true)
	a := decode(t, send(e.r, http.MethodPost, "/api/v1/auth/demo", "", "X-Client", "android"))["user"].(map[string]any)["id"]
	b := decode(t, send(e.r, http.MethodPost, "/api/v1/auth/demo", "", "X-Client", "android"))["user"].(map[string]any)["id"]
	if a == nil || a == b {
		t.Fatalf("ids %v and %v must differ", a, b)
	}
}

type failingDemo struct{}

func (failingDemo) StartDemo(context.Context, auth.Client, string) (auth.Session, error) {
	return auth.Session{}, errors.New(`ERROR: relation "users" does not exist (SQLSTATE 42P01)`)
}

func TestPostAuthDemo_DatabaseError(t *testing.T) {
	w := send(routerWithDemo(failingDemo{}), http.MethodPost, "/api/v1/auth/demo", "", "X-Client", "web")
	if w.Code != http.StatusInternalServerError || decode(t, w)["code"] != "INTERNAL" {
		t.Fatalf("%d %s", w.Code, w.Body)
	}
	if strings.Contains(w.Body.String(), "SQLSTATE") || strings.Contains(w.Body.String(), "relation") {
		t.Fatalf("internal error leaked: %s", w.Body)
	}
}
