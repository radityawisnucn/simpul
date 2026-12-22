-- FR-SYS-08: every posting of the user's journals, reversals and amendments too, oldest first.
-- name: ListJournalExportRows :many
SELECT j.id AS journal_id, j.occurred_at, j.type, j.note, c.code AS category, j.source,
  COALESCE(j.fx_rate::text, '')::text AS fx_rate, j.reversal_of, j.amends_id, j.reversed_at,
  a.name AS account_name, e.name AS envelope_name, p.amount_minor, p.currency
FROM journal_entries j
JOIN postings p ON p.journal_id = j.id AND p.user_id = j.user_id
JOIN accounts a ON a.id = p.account_id AND a.user_id = p.user_id
LEFT JOIN envelopes e ON e.id = p.envelope_id AND e.user_id = p.user_id
LEFT JOIN categories c ON c.id = j.category_id
WHERE j.user_id = $1
ORDER BY j.occurred_at, j.id, p.id;
