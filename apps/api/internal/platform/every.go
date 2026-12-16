package platform

import (
	"context"
	"log/slog"
	"time"
)

// Every runs fn immediately and then again interval plus jitter() after each run ends, until ctx is
// cancelled (spec 6.5). Runs never overlap, and Every returns only after an in-flight fn has finished.
// Errors and panics are logged by job name only: their text may hold user data.
func Every(ctx context.Context, interval time.Duration, jitter func() time.Duration, log *slog.Logger, name string, fn func(context.Context) error) {
	run := func() {
		start := time.Now()
		defer func() {
			if recover() != nil {
				log.Error("job panicked", "name", name)
			}
		}()
		if err := fn(ctx); err != nil {
			log.Error("job failed", "name", name)
			return
		}
		log.Info("job done", "name", name, "durationMs", time.Since(start).Milliseconds())
	}
	run()
	for {
		t := time.NewTimer(interval + jitter())
		select {
		case <-ctx.Done():
			t.Stop()
			return
		case <-t.C:
			run()
		}
	}
}
