package httpapi

import (
	"context"
	"fmt"
	"log/slog"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
)

const basePath = "/api/v1"

type Deps struct {
	Logger    *slog.Logger
	AppOrigin string
	// AllowLocalOrigins lets any http://localhost:<port> call the API with credentials (local development only).
	AllowLocalOrigins bool
	// Ready reports whether the database is reachable (pool.Ping in main).
	Ready        func(context.Context) error
	Auth         AuthService
	Accounts     AccountService
	Cards        CardService
	Catalog      CatalogSource
	Categories   CategorySource
	Envelopes    EnvelopeService
	Export       ExportService
	Fx           FxService
	Journals     JournalService
	Market       MarketService
	Onboarding   OnboardingService
	Reconciler   Reconciler
	Recurring    RecurringService
	Reports      ReportService
	Tokens       AccessTokens
	Wealth       WealthService
	Demo         DemoStarter
	CookieSecure bool // false only for local http (config.CookieSecure)
	// AuthLimiter caps the credential routes per client IP, UserLimiter every bearer route per user,
	// DemoLimiter POST /auth/demo per client IP; nil means no limit.
	AuthLimiter *platform.RateLimiter
	UserLimiter *platform.RateLimiter
	DemoLimiter *platform.RateLimiter
	// TrustedProxies are the peers whose ClientIPHeader is believed; empty trusts nobody.
	TrustedProxies []string
	ClientIPHeader string
}

func NewRouter(deps Deps) *gin.Engine {
	r := gin.New()
	r.HandleMethodNotAllowed = true
	// Strict handlers receive *gin.Context as ctx; fall back to the request context so
	// request ids and client cancellation reach handlers and services.
	r.ContextWithFallback = true
	// gin trusts every proxy until told otherwise, so this call is what makes forged headers harmless.
	if err := r.SetTrustedProxies(deps.TrustedProxies); err != nil {
		panic(err) // config.Load validates the CIDRs; a bad list must not start the server
	}
	// Without an explicit header gin would fall back to X-Forwarded-For and X-Real-IP, which clients can forge.
	r.RemoteIPHeaders = nil
	if deps.ClientIPHeader != "" {
		r.RemoteIPHeaders = []string{deps.ClientIPHeader}
	}
	r.Use(platform.RequestID(), platform.SecureHeaders(deps.CookieSecure), accessLog(deps.Logger), platform.CORS(deps.AppOrigin, deps.AllowLocalOrigins), recovery(deps.Logger))
	r.NoRoute(func(c *gin.Context) {
		writeProblem(c, http.StatusNotFound, "NOT_FOUND", "no route for "+c.Request.Method+" "+c.Request.URL.Path)
	})
	r.NoMethod(func(c *gin.Context) {
		writeProblem(c, http.StatusMethodNotAllowed, "METHOD_NOT_ALLOWED", c.Request.Method+" is not allowed here")
	})

	api := r.Group(basePath, noStore())
	api.GET("/openapi.yaml", serveSpec)
	api.GET("/docs", serveDocs)

	handler := NewStrictHandlerWithOptions(&server{deps: deps}, nil, StrictGinServerOptions{
		RequestErrorHandlerFunc:  validationError(deps.Logger),
		HandlerErrorFunc:         handlerError(deps.Logger),
		ResponseErrorHandlerFunc: handlerError(deps.Logger),
	})
	RegisterHandlersWithOptions(api, handler, GinServerOptions{
		ErrorHandler: func(c *gin.Context, err error, _ int) { validationError(deps.Logger)(c, err) },
		Middlewares:  []MiddlewareFunc{webCookieGuard(deps.AppOrigin), demoRateLimit(deps.DemoLimiter), authRateLimit(deps.AuthLimiter), requireUser(deps.Tokens), userRateLimit(deps.UserLimiter), requireOnboarded(deps.Auth, deps.Logger), requireAdmin(deps.Auth, deps.Logger)},
	})
	return r
}

func recovery(log *slog.Logger) gin.HandlerFunc {
	return gin.CustomRecoveryWithWriter(nil, func(c *gin.Context, rec any) {
		// A panic value can hold user data, so only its type is logged.
		writeInternal(c, log, "panic", "panicType", fmt.Sprintf("%T", rec))
		c.Abort()
	})
}

// accessLog logs method, path, status and duration only: no bodies, headers or query strings.
func accessLog(log *slog.Logger) gin.HandlerFunc {
	return func(c *gin.Context) {
		start := time.Now()
		c.Next()
		log.InfoContext(c.Request.Context(), "request",
			"method", c.Request.Method, "path", c.Request.URL.Path, "status", c.Writer.Status(),
			"durationMs", time.Since(start).Milliseconds(), "requestId", platform.RequestIDFrom(c.Request.Context()))
	}
}

// serveSpec serves the embedded contract. JSON is valid YAML, so the .yaml path keeps working.
func serveSpec(c *gin.Context) {
	spec, err := GetSpecJSON()
	if err != nil {
		writeProblem(c, http.StatusInternalServerError, "INTERNAL", "contract unavailable")
		return
	}
	c.Data(http.StatusOK, "application/json", spec)
}

const docsPage = `<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Simpul API</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/swagger-ui-dist@5.17.14/swagger-ui.css"></head>
<body><div id="ui"></div>
<script src="https://cdn.jsdelivr.net/npm/swagger-ui-dist@5.17.14/swagger-ui-bundle.js"></script>
<script>SwaggerUIBundle({url: "openapi.yaml", dom_id: "#ui"});</script>
</body></html>`

func serveDocs(c *gin.Context) {
	c.Data(http.StatusOK, "text/html; charset=utf-8", []byte(docsPage))
}
