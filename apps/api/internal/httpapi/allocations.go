package httpapi

import (
	"context"
	"net/http"

	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
)

func toAllocationLines(in []AllocationLine) []ledger.AllocationLine {
	out := make([]ledger.AllocationLine, len(in))
	for i, l := range in {
		out[i] = ledger.AllocationLine{EnvelopeID: l.EnvelopeId, AmountMinor: l.AmountMinor}
	}
	return out
}

func (s *server) CreateAllocation(ctx context.Context, req CreateAllocationRequestObject) (CreateAllocationResponseObject, error) {
	b := req.Body
	key, err := idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/allocations", b)
	if err != nil {
		return nil, err
	}
	in := ledger.AllocateInput{AccountID: b.AccountId, Lines: toAllocationLines(b.Lines)}
	if b.OccurredAt != nil {
		in.OccurredAt = *b.OccurredAt
	}
	d, err := s.deps.Journals.AllocateJournal(ctx, userIDFrom(ctx), key, in)
	if err != nil {
		return nil, err
	}
	return CreateAllocation201JSONResponse{Body: toJournalDetail(d)}, nil
}
