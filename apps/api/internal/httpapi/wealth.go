package httpapi

import (
	"context"
	"net/http"
	"time"

	"github.com/google/uuid"
	openapi_types "github.com/oapi-codegen/runtime/types"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/wealth"
)

type WealthService interface {
	Create(ctx context.Context, userID uuid.UUID, in wealth.CreateInput) (wealth.Asset, error)
	List(ctx context.Context, userID uuid.UUID, in wealth.ListInput) ([]wealth.Group, error)
	Update(ctx context.Context, userID, id uuid.UUID, in wealth.UpdateInput) (wealth.Asset, error)
	Archive(ctx context.Context, userID, id uuid.UUID) error
	Sell(ctx context.Context, userID uuid.UUID, key idempotency.Key, id uuid.UUID, in wealth.SellInput) (wealth.Sale, error)
	Swap(ctx context.Context, userID uuid.UUID, in wealth.SwapInput) (wealth.SwapResult, error)
	Summary(ctx context.Context, userID uuid.UUID, display string) (wealth.Summary, error)
}

func wealthMoney(m wealth.Money) Money {
	return Money{AmountMinor: m.AmountMinor, Currency: Currency(m.Currency)}
}

func wealthMoneyPtr(m *wealth.Money) *Money {
	if m == nil {
		return nil
	}
	out := wealthMoney(*m)
	return &out
}

func dateOut(t *time.Time) *openapi_types.Date {
	if t == nil {
		return nil
	}
	return &openapi_types.Date{Time: *t}
}

func dateIn(d *openapi_types.Date) *time.Time {
	if d == nil {
		return nil
	}
	return &d.Time
}

func toAssetDTO(a wealth.Asset) Asset {
	return Asset{
		Id: a.ID, AssetClass: AssetClass(a.Class), Name: a.Name, Symbol: a.Symbol, Quantity: a.Quantity,
		AvgBuyPrice: a.AvgBuyPrice, CurrentPrice: a.CurrentPrice, QuoteCurrency: Currency(a.QuoteCurrency),
		MaturityDate: dateOut(a.MaturityDate), InterestRatePct: a.InterestRatePct, Note: a.Note,
		PriceUpdatedAt: a.PriceUpdatedAt, IsArchived: a.IsArchived, Version: a.Version, CreatedAt: a.CreatedAt,
		Value: wealthMoney(a.Value), Cost: wealthMoneyPtr(a.Cost), UnrealizedPnl: wealthMoneyPtr(a.PnL), UnrealizedPnlPct: a.PnLPct,
		FollowsMarket: a.FollowsMarket,
	}
}

func (s *server) ListAssets(ctx context.Context, req ListAssetsRequestObject) (ListAssetsResponseObject, error) {
	in := wealth.ListInput{IncludeArchived: req.Params.IncludeArchived != nil && *req.Params.IncludeArchived}
	if req.Params.AssetClass != nil {
		c := string(*req.Params.AssetClass)
		in.Class = &c
	}
	groups, err := s.deps.Wealth.List(ctx, userIDFrom(ctx), in)
	if err != nil {
		return nil, err
	}
	out := AssetList{Groups: make([]AssetGroup, len(groups))}
	for i, g := range groups {
		assets := make([]Asset, len(g.Assets))
		for j, a := range g.Assets {
			assets[j] = toAssetDTO(a)
		}
		out.Groups[i] = AssetGroup{AssetClass: AssetClass(g.Class), Assets: assets}
	}
	return ListAssets200JSONResponse{Body: out}, nil
}

func (s *server) CreateAsset(ctx context.Context, req CreateAssetRequestObject) (CreateAssetResponseObject, error) {
	b := req.Body
	in := wealth.CreateInput{
		Class: string(b.AssetClass), Name: b.Name, Symbol: b.Symbol, AvgBuyPrice: b.AvgBuyPrice, CurrentPrice: b.CurrentPrice,
		QuoteCurrency: string(b.QuoteCurrency), MaturityDate: dateIn(b.MaturityDate), InterestRatePct: b.InterestRatePct, Note: b.Note,
		FollowsMarket: b.FollowsMarket != nil && *b.FollowsMarket,
	}
	if b.Quantity != nil {
		in.Quantity = *b.Quantity
	}
	a, err := s.deps.Wealth.Create(ctx, userIDFrom(ctx), in)
	if err != nil {
		return nil, err
	}
	return CreateAsset201JSONResponse{Body: toAssetDTO(a)}, nil
}

func (s *server) UpdateAsset(ctx context.Context, req UpdateAssetRequestObject) (UpdateAssetResponseObject, error) {
	b := req.Body
	if b.Version == nil {
		return nil, &auth.ValidationError{Fields: []auth.FieldError{{Field: "version", Code: "REQUIRED"}}}
	}
	a, err := s.deps.Wealth.Update(ctx, userIDFrom(ctx), req.Id, wealth.UpdateInput{
		Version: *b.Version, Name: b.Name, Symbol: b.Symbol, Quantity: b.Quantity, AvgBuyPrice: b.AvgBuyPrice,
		CurrentPrice: b.CurrentPrice, MaturityDate: dateIn(b.MaturityDate), InterestRatePct: b.InterestRatePct, Note: b.Note,
		FollowsMarket: b.FollowsMarket,
	})
	if err != nil {
		return nil, err
	}
	return UpdateAsset200JSONResponse{Body: toAssetDTO(a)}, nil
}

func (s *server) SwapAssets(ctx context.Context, req SwapAssetsRequestObject) (SwapAssetsResponseObject, error) {
	b := req.Body
	var missing []auth.FieldError
	if b.FromVersion == nil {
		missing = append(missing, auth.FieldError{Field: "fromVersion", Code: "REQUIRED"})
	}
	if b.ToVersion == nil {
		missing = append(missing, auth.FieldError{Field: "toVersion", Code: "REQUIRED"})
	}
	if len(missing) > 0 {
		return nil, &auth.ValidationError{Fields: missing}
	}
	r, err := s.deps.Wealth.Swap(ctx, userIDFrom(ctx), wealth.SwapInput{
		FromID: b.FromId, FromVersion: *b.FromVersion, FromQuantity: b.FromQuantity,
		ToID: b.ToId, ToVersion: *b.ToVersion, ToQuantity: b.ToQuantity,
	})
	if err != nil {
		return nil, err
	}
	return SwapAssets200JSONResponse{Body: AssetSwapResult{From: toAssetDTO(r.From), To: toAssetDTO(r.To)}}, nil
}

func (s *server) SellAsset(ctx context.Context, req SellAssetRequestObject) (SellAssetResponseObject, error) {
	key, err := idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/assets/"+req.Id.String()+"/sell", req.Body)
	if err != nil {
		return nil, err
	}
	b := req.Body
	if b.Version == nil {
		return nil, &auth.ValidationError{Fields: []auth.FieldError{{Field: "version", Code: "REQUIRED"}}}
	}
	r, err := s.deps.Wealth.Sell(ctx, userIDFrom(ctx), key, req.Id, wealth.SellInput{
		Version: *b.Version, Quantity: b.Quantity, AccountID: b.AccountId, AmountMinor: b.AmountMinor, Note: b.Note,
	})
	if err != nil {
		return nil, err
	}
	return SellAsset201JSONResponse{Body: AssetSale{Asset: toAssetDTO(r.Asset), JournalId: r.JournalID, AccountBalanceMinor: r.AccountBalanceMinor}}, nil
}

func (s *server) ArchiveAsset(ctx context.Context, req ArchiveAssetRequestObject) (ArchiveAssetResponseObject, error) {
	if err := s.deps.Wealth.Archive(ctx, userIDFrom(ctx), req.Id); err != nil {
		return nil, err
	}
	return ArchiveAsset204Response{}, nil
}

func (s *server) GetWealthSummary(ctx context.Context, req GetWealthSummaryRequestObject) (GetWealthSummaryResponseObject, error) {
	display := ""
	if req.Params.DisplayCurrency != nil {
		display = string(*req.Params.DisplayCurrency)
	}
	sm, err := s.deps.Wealth.Summary(ctx, userIDFrom(ctx), display)
	if err != nil {
		return nil, err
	}
	out := WealthSummary{
		DisplayCurrency: Currency(sm.DisplayCurrency), AccountsTotal: wealthMoney(sm.AccountsTotal),
		TotalInvestments: wealthMoney(sm.TotalInvestments), Debts: wealthMoney(sm.Debts), NetWorth: wealthMoney(sm.NetWorth),
		Allocation: make([]WealthAllocation, len(sm.Allocation)), Assets: make([]WealthAsset, len(sm.Assets)),
	}
	for i, a := range sm.Allocation {
		out.Allocation[i] = WealthAllocation{AssetClass: AssetClass(a.Class), Value: wealthMoney(a.Value), SharePct: a.SharePct}
	}
	for i, a := range sm.Assets {
		out.Assets[i] = WealthAsset{Id: a.ID, AssetClass: AssetClass(a.Class), Name: a.Name, Symbol: a.Symbol,
			QuoteCurrency: Currency(a.QuoteCurrency), Value: wealthMoney(a.Value), UnrealizedPnl: wealthMoneyPtr(a.PnL), UnrealizedPnlPct: a.PnLPct}
	}
	if sm.PnL != nil {
		out.UnrealizedPnl = &WealthPnl{Amount: wealthMoney(sm.PnL.Amount), Pct: sm.PnL.Pct}
	}
	if sm.Fx != nil {
		out.Fx = &WealthFx{Rate: sm.Fx.Rate, RateDate: openapi_types.Date{Time: sm.Fx.RateDate}, RateFetchedAt: sm.Fx.FetchedAt, Stale: sm.Fx.Stale}
	}
	return GetWealthSummary200JSONResponse{Body: out}, nil
}
