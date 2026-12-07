package httpapi

import (
	"errors"
	"log/slog"
	"net/http"

	"github.com/gin-gonic/gin"

	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
)

// handlerError maps service errors to stable problem codes (spec 9.4); anything unknown is a 500.
func handlerError(log *slog.Logger) func(*gin.Context, error) {
	return func(c *gin.Context, err error) {
		var ve *auth.ValidationError
		switch {
		case errors.As(err, &ve):
			fields := make([]FieldError, len(ve.Fields))
			for i, f := range ve.Fields {
				fields[i] = FieldError{Field: f.Field, Code: f.Code}
			}
			p := newProblem(c.Request.Context(), http.StatusBadRequest, "VALIDATION_FAILED", "request has invalid fields")
			p.Errors = &fields
			c.Header("Content-Type", "application/problem+json")
			c.JSON(http.StatusBadRequest, p)
		case errors.Is(err, auth.ErrInvalidCredentials):
			writeProblem(c, http.StatusUnauthorized, "INVALID_CREDENTIALS", "email or password is wrong")
		case errors.Is(err, auth.ErrUnauthenticated):
			writeProblem(c, http.StatusUnauthorized, "UNAUTHENTICATED", "authentication required")
		case errors.Is(err, auth.ErrDemoRestricted):
			writeProblem(c, http.StatusForbidden, "DEMO_RESTRICTED", "not available in the demo")
		case errors.Is(err, auth.ErrRefreshReused):
			writeProblem(c, http.StatusUnauthorized, "REFRESH_REUSED", "refresh token reused; session revoked")
		case errors.Is(err, auth.ErrOTPInvalid):
			writeProblem(c, http.StatusUnauthorized, "OTP_INVALID", "code is wrong or expired")
		case errors.Is(err, auth.ErrEmailTaken):
			writeProblem(c, http.StatusConflict, "EMAIL_TAKEN", "email is already registered")
		default:
			writeInternal(c, log, "handler failed", "err", err)
		}
	}
}
