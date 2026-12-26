package httpapi

import (
	"context"
	"time"

	"github.com/google/uuid"
	openapi_types "github.com/oapi-codegen/runtime/types"

	"github.com/radityawisnucn/simpul/apps/api/internal/budget"
	"github.com/radityawisnucn/simpul/apps/api/internal/report"
)

type ReportService interface {
	Summary(ctx context.Context, userID uuid.UUID, displayCurrency string) (report.Summary, error)
	Cashflow(ctx context.Context, userID uuid.UUID, accountID *uuid.UUID, from, to time.Time, granularity string) (report.Cashflow, error)
	Categories(ctx context.Context, userID uuid.UUID, accountID *uuid.UUID, income bool, from, to time.Time) (report.Categories, error)
	Ratio(ctx context.Context, userID uuid.UUID) (report.Ratio, error)
	Streak(ctx context.Context, userID uuid.UUID, from, to time.Time) (report.Streak, error)
}

func toReportPeriod(w budget.Window) ReportPeriod {
	return ReportPeriod{Start: openapi_types.Date{Time: w.Start}, End: openapi_types.Date{Time: w.End}}
}

// excludedOf maps the shared fields of the three report bodies.
func excludedOf(e report.Excluded) (approximated, foreign bool, count int) {
	return e.Approximated, e.ForeignCurrencyExcluded, e.ExcludedJournalCount
}

func (s *server) GetReportSummary(ctx context.Context, req GetReportSummaryRequestObject) (GetReportSummaryResponseObject, error) {
	var display string
	if req.Params.DisplayCurrency != nil {
		display = *req.Params.DisplayCurrency
	}
	r, err := s.deps.Reports.Summary(ctx, userIDFrom(ctx), display)
	if err != nil {
		return nil, err
	}
	approximated, foreign, excluded := excludedOf(r.Excluded)
	return GetReportSummary200JSONResponse{Body: ReportSummary{
		Approximated: approximated, ForeignCurrencyExcluded: foreign, ExcludedJournalCount: excluded,
		Currency: Currency(r.Currency), Period: toReportPeriod(r.Period),
		NetWorthMinor: r.NetWorthMinor, PeriodInflowMinor: r.PeriodInflowMinor, PeriodOutflowMinor: r.PeriodOutflowMinor,
		FreeFundsTotalMinor: r.FreeFundsTotalMinor,
	}}, nil
}

func (s *server) GetReportCashflow(ctx context.Context, req GetReportCashflowRequestObject) (GetReportCashflowResponseObject, error) {
	p := req.Params
	r, err := s.deps.Reports.Cashflow(ctx, userIDFrom(ctx), p.AccountId, p.From.Time, p.To.Time, string(p.Granularity))
	if err != nil {
		return nil, err
	}
	series := make([]ReportCashflowPoint, len(r.Series))
	for i, pt := range r.Series {
		series[i] = ReportCashflowPoint{Start: openapi_types.Date{Time: pt.Start}, InflowMinor: pt.InflowMinor, OutflowMinor: pt.OutflowMinor, NetMinor: pt.NetMinor}
	}
	approximated, foreign, excluded := excludedOf(r.Excluded)
	return GetReportCashflow200JSONResponse{Body: ReportCashflow{
		Approximated: approximated, ForeignCurrencyExcluded: foreign, ExcludedJournalCount: excluded,
		Currency: Currency(r.Currency), Granularity: ReportCashflowGranularity(r.Granularity),
		From: openapi_types.Date{Time: r.From}, To: openapi_types.Date{Time: r.To}, Series: series,
	}}, nil
}

func (s *server) GetReportRatio(ctx context.Context, _ GetReportRatioRequestObject) (GetReportRatioResponseObject, error) {
	r, err := s.deps.Reports.Ratio(ctx, userIDFrom(ctx))
	if err != nil {
		return nil, err
	}
	kinds := make([]ReportRatioKind, len(r.Kinds))
	for i, k := range r.Kinds {
		kinds[i] = ReportRatioKind{Kind: ReportRatioKindKind(k.Kind), SpentMinor: k.SpentMinor, ShareTenths: k.ShareTenths, TargetPercent: k.TargetPercent}
	}
	approximated, foreign, excluded := excludedOf(r.Excluded)
	return GetReportRatio200JSONResponse{Body: ReportRatio{
		Approximated: approximated, ForeignCurrencyExcluded: foreign, ExcludedJournalCount: excluded,
		Currency: Currency(r.Currency), Period: toReportPeriod(r.Period),
		Kinds: kinds, UnassignedMinor: r.UnassignedMinor,
	}}, nil
}

func (s *server) GetReportCategories(ctx context.Context, req GetReportCategoriesRequestObject) (GetReportCategoriesResponseObject, error) {
	income := req.Params.Type != nil && *req.Params.Type == GetReportCategoriesParamsTypeINCOME
	r, err := s.deps.Reports.Categories(ctx, userIDFrom(ctx), req.Params.AccountId, income, req.Params.From.Time, req.Params.To.Time)
	if err != nil {
		return nil, err
	}
	items := make([]ReportCategory, len(r.Items))
	for i, it := range r.Items {
		items[i].SpentMinor = it.SpentMinor
		if it.Category != "" {
			items[i].Category = &it.Category
		}
	}
	approximated, foreign, excluded := excludedOf(r.Excluded)
	return GetReportCategories200JSONResponse{Body: ReportCategories{
		Approximated: approximated, ForeignCurrencyExcluded: foreign, ExcludedJournalCount: excluded,
		Currency: Currency(r.Currency), From: openapi_types.Date{Time: r.From}, To: openapi_types.Date{Time: r.To},
		TotalMinor: r.TotalMinor, Items: items,
	}}, nil
}

func (s *server) GetReportStreak(ctx context.Context, req GetReportStreakRequestObject) (GetReportStreakResponseObject, error) {
	r, err := s.deps.Reports.Streak(ctx, userIDFrom(ctx), req.Params.From.Time, req.Params.To.Time)
	if err != nil {
		return nil, err
	}
	days := make([]openapi_types.Date, len(r.Days))
	for i, d := range r.Days {
		days[i] = openapi_types.Date{Time: d}
	}
	return GetReportStreak200JSONResponse{Body: ReportStreak{
		Today: openapi_types.Date{Time: r.Today}, CurrentDays: r.Current, LongestDays: r.Longest, TotalDays: r.Total, Days: days,
	}}, nil
}
