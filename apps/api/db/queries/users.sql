-- name: CreateDemoUser :one
INSERT INTO users (display_name, role, is_demo, demo_expires_at)
VALUES ($1, 'DEMO', true, $2)
RETURNING *;

-- Serialises per-user work such as the password reset rate limit.
-- name: LockUserForUpdate :exec
SELECT id FROM users WHERE id = $1 FOR UPDATE;

-- name: GetUserByID :one
SELECT * FROM users WHERE id = $1;

-- The one deliberate cross-user query: the purge job removes every expired demo user (FR-SYS-04).
-- name: DeleteExpiredDemoUsers :execrows
DELETE FROM users WHERE is_demo AND demo_expires_at <= $1;

-- One purge run at a time across API instances (spec 6.5); the lock ends with the transaction.
-- name: TryDemoPurgeLock :one
SELECT pg_try_advisory_xact_lock(hashtext('simpul.demo-purge'));
