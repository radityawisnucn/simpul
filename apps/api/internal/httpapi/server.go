package httpapi

import (
	"context"
	"time"

	openapi_types "github.com/oapi-codegen/runtime/types"

	"github.com/radityawisnucn/simpul/apps/api/internal/demo"
	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
)

// server implements StrictServerInterface. Handlers only map DTOs; rules live in services.
type server struct {
	deps Deps
}

var _ StrictServerInterface = (*server)(nil)

func (s *server) GetHealthLive(context.Context, GetHealthLiveRequestObject) (GetHealthLiveResponseObject, error) {
	return GetHealthLive200JSONResponse{Body: HealthStatus{Status: Ok}}, nil
}

// readyTimeout bounds the database check so a hung database answers 503 instead of hanging.
const readyTimeout = 2 * time.Second

func (s *server) GetHealthReady(ctx context.Context, _ GetHealthReadyRequestObject) (GetHealthReadyResponseObject, error) {
	ctx, cancel := context.WithTimeout(ctx, readyTimeout)
	defer cancel()
	if err := s.deps.Ready(ctx); err != nil {
		return GetHealthReady503ApplicationProblemPlusJSONResponse{Body: Problem{
			Type: "about:blank", Title: "Service Unavailable", Status: 503,
			Code: "NOT_READY", Detail: "database not reachable", RequestId: platform.RequestIDFrom(ctx),
		}}, nil
	}
	return GetHealthReady200JSONResponse{Body: HealthStatus{Status: Ok}}, nil
}

// DemoStarter is the demo service as the handler needs it.
type DemoStarter interface {
	StartDemo(ctx context.Context) (demo.Profile, error)
}

func (s *server) PostAuthDemo(ctx context.Context, _ PostAuthDemoRequestObject) (PostAuthDemoResponseObject, error) {
	p, err := s.deps.Demo.StartDemo(ctx)
	if err != nil {
		return nil, err
	}
	return PostAuthDemo201JSONResponse{Body: DemoSession{User: toMe(p)}}, nil
}

func toMe(p demo.Profile) Me {
	me := Me{
		Id:            p.ID,
		DisplayName:   p.DisplayName,
		Role:          MeRole(p.Role),
		Locale:        MeLocale(p.Locale),
		BaseCurrency:  MeBaseCurrency(p.BaseCurrency),
		Timezone:      p.Timezone,
		Ratio:         Ratio{Needs: p.RatioNeeds, Wants: p.RatioWants, Savings: p.RatioSavings},
		IsOnboarded:   p.IsOnboarded,
		IsDemo:        p.IsDemo,
		HasPassword:   p.HasPassword,
		HasGoogle:     p.HasGoogle,
		DemoExpiresAt: p.DemoExpiresAt,
	}
	if p.Email != nil {
		e := openapi_types.Email(*p.Email)
		me.Email = &e
	}
	if p.IncomeFrequency != nil {
		f := MeIncomeFrequency(*p.IncomeFrequency)
		me.IncomeFrequency = &f
	}
	if p.IncomeAnchor != nil {
		me.IncomeAnchor = &openapi_types.Date{Time: *p.IncomeAnchor}
	}
	return me
}
