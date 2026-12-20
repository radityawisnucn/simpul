package httpapi_test

import (
	"context"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"strconv"
	"testing"
	"time"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/httpapi"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
)

type okDemo struct{}

func (okDemo) StartDemo(context.Context, auth.Client, string) (auth.Session, error) {
	return auth.Session{}, nil
}

type okLogin struct{ httpapi.AuthService }

func (okLogin) Login(context.Context, auth.LoginInput) (auth.Session, error) {
	return auth.Session{}, nil
}

func limitedRouter(trusted []string, header string) http.Handler {
	now := time.Now()
	return httpapi.NewRouter(httpapi.Deps{
		Logger:         slog.New(slog.NewJSONHandler(io.Discard, nil)),
		AppOrigin:      appOrigin,
		Ready:          func(context.Context) error { return nil },
		Auth:           okLogin{},
		Demo:           okDemo{},
		DemoLimiter:    platform.NewRateLimiter(10, time.Hour, func() time.Time { return now }),
		TrustedProxies: trusted,
		ClientIPHeader: header,
	})
}

// startDemo posts /auth/demo from the given socket peer, with optional extra headers.
func startDemo(r http.Handler, remoteAddr string, headers ...string) *httptest.ResponseRecorder {
	req := httptest.NewRequest(http.MethodPost, "/api/v1/auth/demo", nil)
	req.RemoteAddr = remoteAddr
	req.Header.Set("X-Client", "android")
	for i := 0; i+1 < len(headers); i += 2 {
		req.Header.Set(headers[i], headers[i+1])
	}
	w := httptest.NewRecorder()
	r.ServeHTTP(w, req)
	return w
}

func TestDemoRateLimit_11thRequestIs429(t *testing.T) {
	r := limitedRouter(nil, "")
	for i := 1; i <= 10; i++ {
		if w := startDemo(r, "203.0.113.5:1111"); w.Code != http.StatusCreated {
			t.Fatalf("request %d: %d %s", i, w.Code, w.Body)
		}
	}
	w := startDemo(r, "203.0.113.5:1111")
	if w.Code != http.StatusTooManyRequests {
		t.Fatalf("11th: %d %s", w.Code, w.Body)
	}
	if decode(t, w)["code"] != "RATE_LIMITED" {
		t.Fatalf("body = %s", w.Body)
	}
	secs, err := strconv.Atoi(w.Header().Get("Retry-After"))
	if err != nil || secs <= 0 {
		t.Fatalf("Retry-After = %q", w.Header().Get("Retry-After"))
	}
}

func TestDemoRateLimit_OtherIPUnaffected(t *testing.T) {
	r := limitedRouter(nil, "")
	for i := 0; i < 11; i++ {
		startDemo(r, "203.0.113.5:1111")
	}
	if w := startDemo(r, "203.0.113.6:1111"); w.Code != http.StatusCreated {
		t.Fatalf("%d %s", w.Code, w.Body)
	}
}

func TestDemoRateLimit_IgnoresForgedHeaderFromUntrustedPeer(t *testing.T) {
	r := limitedRouter(nil, "CF-Connecting-IP")
	var last int
	for i := 1; i <= 11; i++ {
		last = startDemo(r, "203.0.113.5:1111", "CF-Connecting-IP", "198.51.100."+strconv.Itoa(i), "X-Forwarded-For", "192.0.2."+strconv.Itoa(i)).Code
	}
	if last != http.StatusTooManyRequests {
		t.Fatalf("11th with forged headers: %d", last)
	}
}

func TestDemoRateLimit_UsesHeaderFromTrustedProxy(t *testing.T) {
	r := limitedRouter([]string{"10.0.0.0/8"}, "CF-Connecting-IP")
	for i := 1; i <= 10; i++ {
		if w := startDemo(r, "10.1.2.3:9", "CF-Connecting-IP", "198.51.100.1"); w.Code != http.StatusCreated {
			t.Fatalf("request %d: %d %s", i, w.Code, w.Body)
		}
	}
	if w := startDemo(r, "10.1.2.3:9", "CF-Connecting-IP", "198.51.100.1"); w.Code != http.StatusTooManyRequests {
		t.Fatalf("11th: %d", w.Code)
	}
	if w := startDemo(r, "10.1.2.3:9", "CF-Connecting-IP", "198.51.100.2"); w.Code != http.StatusCreated {
		t.Fatalf("other client: %d %s", w.Code, w.Body)
	}
}

func TestRateLimit_OnlyDemoRoute(t *testing.T) {
	r := limitedRouter(nil, "")
	for i := 0; i < 15; i++ {
		w := send(r, http.MethodPost, "/api/v1/auth/login", `{"email":"a@b.co","password":"x"}`, "X-Client", "android")
		if w.Code == http.StatusTooManyRequests {
			t.Fatalf("login request %d was rate limited", i+1)
		}
	}
}

func TestDemoRateLimit_TrustedPeerWithoutHeaderKeysOnSocketIP(t *testing.T) {
	r := limitedRouter([]string{"10.0.0.0/8"}, "")
	var last int
	for i := 1; i <= 11; i++ {
		n := strconv.Itoa(i)
		last = startDemo(r, "10.1.2.3:9", "X-Forwarded-For", "198.51.100."+n, "X-Real-IP", "192.0.2."+n).Code
	}
	if last != http.StatusTooManyRequests {
		t.Fatalf("11th with forged X-Forwarded-For/X-Real-IP: %d", last)
	}
}

// One IPv6 client owns a whole /64, so rotating addresses inside it must not buy fresh buckets.
func TestDemoRateLimit_IPv6AddressesInOne64ShareTheLimit(t *testing.T) {
	r := limitedRouter(nil, "")
	for i := 1; i <= 10; i++ {
		peer := "[2001:db8:1:2::" + strconv.Itoa(i) + "]:4000"
		if w := startDemo(r, peer); w.Code != http.StatusCreated {
			t.Fatalf("request %d: %d %s", i, w.Code, w.Body)
		}
	}
	if w := startDemo(r, "[2001:db8:1:2:aaaa::1]:4000"); w.Code != http.StatusTooManyRequests {
		t.Fatalf("11th from the same /64: %d", w.Code)
	}
	if w := startDemo(r, "[2001:db8:1:3::1]:4000"); w.Code != http.StatusCreated {
		t.Fatalf("other /64: %d %s", w.Code, w.Body)
	}
}
