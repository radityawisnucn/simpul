-- name: CreateDemoUser :one
INSERT INTO users (display_name, role, is_demo, demo_expires_at)
VALUES ($1, 'DEMO', true, $2)
RETURNING *;

-- name: GetUserByID :one
SELECT * FROM users WHERE id = $1;
