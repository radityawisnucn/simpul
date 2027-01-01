package httpapi

import (
	"context"

	"github.com/radityawisnucn/simpul/apps/api/internal/market"
)

type MarketService interface {
	Price(ctx context.Context, class, symbol string) (market.Price, error)
}

func (s *server) GetMarketPrice(ctx context.Context, req GetMarketPriceRequestObject) (GetMarketPriceResponseObject, error) {
	p, err := s.deps.Market.Price(ctx, string(req.Params.AssetClass), req.Params.Symbol)
	if err != nil {
		return nil, err
	}
	return GetMarketPrice200JSONResponse{Body: MarketPrice{
		Symbol: p.Symbol, Usd: p.USD, Idr: p.IDR, Source: p.Source, FetchedAt: p.FetchedAt, Stale: p.Stale,
	}}, nil
}
