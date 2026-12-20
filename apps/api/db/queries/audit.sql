-- user_id is NULL for events that outlive the user, such as ACCOUNT_DELETED.
-- name: InsertAudit :exec
INSERT INTO audit_log (user_id, action, entity, entity_id, meta, request_id)
VALUES ($1, $2, $3, $4, $5, $6);

-- name: DeleteOldAudit :execrows
DELETE FROM audit_log WHERE created_at < $1;
