-- The main Space (the login itself) first, then the others in the order they were made.
-- name: ListSpaces :many
SELECT * FROM users WHERE id = @main_id::uuid OR owner_user_id = @main_id::uuid
ORDER BY owner_user_id NULLS FIRST, created_at, id;

-- name: CreateSpace :one
INSERT INTO users (owner_user_id, space_name, display_name, locale, timezone, is_demo, demo_expires_at, is_sample)
VALUES (@main_id::uuid, @space_name::text, @display_name, @locale, @timezone, @is_demo, @demo_expires_at, @is_sample)
RETURNING *;

-- A Space of the login, or the login's main Space; any other id has no row.
-- name: GetSpace :one
SELECT * FROM users WHERE id = @id AND (id = @main_id::uuid OR owner_user_id = @main_id::uuid);
