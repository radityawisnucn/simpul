package httpapi

import (
	"context"
	"errors"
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

func (s *server) GetHealthReady(context.Context, GetHealthReadyRequestObject) (GetHealthReadyResponseObject, error) {
	return nil, errNotImplemented
}

func (s *server) PostAuthDemo(context.Context, PostAuthDemoRequestObject) (PostAuthDemoResponseObject, error) {
	return nil, errNotImplemented
}
