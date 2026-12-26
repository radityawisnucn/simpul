package httpapi

import (
	"context"
	"time"

	"github.com/google/uuid"
	openapi_types "github.com/oapi-codegen/runtime/types"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/envelope"
)

type EnvelopeService interface {
	Create(ctx context.Context, userID uuid.UUID, in envelope.CreateInput) (envelope.Envelope, error)
	List(ctx context.Context, userID uuid.UUID, includeArchived bool) (envelope.List, error)
	Get(ctx context.Context, userID, id uuid.UUID) (envelope.Envelope, error)
	Update(ctx context.Context, userID, id uuid.UUID, in envelope.UpdateInput) (envelope.Envelope, error)
	Archive(ctx context.Context, userID, id uuid.UUID) error
	Current(ctx context.Context, userID uuid.UUID) (envelope.Current, error)
	Shortfalls(ctx context.Context, userID, accountID uuid.UUID) ([]envelope.Shortfall, error)
}

func toEnvelopeDTO(e envelope.Envelope) Envelope {
	out := Envelope{
		Id: e.ID, Name: e.Name, IsSystem: e.IsSystem, Kind: e.Kind, Icon: e.Icon, Color: e.Color,
		BudgetPeriod: BudgetPeriod(e.Period), BudgetLimitMinor: e.LimitMinor, TargetMinor: e.TargetMinor,
		DefaultCategoryId: e.DefaultCategoryID, SortOrder: e.SortOrder, IsArchived: e.IsArchived, Version: int(e.Version), CreatedAt: e.CreatedAt,
		Total: toMoney(e.Total), Overspent: e.Overspent,
		Window: toWindow(e), SpentMinor: e.SpentMinor, RemainingMinor: e.RemainingMinor,
		RequiredPerPeriodMinor: e.RequiredPerPeriodMinor, TargetParts: make([]GoalPart, len(e.TargetParts)),
	}
	for i, p := range e.TargetParts {
		out.TargetParts[i] = GoalPart{Name: p.Name, AmountMinor: p.AmountMinor, Paid: &p.Paid}
	}
	if e.TargetDate != nil {
		out.TargetDate = &openapi_types.Date{Time: *e.TargetDate}
	}
	if e.Cells != nil {
		cells := make([]EnvelopeCell, len(e.Cells))
		for i, c := range e.Cells {
			cells[i] = EnvelopeCell{AccountId: c.AccountID, Balance: toMoney(c.Balance)}
		}
		out.Cells = &cells
	}
	return out
}

func toWindow(e envelope.Envelope) BudgetWindow {
	return BudgetWindow{
		Period: BudgetPeriod(e.Period),
		Start:  openapi_types.Date{Time: e.Window.Start},
		End:    openapi_types.Date{Time: e.Window.End},
	}
}

func partsOf(in *[]GoalPart) *[]envelope.GoalPart {
	if in == nil {
		return nil
	}
	out := make([]envelope.GoalPart, len(*in))
	for i, p := range *in {
		out[i] = envelope.GoalPart{Name: p.Name, AmountMinor: p.AmountMinor, Paid: p.Paid != nil && *p.Paid}
	}
	return &out
}

func dateOf(d *openapi_types.Date) *time.Time {
	if d == nil {
		return nil
	}
	return &d.Time
}

func (s *server) ListEnvelopes(ctx context.Context, req ListEnvelopesRequestObject) (ListEnvelopesResponseObject, error) {
	includeArchived := req.Params.IncludeArchived != nil && *req.Params.IncludeArchived
	l, err := s.deps.Envelopes.List(ctx, userIDFrom(ctx), includeArchived)
	if err != nil {
		return nil, err
	}
	items := make([]Envelope, len(l.Items))
	for i, e := range l.Items {
		items[i] = toEnvelopeDTO(e)
	}
	return ListEnvelopes200JSONResponse{Body: EnvelopeList{Items: items, Total: toMoney(l.Total)}}, nil
}

func (s *server) CreateEnvelope(ctx context.Context, req CreateEnvelopeRequestObject) (CreateEnvelopeResponseObject, error) {
	b := req.Body
	in := envelope.CreateInput{
		Name: b.Name, Kind: string(b.Kind), Icon: b.Icon, Color: b.Color,
		LimitMinor: b.BudgetLimitMinor, TargetMinor: b.TargetMinor, TargetDate: dateOf(b.TargetDate),
		DefaultCategoryID: b.DefaultCategoryId,
	}
	if parts := partsOf(b.TargetParts); parts != nil {
		in.TargetParts = *parts
	}
	if b.BudgetPeriod != nil {
		in.Period = string(*b.BudgetPeriod)
	}
	e, err := s.deps.Envelopes.Create(ctx, userIDFrom(ctx), in)
	if err != nil {
		return nil, err
	}
	return CreateEnvelope201JSONResponse{Body: toEnvelopeDTO(e)}, nil
}

func (s *server) GetEnvelope(ctx context.Context, req GetEnvelopeRequestObject) (GetEnvelopeResponseObject, error) {
	e, err := s.deps.Envelopes.Get(ctx, userIDFrom(ctx), req.Id)
	if err != nil {
		return nil, err
	}
	return GetEnvelope200JSONResponse{Body: toEnvelopeDTO(e)}, nil
}

func (s *server) UpdateEnvelope(ctx context.Context, req UpdateEnvelopeRequestObject) (UpdateEnvelopeResponseObject, error) {
	b := req.Body
	if b.Version == nil {
		return nil, &auth.ValidationError{Fields: []auth.FieldError{{Field: "version", Code: "REQUIRED"}}}
	}
	in := envelope.UpdateInput{
		Version: *b.Version, Name: b.Name, Icon: b.Icon, Color: b.Color,
		LimitMinor: b.BudgetLimitMinor, TargetMinor: b.TargetMinor, TargetDate: dateOf(b.TargetDate),
		TargetParts: partsOf(b.TargetParts), SortOrder: b.SortOrder,
	}
	var fe *auth.FieldError
	if in.DefaultCategoryID, in.SetDefaultCategory, fe = rawUUID(b.DefaultCategoryId, "defaultCategoryId"); fe != nil {
		return nil, &auth.ValidationError{Fields: []auth.FieldError{*fe}}
	}
	if b.Kind != nil {
		kind := string(*b.Kind)
		in.Kind = &kind
	}
	if b.BudgetPeriod != nil {
		period := string(*b.BudgetPeriod)
		in.Period = &period
	}
	e, err := s.deps.Envelopes.Update(ctx, userIDFrom(ctx), req.Id, in)
	if err != nil {
		return nil, err
	}
	return UpdateEnvelope200JSONResponse{Body: toEnvelopeDTO(e)}, nil
}

func (s *server) ArchiveEnvelope(ctx context.Context, req ArchiveEnvelopeRequestObject) (ArchiveEnvelopeResponseObject, error) {
	if err := s.deps.Envelopes.Archive(ctx, userIDFrom(ctx), req.Id); err != nil {
		return nil, err
	}
	return ArchiveEnvelope204Response{}, nil
}

func (s *server) GetCurrentBudget(ctx context.Context, _ GetCurrentBudgetRequestObject) (GetCurrentBudgetResponseObject, error) {
	c, err := s.deps.Envelopes.Current(ctx, userIDFrom(ctx))
	if err != nil {
		return nil, err
	}
	items := make([]BudgetEnvelope, len(c.Budgets))
	for i, e := range c.Budgets {
		over := []OverspentCell{}
		for _, cell := range e.OverspentCells() {
			over = append(over, OverspentCell{AccountId: cell.AccountID, BalanceMinor: cell.Balance.AmountMinor})
		}
		items[i] = BudgetEnvelope{
			Id: e.ID, Name: e.Name, Kind: EnvelopeKind(*e.Kind), TotalMinor: e.Total.AmountMinor,
			Window: toWindow(e), LimitMinor: e.LimitMinor, SpentMinor: e.SpentMinor, RemainingMinor: e.RemainingMinor,
			OverspentCells: over, RequiredPerPeriodMinor: e.RequiredPerPeriodMinor,
		}
	}
	return GetCurrentBudget200JSONResponse{Body: CurrentBudget{
		Period: IncomePeriod{
			Start:     openapi_types.Date{Time: c.Period.Start},
			End:       openapi_types.Date{Time: c.Period.End},
			Frequency: IncomePeriodFrequency(c.Frequency),
		},
		Currency:               Currency(c.Currency),
		FreeFundsTotalMinor:    c.FreeFundsTotalMinor,
		SafeToSpendPerDayMinor: c.SafeToSpendPerDayMinor,
		Projection:             BudgetProjection{ExpectedLeftMinor: c.ExpectedLeftMinor, IncomeDueMinor: c.IncomeDueMinor, BillsDueMinor: c.BillsDueMinor},
		Envelopes:              items,
	}}, nil
}
