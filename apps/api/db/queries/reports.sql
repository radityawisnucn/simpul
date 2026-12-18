-- Read-only figures for /reports (FR-RPT-01..02). No query here writes.

-- The window filters the journal, whose occurred_at every posting copies, so ix_journal_user_time narrows the read to the range.
-- BR-35: INCOME and EXPENSE per local day in the user's base currency. A reversal keeps the original
-- occurred_at and counts under its original's type, so a voided journal nets to zero on its own day (BR-24),
-- and an amend chain counts once. Transfers, allocations, adjustments and opening balances never match.
-- Foreign-currency postings are left out until TKT-19 brings rates (D-81).
-- name: ListDailyFlow :many
SELECT (p.occurred_at AT TIME ZONE sqlc.arg('timezone')::text)::date AS day,
  COALESCE(sum(p.amount_minor) FILTER (WHERE COALESCE(o.type, j.type) = 'INCOME'), 0)::bigint AS inflow_minor,
  COALESCE(-sum(p.amount_minor) FILTER (WHERE COALESCE(o.type, j.type) = 'EXPENSE'), 0)::bigint AS outflow_minor
FROM postings p
JOIN journal_entries j ON j.id = p.journal_id AND j.user_id = p.user_id
LEFT JOIN LATERAL (SELECT oj.type FROM journal_entries oj WHERE oj.id = j.reversal_of AND oj.user_id = j.user_id) o ON true
WHERE p.user_id = sqlc.arg('user_id') AND p.currency = sqlc.arg('currency')::text
  AND j.occurred_at >= sqlc.arg('from_date')::date::timestamp AT TIME ZONE sqlc.arg('timezone')::text
  AND j.occurred_at < (sqlc.arg('to_date')::date + 1)::timestamp AT TIME ZONE sqlc.arg('timezone')::text
  AND COALESCE(o.type, j.type) IN ('INCOME', 'EXPENSE')
GROUP BY 1;

-- Live INCOME and EXPENSE journals in the window that have a posting outside the base currency: the ones the
-- figures above leave out. A voided journal or an amended original has reversed_at set and is not counted.
-- name: CountForeignJournals :one
SELECT count(*)::bigint AS journals FROM journal_entries j
WHERE j.user_id = sqlc.arg('user_id') AND j.type IN ('INCOME', 'EXPENSE') AND j.reversed_at IS NULL
  AND j.occurred_at >= sqlc.arg('from_date')::date::timestamp AT TIME ZONE sqlc.arg('timezone')::text
  AND j.occurred_at < (sqlc.arg('to_date')::date + 1)::timestamp AT TIME ZONE sqlc.arg('timezone')::text
  AND EXISTS (SELECT 1 FROM postings p WHERE p.journal_id = j.id AND p.user_id = j.user_id AND p.currency <> sqlc.arg('currency')::text);

-- Cash and tracking balances in the base currency. A Wallet with active Pockets holds nothing itself (INV-9), and the
-- NOT EXISTS keeps it that way even if that ever changes, so a Pocket is never counted twice.
-- name: SumNetWorthAccounts :one
SELECT COALESCE(sum(a.balance_minor), 0)::bigint AS total_minor FROM accounts a
WHERE a.user_id = $1 AND a.currency = $2 AND NOT a.is_archived
  AND NOT EXISTS (SELECT 1 FROM accounts c WHERE c.parent_account_id = a.id AND c.user_id = a.user_id AND NOT c.is_archived);

-- name: SumFreeFunds :one
SELECT COALESCE(sum(c.balance_minor), 0)::bigint AS total_minor FROM account_envelope_balances c
JOIN envelopes e ON e.id = c.envelope_id AND e.user_id = c.user_id
JOIN accounts a ON a.id = c.account_id AND a.user_id = c.user_id
WHERE c.user_id = $1 AND e.is_system AND a.currency = $2 AND a.is_budgeted AND NOT a.is_archived;

-- BR-39: spending of the window by Budget kind. Free Funds, a tracking account (no envelope) and nothing else
-- come back with a NULL kind: "Unassigned".
-- name: ListSpentByKind :many
SELECT e.kind AS kind, (-sum(p.amount_minor))::bigint AS spent_minor
FROM postings p
JOIN journal_entries j ON j.id = p.journal_id AND j.user_id = p.user_id
LEFT JOIN LATERAL (SELECT oj.type FROM journal_entries oj WHERE oj.id = j.reversal_of AND oj.user_id = j.user_id) o ON true
LEFT JOIN envelopes e ON e.id = p.envelope_id AND e.user_id = p.user_id
WHERE p.user_id = sqlc.arg('user_id') AND p.currency = sqlc.arg('currency')::text
  AND j.occurred_at >= sqlc.arg('from_date')::date::timestamp AT TIME ZONE sqlc.arg('timezone')::text
  AND j.occurred_at < (sqlc.arg('to_date')::date + 1)::timestamp AT TIME ZONE sqlc.arg('timezone')::text
  AND COALESCE(o.type, j.type) = 'EXPENSE'
GROUP BY 1;
