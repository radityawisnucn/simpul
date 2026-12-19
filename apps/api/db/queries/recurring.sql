-- name: InsertRecurringItem :one
INSERT INTO recurring_items (user_id, kind, name, amount_minor, currency, account_id, envelope_id, category_id, cycle, anchor_date, next_due_date, note)
VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)
RETURNING *;

-- name: GetRecurringItem :one
SELECT * FROM recurring_items WHERE user_id = $1 AND id = $2;

-- Settle and edit lock the item after the account rows (ADR-0006).
-- name: LockRecurringItem :one
SELECT * FROM recurring_items WHERE user_id = $1 AND id = $2 FOR UPDATE;

-- Active items first, then by due date.
-- name: ListRecurringItems :many
SELECT * FROM recurring_items WHERE user_id = $1 ORDER BY NOT is_active, next_due_date, name, id;

-- name: CountRecurringItems :one
SELECT count(*) FROM recurring_items WHERE user_id = $1;

-- name: UpdateRecurringItem :one
UPDATE recurring_items SET
  name = @name, amount_minor = @amount_minor, currency = @currency, account_id = @account_id,
  envelope_id = @envelope_id, category_id = @category_id, cycle = @cycle, anchor_date = @anchor_date,
  next_due_date = @next_due_date, is_active = @is_active, note = @note, updated_at = now()
WHERE user_id = @user_id AND id = @id
RETURNING *;

-- name: AdvanceRecurringItem :one
UPDATE recurring_items SET next_due_date = @next_due_date, last_settled_at = @last_settled_at, updated_at = now()
WHERE user_id = @user_id AND id = @id
RETURNING *;

-- name: DeleteRecurringItem :execrows
DELETE FROM recurring_items WHERE user_id = $1 AND id = $2;

-- What BR-31 and BR-46 count: active items on active budgeted accounts.
-- name: ListProjectedRecurringItems :many
SELECT r.kind, r.amount_minor, r.cycle, r.anchor_date, r.next_due_date
FROM recurring_items r JOIN accounts a ON a.id = r.account_id
WHERE r.user_id = $1 AND r.is_active AND a.is_budgeted AND NOT a.is_archived;
