package httpapi

import (
	"context"
	"net/http"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
)

func toSpaceDTO(s auth.Space) Space {
	return Space{Id: s.ID, Name: s.Name, IsOnboarded: s.IsOnboarded, IsSample: s.IsSample}
}

func (s *server) ListSpaces(ctx context.Context, _ ListSpacesRequestObject) (ListSpacesResponseObject, error) {
	spaces, err := s.deps.Auth.Spaces(ctx, userIDFrom(ctx))
	if err != nil {
		return nil, err
	}
	items := make([]Space, len(spaces))
	for i, sp := range spaces {
		items[i] = toSpaceDTO(sp)
	}
	return ListSpaces200JSONResponse{Body: SpaceList{Items: items}}, nil
}

func (s *server) CreateSpace(ctx context.Context, req CreateSpaceRequestObject) (CreateSpaceResponseObject, error) {
	sp, err := s.deps.Auth.CreateSpace(ctx, userIDFrom(ctx), req.Body.Name)
	if err != nil {
		return nil, err
	}
	return CreateSpace201JSONResponse{Body: toSpaceDTO(sp)}, nil
}

func (s *server) CreateSampleSpace(ctx context.Context, req CreateSampleSpaceRequestObject) (CreateSampleSpaceResponseObject, error) {
	key, err := idempotencyKey(req.Params.IdempotencyKey, http.MethodPost, "/spaces/sample", nil)
	if err != nil {
		return nil, err
	}
	sp, err := s.deps.Onboarding.SampleSpace(ctx, userIDFrom(ctx), key)
	if err != nil {
		return nil, err
	}
	return CreateSampleSpace201JSONResponse{Body: toSpaceDTO(sp)}, nil
}

func (s *server) DeleteSpace(ctx context.Context, req DeleteSpaceRequestObject) (DeleteSpaceResponseObject, error) {
	if err := s.deps.Auth.DeleteSpace(ctx, userIDFrom(ctx), req.SpaceId); err != nil {
		return nil, err
	}
	return DeleteSpace204Response{}, nil
}

func (s *server) PostAuthSpace(ctx context.Context, req PostAuthSpaceRequestObject) (PostAuthSpaceResponseObject, error) {
	c, err := client(req.Params.XClient)
	if err != nil {
		return nil, err
	}
	raw := refreshToken(ctx, c, &RefreshRequest{RefreshToken: req.Body.RefreshToken})
	if raw == "" {
		return nil, auth.ErrUnauthenticated
	}
	sess, err := s.deps.Auth.SwitchSpace(ctx, raw, req.Body.SpaceId, c, userAgent(ctx))
	if err != nil {
		return nil, err
	}
	return PostAuthSpace200JSONResponse{s.sessionResponse(c, sess)}, nil
}
