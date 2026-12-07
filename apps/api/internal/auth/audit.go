package auth

import (
	"context"

	"github.com/google/uuid"

	"github.com/radityawisnucn/simpul/apps/api/internal/platform"
	"github.com/radityawisnucn/simpul/apps/api/internal/store"
)

// Audit action and entity names written to audit_log.
const (
	auditPasswordReset   = "PASSWORD_RESET"
	auditPasswordChanged = "PASSWORD_CHANGED"
	auditAccountDeleted  = "ACCOUNT_DELETED"
	auditEntityUser      = "user"
)

// writeAudit records an audit_log row inside the caller's transaction, tagged with the request id.
func writeAudit(ctx context.Context, q *store.Queries, userID *uuid.UUID, action, entity string, entityID *uuid.UUID) error {
	var rid *string
	if id := platform.RequestIDFrom(ctx); id != "" {
		rid = &id
	}
	return q.InsertAudit(ctx, store.InsertAuditParams{
		UserID: userID, Action: action, Entity: &entity, EntityID: entityID, RequestID: rid,
	})
}
