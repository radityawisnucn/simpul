package platform

import (
	"context"
	"log/slog"
	"time"
)

// Every runs fn once at once and then every interval until ctx is cancelled. Runs never overlap,
// and Every returns only after an in-flight fn has finished. Errors are logged by job name only.
func Every(ctx context.Context, interval time.Duration, log *slog.Logger, name string, fn func(context.Context) error) {
	run := func() {
		start := time.Now()
		if err := fn(ctx); err != nil {
			log.Error("job failed", "name", name)
			return
		}
		log.Info("job done", "name", name, "durationMs", time.Since(start).Milliseconds())
	}
	run()
	t := time.NewTicker(interval)
	defer t.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case <-t.C:
			run()
		}
	}
}
