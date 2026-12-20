package httpapi_test

import (
	"context"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"strconv"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/httpapi"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
)

type stubAuth struct{ httpapi.AuthService }

func (stubAuth) Login(context.Context, auth.LoginInput) (auth.Session, error) {
	return auth.Session{}, nil
}

func (stubAuth) Me(context.Context, uuid.UUID) (auth.Profile, error) {
	return auth.Profile{Role: "USER", Locale: "id", BaseCurrency: "IDR"}, nil
}

// stubTokens accepts "user-a" and "user-b" and rejects everything else.
type stubTokens struct{}

var userA, userB = uuid.New(), uuid.New()

func (stubTokens) ParseAccess(raw string) (uuid.UUID, error) {
	switch raw {
	case "user-a":
		return userA, nil
	case "user-b":
		return userB, nil
	}
	return uuid.Nil, auth.ErrUnauthenticated
}

type clock struct {
	mu sync.Mutex
	t  time.Time
}

func (c *clock) now() time.Time { c.mu.Lock(); defer c.mu.Unlock(); return c.t }
func (c *clock) advance(d time.Duration) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.t = c.t.Add(d)
}

func limitsRouter(clk *clock) http.Handler {
	return httpapi.NewRouter(httpapi.Deps{
		Logger:      slog.New(slog.NewJSONHandler(io.Discard, nil)),
		AppOrigin:   appOrigin,
		Ready:       func(context.Context) error { return nil },
		Auth:        stubAuth{},
		Tokens:      stubTokens{},
		AuthLimiter: platform.NewRateLimiter(10, time.Minute, clk.now),
		UserLimiter: platform.NewRateLimiter(120, time.Minute, clk.now),
	})
}

func login(r http.Handler, headers ...string) int {
	h := append([]string{"X-Client", "android"}, headers...)
	return send(r, http.MethodPost, "/api/v1/auth/login", `{"email":"a@b.co","password":"x"}`, h...).Code
}

func TestAuthRateLimit_11thLoginIs429WithRetryAfter(t *testing.T) {
	clk := &clock{t: time.Now()}
	r := limitsRouter(clk)
	for i := 1; i <= 10; i++ {
		if code := login(r); code != http.StatusOK {
			t.Fatalf("login %d: %d", i, code)
		}
	}
	w := send(r, http.MethodPost, "/api/v1/auth/login", `{"email":"a@b.co","password":"x"}`, "X-Client", "android")
	if w.Code != http.StatusTooManyRequests || decode(t, w)["code"] != "RATE_LIMITED" {
		t.Fatalf("11th login: %d %s", w.Code, w.Body)
	}
	if secs, err := strconv.Atoi(w.Header().Get("Retry-After")); err != nil || secs <= 0 {
		t.Fatalf("Retry-After = %q", w.Header().Get("Retry-After"))
	}
	clk.advance(time.Minute)
	if code := login(r); code != http.StatusOK {
		t.Fatalf("after the window: %d", code)
	}
}

// Review focus: a client must not evade the limit by sending forged forwarding headers.
func TestAuthRateLimit_ForgedForwardHeaderFromUntrustedPeerDoesNotBuyABucket(t *testing.T) {
	r := limitsRouter(&clock{t: time.Now()})
	var last int
	for i := 1; i <= 11; i++ {
		n := strconv.Itoa(i)
		last = login(r, "X-Forwarded-For", "198.51.100."+n, "CF-Connecting-IP", "192.0.2."+n, "X-Real-IP", "203.0.113."+n)
	}
	if last != http.StatusTooManyRequests {
		t.Fatalf("11th login with forged headers: %d", last)
	}
}

// Review focus: refresh, health and preflights must stay open however often they are called.
func TestAuthRateLimit_DoesNotLimitRefreshHealthOrPreflight(t *testing.T) {
	r := limitsRouter(&clock{t: time.Now()})
	for i := 0; i < 30; i++ {
		for _, w := range []int{
			send(r, http.MethodPost, "/api/v1/auth/refresh", `{}`, "X-Client", "android").Code,
			send(r, http.MethodGet, "/api/v1/health/live", "").Code,
			send(r, http.MethodOptions, "/api/v1/auth/login", "", "Origin", appOrigin).Code,
		} {
			if w == http.StatusTooManyRequests {
				t.Fatalf("call %d was rate limited", i+1)
			}
		}
	}
}

func getMe(r http.Handler, token string) int {
	return send(r, http.MethodGet, "/api/v1/auth/me", "", "Authorization", "Bearer "+token).Code
}

// Review focus: one user's budget is theirs alone.
func TestUserRateLimit_121stCallIs429OnlyForThatUser(t *testing.T) {
	r := limitsRouter(&clock{t: time.Now()})
	for i := 1; i <= 120; i++ {
		if code := getMe(r, "user-a"); code != http.StatusOK {
			t.Fatalf("call %d: %d", i, code)
		}
	}
	w := send(r, http.MethodGet, "/api/v1/auth/me", "", "Authorization", "Bearer user-a")
	if w.Code != http.StatusTooManyRequests || decode(t, w)["code"] != "RATE_LIMITED" || w.Header().Get("Retry-After") == "" {
		t.Fatalf("121st call: %d %s", w.Code, w.Body)
	}
	if code := getMe(r, "user-b"); code != http.StatusOK {
		t.Fatalf("other user: %d", code)
	}
}

// Review focus: a request that fails authentication spends nobody's budget.
func TestUserRateLimit_InvalidTokenDoesNotConsumeBudget(t *testing.T) {
	r := limitsRouter(&clock{t: time.Now()})
	for i := 0; i < 200; i++ {
		if code := getMe(r, "garbage"); code != http.StatusUnauthorized {
			t.Fatalf("bad token call %d: %d", i+1, code)
		}
	}
	if code := getMe(r, "user-a"); code != http.StatusOK {
		t.Fatalf("real user after the noise: %d", code)
	}
}

func loginFrom(r http.Handler, peer string) int {
	req := httptest.NewRequest(http.MethodPost, "/api/v1/auth/login", strings.NewReader(`{"email":"a@b.co","password":"x"}`))
	req.Header.Set("Content-Type", "application/json")
	req.Header.Set("X-Client", "android")
	req.RemoteAddr = peer
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)
	return w.Code
}

// Review focus: one IPv6 client rotating addresses inside its /64 must not get a fresh bucket on login.
func TestAuthRateLimit_IPv6AddressesInOne64ShareTheLimit(t *testing.T) {
	r := limitsRouter(&clock{t: time.Now()})
	for i := 1; i <= 10; i++ {
		if code := loginFrom(r, "[2001:db8:1:2::"+strconv.Itoa(i)+"]:4000"); code != http.StatusOK {
			t.Fatalf("login %d: %d", i, code)
		}
	}
	if code := loginFrom(r, "[2001:db8:1:2:aaaa::1]:4000"); code != http.StatusTooManyRequests {
		t.Fatalf("11th from the same /64: %d", code)
	}
	if code := loginFrom(r, "[2001:db8:1:3::1]:4000"); code != http.StatusOK {
		t.Fatalf("other /64: %d", code)
	}
}
