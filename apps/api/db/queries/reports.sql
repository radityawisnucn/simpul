-- BR-35: INCOME and EXPENSE per local day, base currency only (D-81). A reversal counts under its original's type
-- and date (BR-24). The window bounds j.occurred_at, which postings copy, so ix_journal_user_time serves it.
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

-- Live journals (reversed_at null) with a posting outside the base currency: the ones the flow leaves out.
-- name: CountForeignJournals :one
SELECT count(*)::bigint AS journals FROM journal_entries j
WHERE j.user_id = sqlc.arg('user_id') AND j.type IN ('INCOME', 'EXPENSE') AND j.reversed_at IS NULL
  AND j.occurred_at >= sqlc.arg('from_date')::date::timestamp AT TIME ZONE sqlc.arg('timezone')::text
  AND j.occurred_at < (sqlc.arg('to_date')::date + 1)::timestamp AT TIME ZONE sqlc.arg('timezone')::text
  AND EXISTS (SELECT 1 FROM postings p WHERE p.journal_id = j.id AND p.user_id = j.user_id AND p.currency <> sqlc.arg('currency')::text);

-- Leaf accounts only, so a Wallet with active Pockets never counts its Pockets twice.
-- name: SumNetWorthAccounts :one
SELECT COALESCE(sum(a.balance_minor), 0)::bigint AS total_minor FROM accounts a
WHERE a.user_id = $1 AND a.currency = $2 AND NOT a.is_archived
  AND NOT EXISTS (SELECT 1 FROM accounts c WHERE c.parent_account_id = a.id AND c.user_id = a.user_id AND NOT c.is_archived);

-- name: SumFreeFunds :one
SELECT COALESCE(sum(c.balance_minor), 0)::bigint AS total_minor FROM account_envelope_balances c
JOIN envelopes e ON e.id = c.envelope_id AND e.user_id = c.user_id
JOIN accounts a ON a.id = c.account_id AND a.user_id = c.user_id
WHERE c.user_id = $1 AND e.is_system AND a.currency = $2 AND a.is_budgeted AND NOT a.is_archived;

-- BR-39: a NULL kind is Free Funds or a tracking account: "Unassigned".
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

-- Accounts the net worth leaves out for want of a rate: active leaf accounts in another currency that hold money.
-- name: CountForeignBalances :one
SELECT count(*)::bigint AS accounts FROM accounts a
WHERE a.user_id = $1 AND a.currency <> $2 AND NOT a.is_archived AND a.balance_minor <> 0
  AND NOT EXISTS (SELECT 1 FROM accounts c WHERE c.parent_account_id = a.id AND c.user_id = a.user_id AND NOT c.is_archived);
