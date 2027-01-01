package httpapi

import (
	"errors"
	"log/slog"
	"net/http"

	"github.com/gin-gonic/gin"

	"github.com/radityawisnucn/simpul/apps/api/internal/account"
	"github.com/radityawisnucn/simpul/apps/api/internal/auth"
	"github.com/radityawisnucn/simpul/apps/api/internal/card"
	"github.com/radityawisnucn/simpul/apps/api/internal/envelope"
	"github.com/radityawisnucn/simpul/apps/api/internal/fx"
	"github.com/radityawisnucn/simpul/apps/api/internal/idempotency"
	"github.com/radityawisnucn/simpul/apps/api/internal/ledger"
	"github.com/radityawisnucn/simpul/apps/api/internal/market"
	"github.com/radityawisnucn/simpul/apps/api/internal/onboarding"
	"github.com/radityawisnucn/simpul/apps/api/internal/recurring"
	"github.com/radityawisnucn/simpul/apps/api/internal/wealth"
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
		case errors.Is(err, auth.ErrSpaceRestricted):
			writeProblem(c, http.StatusForbidden, "SPACE_RESTRICTED", "not possible for this Space")
		case errors.Is(err, auth.ErrSpaceNotFound):
			writeProblem(c, http.StatusNotFound, "NOT_FOUND", "space not found")
		case errors.Is(err, auth.ErrSpaceLimit):
			writeProblem(c, http.StatusConflict, "LIMIT_REACHED", "space limit reached")
		case errors.Is(err, auth.ErrRefreshReused):
			writeProblem(c, http.StatusUnauthorized, "REFRESH_REUSED", "refresh token reused; session revoked")
		case errors.Is(err, auth.ErrOTPInvalid):
			writeProblem(c, http.StatusUnauthorized, "OTP_INVALID", "code is wrong or expired")
		case errors.Is(err, onboarding.ErrNotDemo):
			writeProblem(c, http.StatusForbidden, "DEMO_ONLY", "sample data is for demo users")
		case errors.Is(err, onboarding.ErrAlreadyCompleted):
			writeProblem(c, http.StatusConflict, "ONBOARDING_ALREADY_COMPLETED", "setup is already finished")
		case errors.Is(err, auth.ErrEmailTaken):
			writeProblem(c, http.StatusConflict, "EMAIL_TAKEN", "email is already registered")
		case errors.Is(err, envelope.ErrNotFound):
			writeProblem(c, http.StatusNotFound, "NOT_FOUND", "envelope not found")
		case errors.Is(err, envelope.ErrNameTaken):
			writeProblem(c, http.StatusConflict, "NAME_TAKEN", "an envelope with this name already exists")
		case errors.Is(err, envelope.ErrLimitReached):
			writeProblem(c, http.StatusConflict, "LIMIT_REACHED", "envelope limit reached")
		case errors.Is(err, envelope.ErrVersionConflict):
			writeProblem(c, http.StatusConflict, "VERSION_CONFLICT", "envelope was changed; reload and retry")
		case errors.Is(err, envelope.ErrNotEmpty):
			writeProblem(c, http.StatusConflict, "ENVELOPE_NOT_EMPTY", "envelope still holds money")
		case errors.Is(err, envelope.ErrArchived):
			writeProblem(c, http.StatusConflict, "ARCHIVED", "envelope is archived")
		case errors.Is(err, envelope.ErrSystem):
			writeProblem(c, http.StatusConflict, "SYSTEM_ENVELOPE", "Free Funds cannot be changed this way")
		case errors.Is(err, account.ErrNotFound):
			writeProblem(c, http.StatusNotFound, "NOT_FOUND", "account not found")
		case errors.Is(err, account.ErrNameTaken):
			writeProblem(c, http.StatusConflict, "NAME_TAKEN", "an account with this name already exists")
		case errors.Is(err, account.ErrLimitReached):
			writeProblem(c, http.StatusConflict, "LIMIT_REACHED", "account limit reached")
		case errors.Is(err, account.ErrVersionConflict):
			writeProblem(c, http.StatusConflict, "VERSION_CONFLICT", "account was changed; reload and retry")
		case errors.Is(err, account.ErrAccountNotEmpty):
			writeProblem(c, http.StatusConflict, "ACCOUNT_NOT_EMPTY", "account still holds a balance")
		case errors.Is(err, account.ErrArchived):
			writeProblem(c, http.StatusConflict, "ARCHIVED", "account is archived")
		case errors.Is(err, account.ErrCurrencyMismatch):
			writeProblem(c, http.StatusBadRequest, "CURRENCY_MISMATCH", "a budgeted account must use the base currency")
		case errors.Is(err, card.ErrNotFound):
			writeProblem(c, http.StatusNotFound, "NOT_FOUND", "card not found")
		case errors.Is(err, card.ErrLimitReached):
			writeProblem(c, http.StatusConflict, "LIMIT_REACHED", "card limit reached")
		case errors.Is(err, recurring.ErrNotFound):
			writeProblem(c, http.StatusNotFound, "NOT_FOUND", "recurring item not found")
		case errors.Is(err, recurring.ErrLimitReached):
			writeProblem(c, http.StatusConflict, "LIMIT_REACHED", "recurring item limit reached")
		case errors.Is(err, recurring.ErrPaused):
			writeProblem(c, http.StatusConflict, "RECURRING_PAUSED", "the item is paused; resume it first")
		case errors.Is(err, recurring.ErrChanged):
			writeProblem(c, http.StatusConflict, "VERSION_CONFLICT", "the item was changed or settled by another request; reload and retry")
		case errors.Is(err, wealth.ErrNotFound):
			writeProblem(c, http.StatusNotFound, "NOT_FOUND", "asset not found")
		case errors.Is(err, wealth.ErrLimitReached):
			writeProblem(c, http.StatusConflict, "LIMIT_REACHED", "asset limit reached")
		case errors.Is(err, wealth.ErrVersionConflict):
			writeProblem(c, http.StatusConflict, "VERSION_CONFLICT", "asset was changed; reload and retry")
		case errors.Is(err, wealth.ErrArchived):
			writeProblem(c, http.StatusConflict, "ARCHIVED", "asset is archived")
		case errors.Is(err, errKeyRequired):
			writeProblem(c, http.StatusPreconditionRequired, "IDEMPOTENCY_KEY_REQUIRED", "send an Idempotency-Key header with a UUID")
		case errors.Is(err, idempotency.ErrReused):
			writeProblem(c, http.StatusUnprocessableEntity, "IDEMPOTENCY_KEY_REUSED", "this Idempotency-Key was used for another request")
		case errors.Is(err, ledger.ErrJournalNotFound):
			writeProblem(c, http.StatusNotFound, "NOT_FOUND", "journal not found")
		case errors.Is(err, ledger.ErrNotFound):
			writeProblem(c, http.StatusNotFound, "NOT_FOUND", "account or envelope not found")
		case errors.Is(err, ledger.ErrArchived):
			writeProblem(c, http.StatusConflict, "ARCHIVED", "account or envelope is archived")
		case errors.Is(err, ledger.ErrInsufficientFunds):
			writeProblem(c, http.StatusConflict, "INSUFFICIENT_FUNDS", "the account balance cannot go below zero")
		case errors.Is(err, ledger.ErrEnvelopeNotAllowed):
			writeProblem(c, http.StatusBadRequest, "ENVELOPE_NOT_ALLOWED", "a tracking account takes no envelope")
		case errors.Is(err, ledger.ErrAccountHasPockets):
			writeProblem(c, http.StatusConflict, "ACCOUNT_HAS_POCKETS", "this Wallet has active Pockets; use one of them")
		case errors.Is(err, ledger.ErrInvalidAllocation):
			writeProblem(c, http.StatusBadRequest, "VALIDATION_FAILED", "an allocation line is invalid")
		case errors.Is(err, ledger.ErrAlreadyReversed):
			writeProblem(c, http.StatusConflict, "ALREADY_REVERSED", "this journal was reversed before")
		case errors.Is(err, ledger.ErrNotReversible):
			writeProblem(c, http.StatusConflict, "NOT_REVERSIBLE", "this journal cannot be reversed or amended")
		case errors.Is(err, ledger.ErrSameSourceAndTarget):
			writeProblem(c, http.StatusBadRequest, "SAME_SOURCE_AND_TARGET", "source and target must differ")
		case errors.Is(err, ledger.ErrCurrencyMismatch):
			writeProblem(c, http.StatusBadRequest, "CURRENCY_MISMATCH", "both accounts must use the same currency")
		case errors.Is(err, ledger.ErrSameCurrency):
			writeProblem(c, http.StatusBadRequest, "SAME_CURRENCY", "an FX transfer needs accounts of different currencies; use /transfers/account")
		case errors.Is(err, fx.ErrNoRate):
			writeProblem(c, http.StatusServiceUnavailable, "FX_UNAVAILABLE", "no reference rate stored yet")
		case errors.Is(err, market.ErrUnknown):
			writeProblem(c, http.StatusNotFound, "NOT_FOUND", "no market price for this symbol")
		case errors.Is(err, market.ErrUnavailable):
			writeProblem(c, http.StatusServiceUnavailable, "PRICE_UNAVAILABLE", "the price source did not answer")
		case errors.Is(err, ledger.ErrLimitReached):
			writeProblem(c, http.StatusConflict, "LIMIT_REACHED", "journal limit reached")
		default:
			writeInternal(c, log, "handler failed", "err", err)
		}
	}
}
