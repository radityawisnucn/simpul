-- name: CreateDemoUser :one
INSERT INTO users (display_name, role, is_demo, demo_expires_at)
VALUES ($1, 'DEMO', true, $2)
RETURNING *;

-- Serialises per-user work such as the password reset rate limit.
-- name: LockUserForUpdate :exec
SELECT id FROM users WHERE id = $1 FOR UPDATE;

-- name: GetUserByID :one
SELECT * FROM users WHERE id = $1;
