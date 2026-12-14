-- Free Funds does not count against the limit (BR-41).
-- name: CountActiveEnvelopes :one
SELECT count(*) FROM envelopes WHERE user_id = $1 AND NOT is_system AND NOT is_archived;

-- name: InsertEnvelope :one
INSERT INTO envelopes (user_id, name, kind, icon, color, budget_period, budget_limit_minor, target_minor, target_date)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
RETURNING *;

-- name: ListEnvelopes :many
SELECT * FROM envelopes
WHERE user_id = @user_id AND (@include_archived::boolean OR NOT is_archived)
ORDER BY is_system DESC, sort_order, created_at, id;

-- name: GetEnvelope :one
SELECT * FROM envelopes WHERE user_id = $1 AND id = $2;

-- NO KEY UPDATE lets a new cell's foreign key check through.
-- name: LockEnvelope :one
SELECT * FROM envelopes WHERE user_id = $1 AND id = $2 FOR NO KEY UPDATE;

-- The caller holds the row lock and has checked the version.
-- name: UpdateEnvelope :one
UPDATE envelopes SET
  name = @name, kind = @kind, icon = @icon, color = @color,
  budget_period = @budget_period, budget_limit_minor = @budget_limit_minor,
  target_minor = @target_minor, target_date = @target_date, sort_order = @sort_order,
  version = version + 1, updated_at = now()
WHERE id = @id AND user_id = @user_id
RETURNING *;

-- name: ArchiveEnvelope :exec
UPDATE envelopes SET is_archived = true, version = version + 1, updated_at = now()
WHERE user_id = $1 AND id = $2;

-- Cells are written under account locks (BR-02), so holding all of them freezes every cell.
-- name: LockUserAccounts :many
SELECT id FROM accounts WHERE user_id = $1 ORDER BY id FOR UPDATE;

-- name: EnvelopeHasNonZeroCell :one
SELECT EXISTS (
  SELECT 1 FROM account_envelope_balances
  WHERE user_id = $1 AND envelope_id = $2 AND balance_minor <> 0
);

-- Cells of budgeted, active accounts only (BR-26), in account order.
-- name: ListCells :many
SELECT c.account_id, c.envelope_id, c.balance_minor, a.currency
FROM account_envelope_balances c
JOIN accounts a ON a.id = c.account_id AND a.user_id = c.user_id
WHERE c.user_id = $1 AND a.is_budgeted AND NOT a.is_archived
ORDER BY a.sort_order, a.created_at, a.id;
