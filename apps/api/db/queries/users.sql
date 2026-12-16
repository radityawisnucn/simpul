-- name: CreateDemoUser :one
INSERT INTO users (display_name, role, is_demo, demo_expires_at)
VALUES ($1, 'DEMO', true, $2)
RETURNING *;

-- Serialises per-user work such as the password reset rate limit.
-- name: LockUserForUpdate :exec
SELECT id FROM users WHERE id = $1 FOR UPDATE;

-- Serialises the per-user limit checks and envelope archive against account creation.
-- NO KEY UPDATE lets foreign key checks (KEY SHARE) through,
-- so a transaction already holding account locks cannot deadlock with it.
-- name: LockUserForAccountLimit :exec
SELECT id FROM users WHERE id = $1 FOR NO KEY UPDATE;

-- name: GetUserByID :one
SELECT * FROM users WHERE id = $1;

-- The one deliberate cross-user query: the purge job removes every expired demo user (FR-SYS-04).
-- name: DeleteExpiredDemoUsers :execrows
DELETE FROM users WHERE is_demo AND demo_expires_at <= $1;

-- One purge run at a time across API instances (spec 6.5); the lock ends with the transaction.
-- name: TryDemoPurgeLock :one
SELECT pg_try_advisory_xact_lock(hashtext('simpul.demo-purge'));

-- name: UpdateUserProfile :one
UPDATE users SET
  display_name     = $2,
  locale           = $3,
  timezone         = $4,
  income_frequency = $5,
  income_anchor    = $6,
  updated_at       = now()
WHERE id = $1
RETURNING *;

-- Onboarding sets the base currency once, before its accounts are created; a null timezone keeps the stored one.
-- name: UpdateUserSetup :exec
UPDATE users SET
  locale           = @locale,
  base_currency    = @base_currency,
  timezone         = COALESCE(sqlc.narg('timezone'), timezone),
  income_frequency = @income_frequency,
  income_anchor    = @income_anchor,
  updated_at       = now()
WHERE id = @id;

-- name: MarkUserOnboarded :exec
UPDATE users SET is_onboarded = true, updated_at = now() WHERE id = $1;
