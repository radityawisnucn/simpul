package httpapi

import (
	"context"

	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

// Reconciler runs the invariant queries of spec 8.4: invariant name to the ids that break it.
type Reconciler interface {
	Reconcile(context.Context) (map[string][]string, error)
}

func (s *server) Reconcile(ctx context.Context, _ ReconcileRequestObject) (ReconcileResponseObject, error) {
	broken, err := s.deps.Reconciler.Reconcile(ctx)
	if err != nil {
		return nil, err
	}
	ledger.LogDrift(ctx, s.deps.Logger, broken)
	if broken == nil {
		broken = map[string][]string{} // JSON `{}`, not null
	}
	return Reconcile200JSONResponse{Body: ReconcileResult{Ok: len(broken) == 0, Violations: broken}}, nil
}
