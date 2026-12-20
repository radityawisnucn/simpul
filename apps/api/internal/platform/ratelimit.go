package platform

import (
	"net/netip"
	"sync"
	"time"
)

const rateLimiterSweepThreshold = 1024

type rateWindow struct {
	start time.Time
	n     int
}

// RateLimiter allows at most limit calls per key in each fixed window.
// shortcut: state is per process, so the limit is only exact with a single API instance.
type RateLimiter struct {
	mu        sync.Mutex
	limit     int
	window    time.Duration
	now       func() time.Time
	windows   map[string]rateWindow
	lastSweep time.Time
}

func NewRateLimiter(limit int, window time.Duration, clock func() time.Time) *RateLimiter {
	return &RateLimiter{
		limit:     limit,
		window:    window,
		now:       clock,
		windows:   make(map[string]rateWindow),
		lastSweep: clock(),
	}
}

// Allow records a call for key. When refused, retryAfter is the time until the key's window ends.
func (l *RateLimiter) Allow(key string) (ok bool, retryAfter time.Duration) {
	l.mu.Lock()
	defer l.mu.Unlock()

	now := l.now()
	if len(l.windows) > rateLimiterSweepThreshold && now.Sub(l.lastSweep) >= l.window {
		for k, w := range l.windows {
			if !now.Before(w.start.Add(l.window)) {
				delete(l.windows, k)
			}
		}
		l.lastSweep = now
	}

	w, found := l.windows[key]
	if !found || !now.Before(w.start.Add(l.window)) {
		w = rateWindow{start: now}
	}
	if w.n >= l.limit {
		l.windows[key] = w
		return false, w.start.Add(l.window).Sub(now)
	}
	w.n++
	l.windows[key] = w
	return true, 0
}

// Len returns the number of tracked keys.
func (l *RateLimiter) Len() int {
	l.mu.Lock()
	defer l.mu.Unlock()
	return len(l.windows)
}

// LimitKey maps a client IP to its rate limit bucket. An IPv6 client owns a whole /64 and can
// rotate addresses inside it at will, so those addresses share one bucket. Anything that does
// not parse is returned as is.
func LimitKey(ip string) string {
	addr, err := netip.ParseAddr(ip)
	if err != nil {
		return ip
	}
	addr = addr.Unmap()
	if addr.Is4() {
		return addr.String()
	}
	return netip.PrefixFrom(addr, 64).Masked().String()
}
