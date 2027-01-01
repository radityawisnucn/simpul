-- BR-35: INCOME and EXPENSE per local day in one currency (the display currency); journals in the other currency come
-- from ListForeignFlow, which converts each one. A reversal counts under its original's type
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
  AND (sqlc.narg('account_id')::uuid IS NULL OR p.account_id IN (SELECT a.id FROM accounts a
    WHERE a.user_id = sqlc.arg('user_id') AND (a.id = sqlc.narg('account_id')::uuid OR a.parent_account_id = sqlc.narg('account_id')::uuid)))
GROUP BY 1;

-- BR-35: INCOME and EXPENSE per journal and currency for every currency but the one given, each with its local day, so
-- Go converts and rounds them one by one (BR-28). live: a journal not voided, the ones counted when no rate exists.
-- name: ListForeignFlow :many
SELECT (j.occurred_at AT TIME ZONE sqlc.arg('timezone')::text)::date AS day, p.currency::text AS currency,
  (j.type IN ('INCOME', 'EXPENSE') AND j.reversed_at IS NULL)::boolean AS live,
  COALESCE((SELECT COALESCE(pc.code, c.code) FROM categories c LEFT JOIN categories pc ON pc.id = c.parent_id WHERE c.id = COALESCE(o.category_id, j.category_id)), '')::text AS category,
  COALESCE(sum(p.amount_minor) FILTER (WHERE COALESCE(o.type, j.type) = 'INCOME'), 0)::bigint AS inflow_minor,
  COALESCE(-sum(p.amount_minor) FILTER (WHERE COALESCE(o.type, j.type) = 'EXPENSE'), 0)::bigint AS outflow_minor
FROM postings p
JOIN journal_entries j ON j.id = p.journal_id AND j.user_id = p.user_id
LEFT JOIN LATERAL (SELECT oj.type, oj.category_id FROM journal_entries oj WHERE oj.id = j.reversal_of AND oj.user_id = j.user_id) o ON true
WHERE p.user_id = sqlc.arg('user_id') AND p.currency <> sqlc.arg('currency')::text
  AND j.occurred_at >= sqlc.arg('from_date')::date::timestamp AT TIME ZONE sqlc.arg('timezone')::text
  AND j.occurred_at < (sqlc.arg('to_date')::date + 1)::timestamp AT TIME ZONE sqlc.arg('timezone')::text
  AND COALESCE(o.type, j.type) IN ('INCOME', 'EXPENSE')
  AND (sqlc.narg('account_id')::uuid IS NULL OR p.account_id IN (SELECT a.id FROM accounts a
    WHERE a.user_id = sqlc.arg('user_id') AND (a.id = sqlc.narg('account_id')::uuid OR a.parent_account_id = sqlc.narg('account_id')::uuid)))
GROUP BY j.id, p.currency, o.category_id;

-- Leaf accounts only, so a Wallet with active Pockets never counts its Pockets twice. One row per account with its
-- balance and the Free Funds it holds (budgeted accounts only), so each is converted on its own (BR-32).
-- name: ListNetWorthAccounts :many
SELECT a.currency::text AS currency, a.balance_minor,
  (CASE WHEN a.is_budgeted THEN COALESCE((SELECT sum(c.balance_minor) FROM account_envelope_balances c
    JOIN envelopes e ON e.id = c.envelope_id AND e.user_id = c.user_id
    WHERE c.account_id = a.id AND c.user_id = a.user_id AND e.is_system), 0) ELSE 0 END)::bigint AS free_funds_minor
FROM accounts a
WHERE a.user_id = $1 AND NOT a.is_archived
  AND NOT EXISTS (SELECT 1 FROM accounts c WHERE c.parent_account_id = a.id AND c.user_id = a.user_id AND NOT c.is_archived);

-- BR-39: a NULL kind is Free Funds or a tracking account: "Unassigned". NEEDS, WANTS and NULL are the net spending;
-- SAVINGS is what was set aside, the net of every posting but expenses and their reversals (told apart as in BR-24).
-- No account filter, for the reason at ListNetSince: only budgeted accounts post to an envelope.
-- name: ListSpentByKind :many
SELECT e.kind AS kind, (CASE WHEN e.kind = 'SAVINGS' THEN sum(p.amount_minor) ELSE -sum(p.amount_minor) END)::bigint AS spent_minor
FROM postings p
JOIN journal_entries j ON j.id = p.journal_id AND j.user_id = p.user_id
LEFT JOIN LATERAL (SELECT oj.type FROM journal_entries oj WHERE oj.id = j.reversal_of AND oj.user_id = j.user_id) o ON true
LEFT JOIN envelopes e ON e.id = p.envelope_id AND e.user_id = p.user_id
WHERE p.user_id = sqlc.arg('user_id') AND p.currency = sqlc.arg('currency')::text
  AND j.occurred_at >= sqlc.arg('from_date')::date::timestamp AT TIME ZONE sqlc.arg('timezone')::text
  AND j.occurred_at < (sqlc.arg('to_date')::date + 1)::timestamp AT TIME ZONE sqlc.arg('timezone')::text
  AND (COALESCE(o.type, j.type) = 'EXPENSE') = (e.kind IS DISTINCT FROM 'SAVINGS')
GROUP BY 1;

-- BR-49: EXPENSE or INCOME per category in one currency; a reversal counts under the category its original has now,
-- and a part under the whole it belongs to (ADR-0073).
-- name: ListFlowByCategory :many
SELECT COALESCE(pc.code, c.code, '')::text AS category, (CASE WHEN @flow_type::text = 'INCOME' THEN sum(p.amount_minor) ELSE -sum(p.amount_minor) END)::bigint AS amount_minor
FROM postings p
JOIN journal_entries j ON j.id = p.journal_id AND j.user_id = p.user_id
LEFT JOIN journal_entries o ON o.id = j.reversal_of AND o.user_id = j.user_id
LEFT JOIN categories c ON c.id = COALESCE(o.category_id, j.category_id)
LEFT JOIN categories pc ON pc.id = c.parent_id
WHERE p.user_id = sqlc.arg('user_id') AND p.currency = sqlc.arg('currency')::text
  AND j.occurred_at >= sqlc.arg('from_date')::date::timestamp AT TIME ZONE sqlc.arg('timezone')::text
  AND j.occurred_at < (sqlc.arg('to_date')::date + 1)::timestamp AT TIME ZONE sqlc.arg('timezone')::text
  AND COALESCE(o.type, j.type) = @flow_type::text
  AND (sqlc.narg('account_id')::uuid IS NULL OR p.account_id IN (SELECT a.id FROM accounts a
    WHERE a.user_id = sqlc.arg('user_id') AND (a.id = sqlc.narg('account_id')::uuid OR a.parent_account_id = sqlc.narg('account_id')::uuid)))
GROUP BY 1;

-- BR-50: the local days the user entered something, oldest first. created_at, not occurred_at: a backdated entry counts
-- on the day it was made. An edit is not a new entry (amends_id).
-- name: ListRecordedDays :many
SELECT DISTINCT (created_at AT TIME ZONE sqlc.arg('timezone')::text)::date AS day
FROM journal_entries
WHERE user_id = sqlc.arg('user_id') AND source <> 'SYSTEM' AND amends_id IS NULL AND type NOT IN ('OPENING_BALANCE', 'ALLOCATION', 'REVERSAL')
ORDER BY 1;
