package httpapi

import (
	"context"
	"fmt"
	"log/slog"
	"net/http"

	"github.com/gin-gonic/gin"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
)

// newProblem builds the RFC 9457 body with a stable code (D-17) from the contract's Problem schema.
func newProblem(ctx context.Context, status int, code, detail string) Problem {
	return Problem{
		Type: "about:blank", Title: http.StatusText(status), Status: status,
		Code: code, Detail: detail, RequestId: platform.RequestIDFrom(ctx),
	}
}

func writeProblem(c *gin.Context, status int, code, detail string) {
	c.Header("Content-Type", "application/problem+json")
	c.JSON(status, newProblem(c.Request.Context(), status, code, detail))
}

// writeInternal logs the real cause and never echoes it (SQL, stack, Go types) to clients.
func writeInternal(c *gin.Context, log *slog.Logger, msg string, args ...any) {
	ctx := c.Request.Context()
	log.ErrorContext(ctx, msg, append(args, "requestId", platform.RequestIDFrom(ctx))...)
	writeProblem(c, http.StatusInternalServerError, "INTERNAL", "unexpected error")
}

// validationError maps request binding errors to a fixed detail; the Go error text names internal types.
// The log gets the error type only: the text quotes the rejected value ("parsing time \"...\"").
func validationError(log *slog.Logger) func(*gin.Context, error) {
	return func(c *gin.Context, err error) {
		ctx := c.Request.Context()
		log.InfoContext(ctx, "invalid request", "errType", fmt.Sprintf("%T", err), "requestId", platform.RequestIDFrom(ctx))
		writeProblem(c, http.StatusBadRequest, "VALIDATION_FAILED", "request is malformed")
	}
}
