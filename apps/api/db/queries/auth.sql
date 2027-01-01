-- name: CreateUser :one
INSERT INTO users (email, password_hash, display_name)
VALUES ($1, $2, $3)
RETURNING *;

-- name: GetUserByEmail :one
SELECT * FROM users WHERE email = $1;

-- name: CreateRefreshToken :exec
INSERT INTO refresh_tokens (user_id, family_id, token_hash, client, issued_at, expires_at, user_agent)
VALUES ($1, $2, $3, $4, $5, $6, $7);

-- Lookup by token hash is how the owning user is found, so it has no user_id filter.
-- name: GetRefreshTokenForUpdate :one
SELECT * FROM refresh_tokens WHERE token_hash = $1 FOR UPDATE;

-- name: MarkRefreshRotated :exec
UPDATE refresh_tokens SET rotated_at = $2 WHERE id = $1 AND user_id = $3;

-- name: RevokeRefreshFamily :exec
UPDATE refresh_tokens SET revoked_at = $2 WHERE family_id = $1 AND user_id = $3 AND revoked_at IS NULL;

-- name: GetUserByGoogleSub :one
SELECT * FROM users WHERE google_sub = $1;

-- Linking clears the password: registration does not verify email, so a password set by whoever
-- registered first must not survive the verified owner's Google sign-in.
-- name: LinkGoogleSub :one
UPDATE users SET google_sub = $2, password_hash = NULL, updated_at = now()
WHERE id = $1 AND google_sub IS NULL
RETURNING *;

-- name: CreateGoogleUser :one
INSERT INTO users (email, google_sub, display_name)
VALUES ($1, $2, $3)
RETURNING *;

-- name: UpdatePasswordHash :exec
UPDATE users SET password_hash = $2, updated_at = now() WHERE id = $1;

-- Also ends the sessions of the user's Spaces: they are opened from the same login.
-- name: RevokeAllUserRefresh :exec
UPDATE refresh_tokens SET revoked_at = @revoked_at
WHERE user_id IN (SELECT u.id FROM users u WHERE u.id = @user_id OR u.owner_user_id = @user_id) AND revoked_at IS NULL;

-- Sets the flag the append-only triggers will read to let cascade deletes pass until the transaction
-- ends. The triggers arrive with the journal tables (spec 8.3); until then it has no effect.
-- name: AllowPurge :exec
SELECT set_config('simpul.allow_purge', 'on', true);

-- The id is the user's own, so there is no separate user_id filter. Cascades to every user-owned row.
-- name: DeleteUser :execrows
DELETE FROM users WHERE id = $1;

-- name: DeleteStaleRefreshTokens :execrows
-- Global cleanup job, not user-scoped.
-- Spec 8.6: the caller passes now minus 7 days; a token goes once it expired or was revoked before that.
DELETE FROM refresh_tokens WHERE expires_at < $1 OR revoked_at < $1;
