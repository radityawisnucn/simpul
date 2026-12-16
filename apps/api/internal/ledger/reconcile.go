package ledger

import (
	"context"
	"fmt"

	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// Reconcile runs the invariant queries of spec 8.4 over every user and returns, per invariant,
// the ids that break it. An empty map is healthy. Tests use it now; the daily job in TKT-24 will too.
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
