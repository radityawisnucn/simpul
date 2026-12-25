package report

import (
	"testing"
	"time"
)

func TestStreakOf(t *testing.T) {
	d := func(n int) time.Time { return time.Date(2026, 12, n, 0, 0, 0, 0, time.UTC) }
	today := d(25)
	for _, c := range []struct {
		name             string
		days             []time.Time
		current, longest int
	}{
		{"nothing yet", nil, 0, 0},
		{"first day", []time.Time{d(25)}, 1, 1},
		{"up to yesterday is still alive", []time.Time{d(22), d(23), d(24)}, 3, 3},
		{"a missed day ends it", []time.Time{d(20), d(21), d(22), d(23)}, 0, 4},
		{"starts over after a gap", []time.Time{d(10), d(11), d(12), d(24), d(25)}, 2, 3},
		{"across a month", []time.Time{time.Date(2026, 11, 30, 0, 0, 0, 0, time.UTC), d(1)}, 0, 2},
	} {
		if cur, long := streakOf(c.days, today); cur != c.current || long != c.longest {
			t.Errorf("%s: %d, %d; want %d, %d", c.name, cur, long, c.current, c.longest)
		}
	}
}
