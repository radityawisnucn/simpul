package ledger

import (
	"context"
	"fmt"
	"log/slog"
	"sort"

	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// Reconcile runs the invariant queries of spec 8.4 over every user and returns, per invariant,
// the ids that break it. An empty map is healthy. The tests, the daily job (LogReconcile) and
// POST /admin/reconcile use it.
func Reconcile(ctx context.Context, db store.DBTX) (map[string][]string, error) {
	q := store.New(db)
	checks := []struct {
		name string
		run  func(context.Context) ([]string, error)
	}{
		{"INV-1", q.ReconcileBalances},
		{"INV-2a", q.ReconcileCells},
		{"INV-2b", q.ReconcileBudgetedSums},
		{"INV-4", q.ReconcileZeroSums},
		{"INV-7", q.ReconcileArchived},
		{"INV-8", q.ReconcileCurrencies},
		{"INV-9", q.ReconcileWalletsWithPockets},
	}
	broken := map[string][]string{}
	for _, c := range checks {
		refs, err := c.run(ctx)
		if err != nil {
			return nil, fmt.Errorf("ledger: reconcile %s: %w", c.name, err)
		}
		if len(refs) > 0 {
			broken[c.name] = refs
		}
	}
	return broken, nil
}

// Reconcile is the service entry for POST /admin/reconcile.
func (s *Service) Reconcile(ctx context.Context) (map[string][]string, error) {
	return Reconcile(ctx, s.pool)
}

// LogReconcile is the daily job (FR-SYS-06): drift is logged at error level, one record per broken
// invariant with the ids that break it, and is not an error of the job. A failed query is returned.
func LogReconcile(ctx context.Context, db store.DBTX, log *slog.Logger) error {
	broken, err := Reconcile(ctx, db)
	if err != nil {
		return err
	}
	if len(broken) == 0 {
		log.InfoContext(ctx, "reconciliation clean")
		return nil
	}
	LogDrift(ctx, log, broken)
	return nil
}

// LogDrift logs one error record per broken invariant with the ids that break it (FR-SYS-06).
// The daily job and POST /admin/reconcile both call it.
func LogDrift(ctx context.Context, log *slog.Logger, broken map[string][]string) {
	names := make([]string, 0, len(broken))
	for name := range broken {
		names = append(names, name)
	}
	sort.Strings(names)
	for _, name := range names {
		log.ErrorContext(ctx, "reconciliation drift", "invariant", name, "count", len(broken[name]), "ids", broken[name])
	}
}
