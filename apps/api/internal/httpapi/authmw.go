package httpapi

import (
	"context"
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

func abortUnauthenticated(c *gin.Context) {
	writeProblem(c, http.StatusUnauthorized, "UNAUTHENTICATED", "authentication required")
	c.Abort()
}

// noStore keeps tokens and profiles out of caches. It runs as router middleware so binder
// errors and middleware rejections on auth routes carry the header too.
func noStore(c *gin.Context) {
	path := c.Request.URL.Path
	if strings.HasPrefix(path, basePath+"/auth/") || path == basePath+"/me" || strings.HasPrefix(path, basePath+"/me/") {
		c.Header("Cache-Control", "no-store")
	}
}

// webCookieGuard is the CSRF check for the cookie endpoints (spec 9.1): web requests to
// refresh and logout must carry X-Requested-With: simpul and the app Origin.
func webCookieGuard(appOrigin string) MiddlewareFunc {
	return func(c *gin.Context) {
		p := c.FullPath()
		if c.Request.Method != http.MethodPost || (p != basePath+"/auth/refresh" && p != basePath+"/auth/logout") ||
			c.GetHeader("X-Client") != string(auth.ClientWeb) {
			return
		}
		if c.GetHeader("X-Requested-With") != "simpul" || c.GetHeader("Origin") != appOrigin {
			writeProblem(c, http.StatusForbidden, "FORBIDDEN", "cookie request needs X-Requested-With and the app Origin")
			c.Abort()
		}
	}
}
