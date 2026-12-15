package httpapi

import (
	"context"

	"github.com/radityawisnucn/simpul/apps/api/internal/catalog"
)

// CatalogSource lists the institutions a Wallet may use.
type CatalogSource interface {
	Institutions() []catalog.Institution
}

func (s *server) GetOnboardingCatalog(_ context.Context, _ GetOnboardingCatalogRequestObject) (GetOnboardingCatalogResponseObject, error) {
	src := s.deps.Catalog.Institutions()
	out := make([]CatalogInstitution, len(src))
	for i, in := range src {
		out[i] = CatalogInstitution{
			Code: in.Code, Name: in.Name, Type: AccountType(in.Type),
			Currency: Currency(in.Currency), Budgeted: in.Budgeted,
		}
	}
	return GetOnboardingCatalog200JSONResponse{Body: Catalog{Institutions: out, Currencies: []Currency{CurrencyIDR, CurrencyUSD}}}, nil
}
