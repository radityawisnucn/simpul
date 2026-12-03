package httpapi

import (
	"context"
	"errors"
	"time"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
)

// errNotImplemented marks operations whose service arrives in a later ticket; it maps to 501.
var errNotImplemented = errors.New("not implemented")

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

func (s *server) PostAuthDemo(context.Context, PostAuthDemoRequestObject) (PostAuthDemoResponseObject, error) {
	return nil, errNotImplemented
}
