-- Free Funds does not count against the limit (BR-41).
-- name: CountActiveEnvelopes :one
SELECT count(*) FROM envelopes WHERE user_id = $1 AND NOT is_system AND NOT is_archived;

-- clock_timestamp(): rows made in one transaction (onboarding) keep their order.
-- name: InsertEnvelope :one
INSERT INTO envelopes (user_id, name, kind, icon, color, budget_period, budget_limit_minor, target_minor, target_date, default_category_id, target_parts, created_at)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, clock_timestamp())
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
  default_category_id = @default_category_id, target_parts = @target_parts,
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
SELECT c.account_id, c.envelope_id, c.balance_minor, a.currency, a.parent_account_id
FROM account_envelope_balances c
JOIN accounts a ON a.id = c.account_id AND a.user_id = c.user_id
WHERE c.user_id = $1 AND a.is_budgeted AND NOT a.is_archived
ORDER BY a.sort_order, a.created_at, a.id;

-- BR-24: expenses per Budget and local day. A reversal keeps the original occurred_at, so a voided
-- expense cancels out on its own day. Transfers, allocations and adjustments are not spending.
-- name: ListDailySpent :many
SELECT p.envelope_id::uuid AS envelope_id,
  (p.occurred_at AT TIME ZONE sqlc.arg('timezone')::text)::date AS day,
  (-sum(p.amount_minor))::bigint AS spent_minor
FROM postings p
JOIN journal_entries j ON j.id = p.journal_id AND j.user_id = p.user_id
LEFT JOIN journal_entries o ON o.id = j.reversal_of AND o.user_id = j.user_id
WHERE p.user_id = sqlc.arg('user_id') AND p.envelope_id = ANY(sqlc.arg('envelope_ids')::uuid[])
  AND p.occurred_at >= sqlc.arg('from_date')::date::timestamp AT TIME ZONE sqlc.arg('timezone')::text
  AND p.occurred_at < (sqlc.arg('to_date')::date + 1)::timestamp AT TIME ZONE sqlc.arg('timezone')::text
  AND COALESCE(o.type, j.type) = 'EXPENSE'
GROUP BY 1, 2;

-- BR-29: net movement per Budget since a local day. No account filter on purpose: the start-of-period
-- total counts every account that was budgeted then. An account archived or toggled to tracking since
-- has zero cells, so its past postings net against the account that received the money; filtering
-- them out would make a plain move between accounts look like new saving.
-- name: ListNetSince :many
SELECT p.envelope_id::uuid AS envelope_id, sum(p.amount_minor)::bigint AS net_minor
FROM postings p
WHERE p.user_id = sqlc.arg('user_id') AND p.envelope_id = ANY(sqlc.arg('envelope_ids')::uuid[])
  AND p.occurred_at >= sqlc.arg('from_date')::date::timestamp AT TIME ZONE sqlc.arg('timezone')::text
GROUP BY 1;
