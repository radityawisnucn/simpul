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

-- The Spaces of a demo stay for good with the login @to_id, which may be the demo's own row (ADR-0072).
-- name: KeepDemoSpaces :exec
UPDATE users SET owner_user_id = @to_id::uuid, display_name = @display_name, is_demo = false, demo_expires_at = NULL, updated_at = now()
WHERE owner_user_id = @from_id::uuid AND is_demo;

-- The demo becomes the account: the row and everything keyed on it stay.
-- name: GiveDemoLogin :one
UPDATE users SET email = @email, password_hash = @password_hash, google_sub = @google_sub, display_name = @display_name,
  role = 'USER', is_demo = false, demo_expires_at = NULL, updated_at = now()
WHERE id = @id AND is_demo
RETURNING *;

-- name: TurnDemoIntoSpace :one
UPDATE users SET owner_user_id = @to_id::uuid, space_name = @space_name::text, display_name = @display_name,
  role = 'USER', is_demo = false, demo_expires_at = NULL, updated_at = now()
WHERE id = @id AND is_demo
RETURNING *;

-- A demo that was set up lives on: every Space of the login @id belongs to.
-- name: ExtendDemo :exec
UPDATE users SET demo_expires_at = @until
WHERE is_demo AND demo_expires_at < @until AND COALESCE(owner_user_id, id) =
  (SELECT COALESCE(u.owner_user_id, u.id) FROM users u WHERE u.id = @id);
