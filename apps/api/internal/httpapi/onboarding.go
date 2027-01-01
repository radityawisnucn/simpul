package httpapi

import (
	"context"
	"net/http"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/catalog"
	"github.com/radityawisnucn/simpul/apps/api/internal/category"
	"github.com/radityawisnucn/simpul/apps/api/internal/envelope"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/onboarding"
)

// CatalogSource lists the institutions a Wallet may use.
type CatalogSource interface {
	Institutions() []catalog.Institution
}

// CategorySource lists the system categories.
type CategorySource interface {
	List(ctx context.Context) ([]category.Category, error)
}

func (s *server) GetOnboardingCatalog(ctx context.Context, _ GetOnboardingCatalogRequestObject) (GetOnboardingCatalogResponseObject, error) {
	cats, err := s.deps.Categories.List(ctx)
	if err != nil {
		return nil, err
	}
	categories := make([]CatalogCategory, len(cats))
	for i, c := range cats {
		categories[i] = CatalogCategory{Id: c.ID, Code: c.Code, Type: CatalogCategoryType(c.Type), Icon: c.Icon}
		if c.Parent != "" {
			categories[i].Parent = &c.Parent
		}
	}
	src := s.deps.Catalog.Institutions()
	out := make([]CatalogInstitution, len(src))
	for i, in := range src {
		out[i] = CatalogInstitution{
			Code: in.Code, Name: in.Name, Type: AccountType(in.Type),
			Currency: Currency(in.Currency), Budgeted: in.Budgeted,
		}
	}
	return GetOnboardingCatalog200JSONResponse{Body: Catalog{Institutions: out, Currencies: []Currency{CurrencyIDR, CurrencyUSD}, Categories: categories}}, nil
}

type OnboardingService interface {
	Complete(ctx context.Context, userID uuid.UUID, key idempotency.Key, in onboarding.Input) (onboarding.Result, error)
	Sample(ctx context.Context, userID uuid.UUID, key idempotency.Key) (onboarding.Result, error)
	SampleSpace(ctx context.Context, userID uuid.UUID, key idempotency.Key) (auth.Space, error)
}

func (s *server) CompleteOnboarding(ctx context.Context, req CompleteOnboardingRequestObject) (CompleteOnboardingResponseObject, error) {
	b := req.Body
	key, err := idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/onboarding/complete", b)
	if err != nil {
		return nil, err
	}
	p := b.Profile
	in := onboarding.Input{
		Profile: onboarding.Profile{
			Locale: string(p.Locale), BaseCurrency: string(p.BaseCurrency), Timezone: p.Timezone,
			IncomeFrequency: string(p.IncomeFrequency), IncomeAnchor: dateOf(p.IncomeAnchor),
		},
		Accounts:    make([]onboarding.AccountInput, len(b.Accounts)),
		Envelopes:   make([]onboarding.EnvelopeInput, len(b.Envelopes)),
		Allocations: make([]onboarding.Allocation, len(b.Allocations)),
	}
	for i, a := range b.Accounts {
		ci := account.CreateInput{Name: a.Name, InstitutionCode: a.InstitutionCode, IsBudgeted: a.IsBudgeted, CardDesign: a.CardDesign}
		if a.Type != nil {
			ci.Type = string(*a.Type)
		}
		if a.InstitutionName != nil {
			ci.InstitutionName = *a.InstitutionName
		}
		if a.Currency != nil {
			ci.Currency = string(*a.Currency)
		}
		if a.OpeningBalanceMinor != nil {
			ci.OpeningBalanceMinor = *a.OpeningBalanceMinor
		}
		in.Accounts[i] = onboarding.AccountInput{ClientRef: a.ClientRef, ParentRef: a.ParentRef, Account: ci}
	}
	for i, e := range b.Envelopes {
		ci := envelope.CreateInput{
			Name: e.Name, Kind: string(e.Kind), Icon: e.Icon,
			LimitMinor: e.BudgetLimitMinor, TargetMinor: e.TargetMinor, TargetDate: dateOf(e.TargetDate),
		}
		if e.BudgetPeriod != nil {
			ci.Period = string(*e.BudgetPeriod)
		}
		if parts := partsOf(e.TargetParts); parts != nil {
			ci.TargetParts = *parts
		}
		in.Envelopes[i] = onboarding.EnvelopeInput{ClientRef: e.ClientRef, CategoryCode: e.CategoryCode, Envelope: ci}
	}
	for i, a := range b.Allocations {
		in.Allocations[i] = onboarding.Allocation{AccountRef: a.AccountRef, EnvelopeRef: a.EnvelopeRef, AmountMinor: a.AmountMinor}
	}
	if b.Assets != nil {
		in.Assets = len(*b.Assets)
	}
	if b.RecurringItems != nil {
		for _, r := range *b.RecurringItems {
			in.Bills = append(in.Bills, onboarding.Bill{
				Name: r.Name, AccountRef: r.AccountRef, EnvelopeRef: r.EnvelopeRef, AmountMinor: r.AmountMinor, DueDay: r.DueDay,
			})
		}
	}

	res, err := s.deps.Onboarding.Complete(ctx, userIDFrom(ctx), key, in)
	if err != nil {
		return nil, err
	}
	out := OnboardingResult{IsOnboarded: true, Accounts: toRefs(res.Accounts), Envelopes: toRefs(res.Envelopes)}
	return CompleteOnboarding201JSONResponse{Body: out}, nil
}

func (s *server) SeedSampleData(ctx context.Context, req SeedSampleDataRequestObject) (SeedSampleDataResponseObject, error) {
	key, err := idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/onboarding/sample", nil)
	if err != nil {
		return nil, err
	}
	res, err := s.deps.Onboarding.Sample(ctx, userIDFrom(ctx), key)
	if err != nil {
		return nil, err
	}
	return SeedSampleData201JSONResponse{Body: OnboardingResult{IsOnboarded: true, Accounts: toRefs(res.Accounts), Envelopes: toRefs(res.Envelopes)}}, nil
}

func toRefs(refs []onboarding.Ref) []OnboardingRef {
	out := make([]OnboardingRef, len(refs))
	for i, r := range refs {
		out[i] = OnboardingRef{ClientRef: r.ClientRef, Id: r.ID}
	}
	return out
}
