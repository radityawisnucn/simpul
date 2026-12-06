package httpapi

import (
	"context"
	"io"
	"log/slog"
	"testing"

	"github.com/getkin/kin-openapi/openapi3"
)

// A renamed path or method must not silently drop bearer protection.
func TestBearerRoutes_MatchRegisteredRoutes(t *testing.T) {
	routes := bearerRoutes()
	if !routes["GET "+basePath+"/auth/me"] {
		t.Fatalf("GET /auth/me not protected: %v", routes)
	}
	registered := map[string]bool{}
	for _, ri := range NewRouter(Deps{
		Logger: slog.New(slog.NewJSONHandler(io.Discard, nil)),
		Ready:  func(context.Context) error { return nil },
	}).Routes() {
		registered[ri.Method+" "+ri.Path] = true
	}
	for k := range routes {
		if !registered[k] {
			t.Errorf("bearer route %q is not a registered route", k)
		}
	}
}

// An operation without its own security inherits the top-level requirement.
func TestBearerRoutesOf_InheritsTopLevelSecurity(t *testing.T) {
	spec := &openapi3.T{
		Security: openapi3.SecurityRequirements{{"bearerAuth": {}}},
		Paths: openapi3.NewPaths(
			openapi3.WithPath("/things/{id}", &openapi3.PathItem{Get: &openapi3.Operation{}}),
			openapi3.WithPath("/open", &openapi3.PathItem{Get: &openapi3.Operation{Security: &openapi3.SecurityRequirements{}}}),
		),
	}
	got := bearerRoutesOf(spec)
	if !got["GET "+basePath+"/things/:id"] || got["GET "+basePath+"/open"] || len(got) != 1 {
		t.Fatalf("routes = %v", got)
	}
}
