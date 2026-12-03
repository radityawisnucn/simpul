package httpapi

import (
	"context"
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
	// Ready reports whether the database is reachable (pool.Ping in main).
	Ready func(context.Context) error
	Demo  DemoStarter
}

func NewRouter(deps Deps) *gin.Engine {
	r := gin.New()
	r.HandleMethodNotAllowed = true
	// Strict handlers receive *gin.Context as ctx; fall back to the request context so
	// request ids and client cancellation reach handlers and services.
	r.ContextWithFallback = true
	r.Use(platform.RequestID(), accessLog(deps.Logger), platform.CORS(deps.AppOrigin), recovery(deps.Logger))
	r.NoRoute(func(c *gin.Context) {
		platform.WriteProblem(c, http.StatusNotFound, "NOT_FOUND", "no route for "+c.Request.Method+" "+c.Request.URL.Path)
	})
	r.NoMethod(func(c *gin.Context) {
		platform.WriteProblem(c, http.StatusMethodNotAllowed, "METHOD_NOT_ALLOWED", c.Request.Method+" is not allowed here")
	})

	api := r.Group(basePath)
	api.GET("/openapi.yaml", serveSpec)
	api.GET("/docs", serveDocs)

	handler := NewStrictHandlerWithOptions(&server{deps: deps}, nil, StrictGinServerOptions{
		RequestErrorHandlerFunc: func(c *gin.Context, err error) {
			platform.WriteProblem(c, http.StatusBadRequest, "VALIDATION_FAILED", err.Error())
		},
		HandlerErrorFunc:         handlerError(deps.Logger),
		ResponseErrorHandlerFunc: handlerError(deps.Logger),
	})
	RegisterHandlersWithOptions(api, handler, GinServerOptions{
		ErrorHandler: func(c *gin.Context, err error, status int) {
			platform.WriteProblem(c, status, "VALIDATION_FAILED", err.Error())
		},
	})
	return r
}

func handlerError(log *slog.Logger) func(*gin.Context, error) {
	return func(c *gin.Context, err error) {
		log.ErrorContext(c.Request.Context(), "handler failed", "err", err, "requestId", platform.RequestIDFrom(c.Request.Context()))
		// Never echo internal error text (SQL, stack) to clients.
		platform.WriteProblem(c, http.StatusInternalServerError, "INTERNAL", "unexpected error")
	}
}

func recovery(log *slog.Logger) gin.HandlerFunc {
	return gin.CustomRecoveryWithWriter(nil, func(c *gin.Context, rec any) {
		log.ErrorContext(c.Request.Context(), "panic", "panic", rec, "requestId", platform.RequestIDFrom(c.Request.Context()))
		platform.WriteProblem(c, http.StatusInternalServerError, "INTERNAL", "unexpected error")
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
		platform.WriteProblem(c, http.StatusInternalServerError, "INTERNAL", "contract unavailable")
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
