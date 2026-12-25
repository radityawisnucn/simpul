package httpapi

import (
	"context"
	"encoding/json"
	"errors"
	"log/slog"
	"net/http"
	"regexp"
	"strings"

	"github.com/getkin/kin-openapi/openapi3"
	"github.com/gin-gonic/gin"
	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
)

const userIDKey = "simpul.userID"

// userIDFrom returns the user set by requireUser; handlers behind bearerAuth always have one.
func userIDFrom(ctx context.Context) uuid.UUID {
	id, _ := ctx.Value(userIDKey).(uuid.UUID)
	return id
}

var pathParam = regexp.MustCompile(`\{([^}]+)\}`)

// bearerRoutes lists "METHOD /api/v1/path" (gin syntax) for every operation whose contract
// security includes bearerAuth. The generated gin wrapper does not mark them on the context.
func bearerRoutes() map[string]bool {
	spec, err := GetSwagger()
	if err != nil {
		panic(err) // the embedded contract is generated; a broken one must not start the server
	}
	return bearerRoutesOf(spec)
}

func bearerRoutesOf(spec *openapi3.T) map[string]bool {
	routes := map[string]bool{}
	for path, item := range spec.Paths.Map() {
		for method, op := range item.Operations() {
			// An operation without its own security inherits the top-level one (OpenAPI 3.0).
			security := spec.Security
			if op.Security != nil {
				security = *op.Security
			}
			for _, req := range security {
				if _, ok := req["bearerAuth"]; ok {
					routes[method+" "+basePath+pathParam.ReplaceAllString(path, ":$1")] = true
				}
			}
		}
	}
	return routes
}

// requireUser answers 401 UNAUTHENTICATED on bearer routes without a valid access token.
func requireUser(tokens AccessTokens) MiddlewareFunc {
	routes := bearerRoutes()
	return func(c *gin.Context) {
		if !routes[c.Request.Method+" "+c.FullPath()] {
			return
		}
		raw, ok := strings.CutPrefix(c.GetHeader("Authorization"), "Bearer ")
		if !ok || raw == "" {
			abortUnauthenticated(c)
			return
		}
		id, err := tokens.ParseAccess(raw)
		if err != nil {
			abortUnauthenticated(c)
			return
		}
		c.Set(userIDKey, id)
	}
}

// onboardedRoutes lists "METHOD /api/v1/path" (gin syntax) for every operation the contract
// marks `x-requires-onboarded: true`.
func onboardedRoutes() map[string]bool {
	spec, err := GetSwagger()
	if err != nil {
		panic(err) // see bearerRoutes
	}
	return onboardedRoutesOf(spec)
}

func onboardedRoutesOf(spec *openapi3.T) map[string]bool {
	return extensionRoutesOf(spec, "x-requires-onboarded")
}

// adminRoutes lists the operations the contract marks `x-requires-admin: true`.
func adminRoutes() map[string]bool {
	spec, err := GetSwagger()
	if err != nil {
		panic(err) // see bearerRoutes
	}
	return extensionRoutesOf(spec, "x-requires-admin")
}

func extensionRoutesOf(spec *openapi3.T, extension string) map[string]bool {
	routes := map[string]bool{}
	for path, item := range spec.Paths.Map() {
		for method, op := range item.Operations() {
			if extensionTrue(op.Extensions[extension]) {
				routes[method+" "+basePath+pathParam.ReplaceAllString(path, ":$1")] = true
			}
		}
	}
	return routes
}

// extensionTrue reads a boolean vendor extension, which kin-openapi may hand over decoded or raw.
func extensionTrue(v any) bool {
	switch x := v.(type) {
	case bool:
		return x
	case json.RawMessage:
		var b bool
		return json.Unmarshal(x, &b) == nil && b
	}
	return false
}

// requireOnboarded answers 403 ONBOARDING_REQUIRED on marked routes until the user has finished
// onboarding. It must run after requireUser, which sets the user id.
func requireOnboarded(users AuthService, log *slog.Logger) MiddlewareFunc {
	routes := onboardedRoutes()
	return func(c *gin.Context) {
		if !routes[c.Request.Method+" "+c.FullPath()] {
			return
		}
		profile, err := users.Me(c.Request.Context(), userIDFrom(c))
		if errors.Is(err, auth.ErrUnauthenticated) {
			abortUnauthenticated(c)
			return
		}
		if err != nil {
			writeInternal(c, log, "onboarding check failed", "err", err)
			c.Abort()
			return
		}
		if !profile.IsOnboarded {
			writeProblem(c, http.StatusForbidden, "ONBOARDING_REQUIRED", "finish onboarding first")
			c.Abort()
		}
	}
}

// requireAdmin answers 403 FORBIDDEN on marked routes unless the user has role ADMIN. The role is
// set in the database only (spec 11.2). It must run after requireUser, which sets the user id.
func requireAdmin(users AuthService, log *slog.Logger) MiddlewareFunc {
	routes := adminRoutes()
	return func(c *gin.Context) {
		if !routes[c.Request.Method+" "+c.FullPath()] {
			return
		}
		profile, err := users.Me(c.Request.Context(), userIDFrom(c))
		if errors.Is(err, auth.ErrUnauthenticated) {
			abortUnauthenticated(c)
			return
		}
		if err != nil {
			writeInternal(c, log, "admin check failed", "err", err)
			c.Abort()
			return
		}
		if profile.Role != "ADMIN" {
			writeProblem(c, http.StatusForbidden, "FORBIDDEN", "operators only")
			c.Abort()
		}
	}
}

func abortUnauthenticated(c *gin.Context) {
	writeProblem(c, http.StatusUnauthorized, "UNAUTHENTICATED", "authentication required")
	c.Abort()
}

// noStore keeps tokens, profiles and every authenticated response out of caches (spec 11.4). It
// runs as router middleware, ahead of the generated wrapper's parameter binder, so a 400 from the
// binder and a rejection by a later middleware carry the header too.
func noStore() gin.HandlerFunc {
	bearer := bearerRoutes()
	return func(c *gin.Context) {
		path := c.Request.URL.Path
		if strings.HasPrefix(path, basePath+"/auth/") || path == basePath+"/me" || strings.HasPrefix(path, basePath+"/me/") ||
			bearer[c.Request.Method+" "+c.FullPath()] {
			c.Header("Cache-Control", "no-store")
		}
	}
}

// webCookieGuard is the CSRF check for the cookie endpoints (spec 9.1): web requests to
// refresh, logout and the Space switch must carry X-Requested-With: simpul and the app Origin.
func webCookieGuard(appOrigin string) MiddlewareFunc {
	guarded := map[string]bool{
		basePath + "/auth/refresh": true, basePath + "/auth/logout": true, basePath + "/auth/space": true,
	}
	return func(c *gin.Context) {
		if c.Request.Method != http.MethodPost || !guarded[c.FullPath()] ||
			c.GetHeader("X-Client") != string(auth.ClientWeb) {
			return
		}
		if c.GetHeader("X-Requested-With") != "simpul" || c.GetHeader("Origin") != appOrigin {
			writeProblem(c, http.StatusForbidden, "FORBIDDEN", "cookie request needs X-Requested-With and the app Origin")
			c.Abort()
		}
	}
}
