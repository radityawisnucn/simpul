package platform_test

import (
	"fmt"
	"sync"
	"testing"
	"time"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
)

type fakeClock struct {
	mu sync.Mutex
	t  time.Time
}

func newClock() *fakeClock {
	return &fakeClock{t: time.Date(2026, 12, 10, 8, 0, 0, 0, time.UTC)}
}

func (c *fakeClock) now() time.Time {
	c.mu.Lock()
	defer c.mu.Unlock()
	return c.t
}

func (c *fakeClock) advance(d time.Duration) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.t = c.t.Add(d)
}

func TestRateLimiter_AllowsUpToLimitThenRefuses(t *testing.T) {
	l := platform.NewRateLimiter(10, time.Hour, newClock().now)
	for i := 1; i <= 10; i++ {
		if ok, _ := l.Allow("a"); !ok {
			t.Fatalf("call %d refused, want allowed", i)
		}
	}
	ok, retry := l.Allow("a")
	if ok {
		t.Fatal("11th call allowed, want refused")
	}
	if retry <= 0 || retry > time.Hour {
		t.Fatalf("retryAfter = %v, want in (0, 1h]", retry)
	}
}

func TestRateLimiter_KeysAreIndependent(t *testing.T) {
	l := platform.NewRateLimiter(10, time.Hour, newClock().now)
	for i := 0; i < 11; i++ {
		l.Allow("a")
	}
	if ok, _ := l.Allow("b"); !ok {
		t.Fatal("key b refused after key a exhausted")
	}
}

func TestRateLimiter_WindowResets(t *testing.T) {
	c := newClock()
	l := platform.NewRateLimiter(10, time.Hour, c.now)
	for i := 0; i < 11; i++ {
		l.Allow("a")
	}
	c.advance(time.Hour)
	if ok, _ := l.Allow("a"); !ok {
		t.Fatal("call refused after window elapsed")
	}
}

func TestRateLimiter_DropsOldWindows(t *testing.T) {
	c := newClock()
	l := platform.NewRateLimiter(10, time.Hour, c.now)
	for i := 0; i < 1100; i++ {
		l.Allow(fmt.Sprintf("k%d", i))
	}
	if got := l.Len(); got != 1100 {
		t.Fatalf("Len = %d, want 1100", got)
	}
	c.advance(2 * time.Hour)
	l.Allow("fresh")
	if got := l.Len(); got != 1 {
		t.Fatalf("Len after sweep = %d, want 1", got)
	}
}

func TestRateLimiter_Concurrent(t *testing.T) {
	l := platform.NewRateLimiter(10, time.Hour, newClock().now)
	var wg sync.WaitGroup
	var mu sync.Mutex
	allowed := 0
	for i := 0; i < 100; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			if ok, _ := l.Allow("x"); ok {
				mu.Lock()
				allowed++
				mu.Unlock()
			}
		}()
	}
	wg.Wait()
	if allowed != 10 {
		t.Fatalf("allowed = %d, want 10", allowed)
	}
}

func TestLimitKey_IPv6SharesOneBucketPerSlash64(t *testing.T) {
	a := platform.LimitKey("2001:db8:1:2::1")
	if b := platform.LimitKey("2001:db8:1:2:ffff::9"); a != b {
		t.Fatalf("same /64 got different keys %q and %q", a, b)
	}
	if c := platform.LimitKey("2001:db8:1:3::1"); a == c {
		t.Fatalf("different /64 got the same key %q", a)
	}
}

func TestLimitKey_IPv4Unchanged(t *testing.T) {
	for in, want := range map[string]string{
		"203.0.113.5":        "203.0.113.5",
		"::ffff:203.0.113.5": "203.0.113.5",
		"not-an-ip":          "not-an-ip",
		"":                   "",
	} {
		if got := platform.LimitKey(in); got != want {
			t.Errorf("LimitKey(%q) = %q, want %q", in, got, want)
		}
	}
}
