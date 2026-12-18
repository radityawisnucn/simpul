package httpapi

import (
	"context"
	"net/http"

	"github.com/google/uuid"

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

func (s *server) GetLastAllocation(ctx context.Context, req GetLastAllocationRequestObject) (GetLastAllocationResponseObject, error) {
	l, err := s.deps.Journals.LastAllocation(ctx, userIDFrom(ctx), req.Params.AccountId)
	if err != nil {
		return nil, err
	}
	out := LastAllocation{Lines: make([]AllocationLine, len(l.Lines))}
	for i, line := range l.Lines {
		out.Lines[i] = AllocationLine{EnvelopeId: line.EnvelopeID, AmountMinor: line.AmountMinor}
	}
	if l.JournalID != uuid.Nil {
		out.JournalId, out.OccurredAt = &l.JournalID, &l.OccurredAt
	}
	return GetLastAllocation200JSONResponse{Body: out}, nil
}

func (s *server) GetAllocationShortfalls(ctx context.Context, req GetAllocationShortfallsRequestObject) (GetAllocationShortfallsResponseObject, error) {
	list, err := s.deps.Envelopes.Shortfalls(ctx, userIDFrom(ctx), req.Params.AccountId)
	if err != nil {
		return nil, err
	}
	items := make([]AllocationShortfall, len(list))
	for i, sf := range list {
		items[i] = AllocationShortfall{EnvelopeId: sf.EnvelopeID, SuggestedMinor: sf.SuggestedMinor, Basis: AllocationShortfallBasis(sf.Basis)}
	}
	return GetAllocationShortfalls200JSONResponse{Body: AllocationShortfalls{Items: items}}, nil
}
