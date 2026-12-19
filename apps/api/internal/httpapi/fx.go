package httpapi

import (
	"context"

	openapi_types "github.com/oapi-codegen/runtime/types"

	"github.com/radityawisnucn/simpul/apps/api/internal/fx"
)

type FxService interface {
	Latest(ctx context.Context) (fx.Reference, error)
}

func (s *server) GetFxLatest(ctx context.Context, _ GetFxLatestRequestObject) (GetFxLatestResponseObject, error) {
	r, err := s.deps.Fx.Latest(ctx)
	if err != nil {
		return nil, err
	}
	return GetFxLatest200JSONResponse{Body: FxLatest{
		Base: FxLatestBaseUSD, Quote: FxLatestQuoteIDR, Rate: r.Rate.String(), RateDate: openapi_types.Date{Time: r.Date},
		Source: r.Source, FetchedAt: r.FetchedAt, Stale: r.Stale,
	}}, nil
}
