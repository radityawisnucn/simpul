-- name: CountActiveAccounts :one
SELECT count(*) FROM accounts WHERE user_id = $1 AND NOT is_archived;

-- clock_timestamp(): rows made in one transaction (onboarding) keep their order.
-- name: InsertAccount :one
INSERT INTO accounts (user_id, parent_account_id, name, type, institution_code, institution_name, currency, is_budgeted, color, card_design, created_at)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, clock_timestamp())
RETURNING *;

-- The account and its direct children, locked in ascending id order (ledger lock rule).
-- name: LockAccountTree :many
SELECT * FROM accounts
WHERE user_id = $1 AND (id = $2 OR parent_account_id = $2)
ORDER BY id
FOR UPDATE;

-- name: ListAccountTree :many
SELECT * FROM accounts
WHERE user_id = $1 AND (id = $2 OR parent_account_id = $2)
ORDER BY sort_order, created_at, id;

-- name: ListAccounts :many
SELECT * FROM accounts
WHERE user_id = @user_id AND (@include_archived::boolean OR NOT is_archived)
ORDER BY sort_order, created_at, id;

-- No row back means the version is stale or the id is not the user's.
-- name: UpdateAccount :one
UPDATE accounts SET
  name = COALESCE(sqlc.narg('name'), name),
  color = COALESCE(sqlc.narg('color'), color),
  sort_order = COALESCE(sqlc.narg('sort_order'), sort_order),
  is_budgeted = COALESCE(sqlc.narg('is_budgeted'), is_budgeted),
  card_design = CASE WHEN @set_card_design::boolean THEN sqlc.narg('card_design') ELSE card_design END,
  institution_code = CASE WHEN @set_institution::boolean THEN sqlc.narg('institution_code') ELSE institution_code END,
  institution_name = CASE WHEN @set_institution::boolean THEN @institution_name::text ELSE institution_name END,
  version = version + 1,
  updated_at = now()
WHERE id = @id AND user_id = @user_id AND version = @version
RETURNING *;

-- name: SyncPocketsInstitution :exec
UPDATE accounts SET
  institution_code = sqlc.narg('institution_code'),
  institution_name = @institution_name::text,
  updated_at = now()
WHERE user_id = @user_id AND parent_account_id = @parent_account_id;

-- name: ArchiveAccountTree :exec
UPDATE accounts SET is_archived = true, version = version + 1, updated_at = now()
WHERE user_id = $1 AND (id = $2 OR parent_account_id = $2) AND NOT is_archived;

-- The account or one of its Pockets holds money in an envelope (INV-7, BR-11).
-- name: AccountTreeHasNonZeroCell :one
SELECT EXISTS (
  SELECT 1 FROM account_envelope_balances c
  JOIN accounts a ON a.id = c.account_id AND a.user_id = c.user_id
  WHERE c.user_id = $1 AND (a.id = $2 OR a.parent_account_id = $2) AND c.balance_minor <> 0
);

-- name: GetAccount :one
SELECT * FROM accounts WHERE user_id = $1 AND id = $2;
