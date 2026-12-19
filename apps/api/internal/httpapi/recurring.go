package httpapi

import (
	"context"
	"encoding/json"
	"net/http"

	"github.com/google/uuid"
	openapi_types "github.com/oapi-codegen/runtime/types"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/recurring"
)

type RecurringService interface {
	List(ctx context.Context, userID uuid.UUID) (recurring.List, error)
	Create(ctx context.Context, userID uuid.UUID, in recurring.CreateInput) (recurring.Item, error)
	Update(ctx context.Context, userID, id uuid.UUID, in recurring.UpdateInput) (recurring.Item, error)
	Delete(ctx context.Context, userID, id uuid.UUID) error
	Settle(ctx context.Context, userID uuid.UUID, key idempotency.Key, id uuid.UUID, in recurring.SettleInput) (ledger.JournalDetail, error)
}

func toRecurringItem(it recurring.Item) RecurringItem {
	return RecurringItem{
		Id: it.ID, Kind: RecurringKind(it.Kind), Name: it.Name, AmountMinor: it.AmountMinor, Currency: Currency(it.Currency),
		AccountId: it.AccountID, EnvelopeId: it.EnvelopeID, CategoryId: it.CategoryID, Cycle: RecurringCycle(it.Cycle),
		AnchorDate: openapi_types.Date{Time: it.AnchorDate}, NextDueDate: openapi_types.Date{Time: it.NextDueDate},
		DaysUntilDue: it.DaysUntilDue, MonthlyEquivalentMinor: it.MonthlyEquivalentMinor, IsActive: it.IsActive,
		Note: it.Note, LastSettledAt: it.LastSettledAt, CreatedAt: it.CreatedAt,
	}
}

func (s *server) ListRecurringItems(ctx context.Context, _ ListRecurringItemsRequestObject) (ListRecurringItemsResponseObject, error) {
	l, err := s.deps.Recurring.List(ctx, userIDFrom(ctx))
	if err != nil {
		return nil, err
	}
	items := make([]RecurringItem, len(l.Items))
	for i, it := range l.Items {
		items[i] = toRecurringItem(it)
	}
	return ListRecurringItems200JSONResponse{Body: RecurringItemList{
		Items: items, Currency: Currency(l.Currency), MonthlyTotalMinor: l.MonthlyTotalMinor, MonthlyTotalExcludesForeign: l.ExcludesForeign,
	}}, nil
}

func (s *server) CreateRecurringItem(ctx context.Context, req CreateRecurringItemRequestObject) (CreateRecurringItemResponseObject, error) {
	b := req.Body
	it, err := s.deps.Recurring.Create(ctx, userIDFrom(ctx), recurring.CreateInput{
		Kind: string(b.Kind), Name: b.Name, AmountMinor: b.AmountMinor, AccountID: b.AccountId, EnvelopeID: b.EnvelopeId,
		CategoryID: b.CategoryId, Cycle: recurring.Cycle(b.Cycle), AnchorDate: b.AnchorDate.Time, Note: b.Note,
	})
	if err != nil {
		return nil, err
	}
	return CreateRecurringItem201JSONResponse{Body: toRecurringItem(it)}, nil
}

func (s *server) UpdateRecurringItem(ctx context.Context, req UpdateRecurringItemRequestObject) (UpdateRecurringItemResponseObject, error) {
	b := req.Body
	in := recurring.UpdateInput{Name: b.Name, AmountMinor: b.AmountMinor, AccountID: b.AccountId, IsActive: b.IsActive}
	if b.Cycle != nil {
		c := recurring.Cycle(*b.Cycle)
		in.Cycle = &c
	}
	if b.AnchorDate != nil {
		in.AnchorDate = &b.AnchorDate.Time
	}
	var fields []auth.FieldError
	var fe *auth.FieldError
	if in.EnvelopeID, in.SetEnvelope, fe = rawUUID(b.EnvelopeId, "envelopeId"); fe != nil {
		fields = append(fields, *fe)
	}
	if in.CategoryID, in.SetCategory, fe = rawUUID(b.CategoryId, "categoryId"); fe != nil {
		fields = append(fields, *fe)
	}
	if len(b.Note) > 0 {
		in.SetNote = true
		if json.Unmarshal(b.Note, &in.Note) != nil {
			fields = append(fields, auth.FieldError{Field: "note", Code: "INVALID"})
		}
	}
	if len(fields) > 0 {
		return nil, &auth.ValidationError{Fields: fields}
	}
	it, err := s.deps.Recurring.Update(ctx, userIDFrom(ctx), req.Id, in)
	if err != nil {
		return nil, err
	}
	return UpdateRecurringItem200JSONResponse{Body: toRecurringItem(it)}, nil
}

func (s *server) DeleteRecurringItem(ctx context.Context, req DeleteRecurringItemRequestObject) (DeleteRecurringItemResponseObject, error) {
	if err := s.deps.Recurring.Delete(ctx, userIDFrom(ctx), req.Id); err != nil {
		return nil, err
	}
	return DeleteRecurringItem204Response{}, nil
}

func (s *server) SettleRecurringItem(ctx context.Context, req SettleRecurringItemRequestObject) (SettleRecurringItemResponseObject, error) {
	key, err := idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/recurring-items/"+req.Id.String()+"/settle", req.Body)
	if err != nil {
		return nil, err
	}
	var in recurring.SettleInput
	if b := req.Body; b != nil {
		in.AmountMinor = b.AmountMinor
		if b.OccurredAt != nil {
			in.OccurredAt = *b.OccurredAt
		}
	}
	d, err := s.deps.Recurring.Settle(ctx, userIDFrom(ctx), key, req.Id, in)
	if err != nil {
		return nil, err
	}
	return SettleRecurringItem201JSONResponse{Body: toJournalDetail(d)}, nil
}
