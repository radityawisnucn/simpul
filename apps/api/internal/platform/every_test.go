package platform_test

import (
	"bytes"
	"context"
	"errors"
	"log/slog"
	"strings"
	"sync/atomic"
	"testing"
	"time"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
)

const everyDeadline = 5 * time.Second

func noJitter() time.Duration { return 0 }

func startEvery(ctx context.Context, interval time.Duration, log *slog.Logger, fn func(context.Context) error) <-chan struct{} {
	done := make(chan struct{})
	go func() {
		defer close(done)
		platform.Every(ctx, interval, noJitter, log, "job", fn)
	}()
	return done
}

func waitClosed(t *testing.T, ch <-chan struct{}, what string) {
	t.Helper()
	select {
	case <-ch:
	case <-time.After(everyDeadline):
		t.Fatalf("timed out waiting for %s", what)
	}
}

func TestEvery_RunsImmediatelyThenOnTick(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	var calls atomic.Int32
	third := make(chan struct{})
	done := startEvery(ctx, 10*time.Millisecond, slog.New(slog.DiscardHandler), func(context.Context) error {
		if calls.Add(1) == 3 {
			close(third)
		}
		return nil
	})
	waitClosed(t, third, "three calls")
	cancel()
	waitClosed(t, done, "Every to return")
	after := calls.Load()
	time.Sleep(50 * time.Millisecond)
	if calls.Load() != after {
		t.Fatalf("fn kept running after Every returned")
	}
}

func TestEvery_AddsJitterBeforeEachLaterRun(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	const jitter = 150 * time.Millisecond
	runs := make(chan time.Time, 2)
	done := make(chan struct{})
	go func() {
		defer close(done)
		platform.Every(ctx, time.Millisecond, func() time.Duration { return jitter }, slog.New(slog.DiscardHandler), "job",
			func(context.Context) error {
				select {
				case runs <- time.Now():
				default:
				}
				return nil
			})
	}()
	first, second := <-runs, <-runs
	cancel()
	waitClosed(t, done, "Every to return")
	if gap := second.Sub(first); gap < jitter {
		t.Fatalf("second run %v after the first, want at least interval plus jitter %v", gap, jitter)
	}
}

func TestEvery_RunsOnceImmediately(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	first := make(chan struct{})
	done := startEvery(ctx, time.Hour, slog.New(slog.DiscardHandler), func(context.Context) error {
		close(first)
		return nil
	})
	waitClosed(t, first, "the immediate run")
	cancel()
	waitClosed(t, done, "Every to return")
}

func TestEvery_WaitsForInFlightRun(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	started, release := make(chan struct{}), make(chan struct{})
	done := startEvery(ctx, time.Hour, slog.New(slog.DiscardHandler), func(context.Context) error {
		close(started)
		<-release
		return nil
	})
	waitClosed(t, started, "fn to start")
	cancel()
	select {
	case <-done:
		t.Fatal("Every returned while fn was still running")
	case <-time.After(100 * time.Millisecond):
	}
	close(release)
	waitClosed(t, done, "Every to return after fn finished")
}

func TestEvery_ErrorIsLoggedNotFatal(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	var buf bytes.Buffer
	var calls atomic.Int32
	third := make(chan struct{})
	done := startEvery(ctx, 10*time.Millisecond, slog.New(slog.NewJSONHandler(&buf, nil)), func(context.Context) error {
		n := calls.Add(1)
		if n == 3 {
			close(third)
		}
		if n <= 2 {
			return errors.New("secret detail")
		}
		return nil
	})
	waitClosed(t, third, "a run after two failures")
	cancel()
	waitClosed(t, done, "Every to return")
	out := buf.String()
	if !strings.Contains(out, `"name":"job"`) || !strings.Contains(out, `"level":"ERROR"`) {
		t.Fatalf("error not logged with the job name: %s", out)
	}
	if strings.Contains(out, "secret detail") {
		t.Fatalf("error detail leaked into the log: %s", out)
	}
}

// A panic in one job must not take the API down, and the panic value (which may hold request data) stays out of the log.
func TestEvery_PanicIsLoggedNotFatal(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	var buf bytes.Buffer
	var calls atomic.Int32
	third := make(chan struct{})
	done := startEvery(ctx, 10*time.Millisecond, slog.New(slog.NewJSONHandler(&buf, nil)), func(context.Context) error {
		n := calls.Add(1)
		if n == 3 {
			close(third)
		}
		if n <= 2 {
			panic("secret detail")
		}
		return nil
	})
	waitClosed(t, third, "a run after two panics")
	cancel()
	waitClosed(t, done, "Every to return")
	out := buf.String()
	if !strings.Contains(out, `"name":"job"`) || !strings.Contains(out, `"level":"ERROR"`) {
		t.Fatalf("panic not logged with the job name: %s", out)
	}
	if strings.Contains(out, "secret detail") {
		t.Fatalf("panic value leaked into the log: %s", out)
	}
}
