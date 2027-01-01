-- Written by internal/ledger only (BR-02). Callers lock the accounts first, in ascending id order.

-- No row for an id means it is not the user's. Ascending id order is the ledger lock rule (ADR-0006).
-- name: LockAccountsByID :many
SELECT * FROM accounts
WHERE user_id = @user_id AND id = ANY(@ids::uuid[])
ORDER BY id
FOR UPDATE;

-- Only active Pockets make a Wallet a parent (INV-9, BR-48): once all are archived it takes postings again.
-- name: AccountHasActivePockets :one
SELECT EXISTS (SELECT 1 FROM accounts WHERE user_id = $1 AND parent_account_id = $2 AND NOT is_archived);

-- name: GetFreeFundsID :one
SELECT id FROM envelopes WHERE user_id = $1 AND is_system;

-- created_at is now() for everyone but the demo's sample data (ADR-0038).
-- name: InsertJournal :one
INSERT INTO journal_entries (user_id, type, occurred_at, note, reversal_of, amends_id, category_id, recurring_item_id, fx_rate, source, created_at)
VALUES (@user_id, @type, @occurred_at, @note, @reversal_of, @amends_id, @category_id, @recurring_item_id, sqlc.narg(fx_rate)::text::numeric, COALESCE(sqlc.narg(source)::text, 'MANUAL'), COALESCE(sqlc.narg(created_at)::timestamptz, now()))
RETURNING *;

-- name: InsertPosting :one
INSERT INTO postings (journal_id, user_id, account_id, envelope_id, amount_minor, currency, occurred_at)
VALUES ($1, $2, $3, $4, $5, $6, $7)
RETURNING *;

-- No row back means the balance would go below zero (INV-3); the caller knows the account exists.
-- name: AddAccountBalance :one
UPDATE accounts SET balance_minor = balance_minor + @delta::bigint, updated_at = now()
WHERE id = @id AND user_id = @user_id AND balance_minor + @delta::bigint >= 0
RETURNING balance_minor;

-- A cell may go negative (overspent); it is created on its first posting.
-- name: AddCellBalance :one
INSERT INTO account_envelope_balances (account_id, envelope_id, user_id, balance_minor)
VALUES (@account_id, @envelope_id, @user_id, @delta::bigint)
ON CONFLICT (account_id, envelope_id) DO UPDATE
SET balance_minor = account_envelope_balances.balance_minor + EXCLUDED.balance_minor, updated_at = now()
RETURNING balance_minor;

-- name: ListNonZeroCells :many
SELECT envelope_id, balance_minor FROM account_envelope_balances
WHERE user_id = $1 AND account_id = $2 AND balance_minor <> 0
ORDER BY balance_minor, envelope_id;

-- name: CountJournals :one
SELECT count(*) FROM journal_entries WHERE user_id = $1;

-- name: GetJournal :one
SELECT * FROM journal_entries WHERE user_id = $1 AND id = $2;

-- The columns edited in place (FR-TXN-05, BR-09).
-- name: SetJournalNote :execrows
UPDATE journal_entries SET note = @note WHERE user_id = @user_id AND id = @id;

-- name: SetJournalCategory :execrows
UPDATE journal_entries SET category_id = @category_id WHERE user_id = @user_id AND id = @id;

-- name: ListPostings :many
SELECT * FROM postings WHERE user_id = $1 AND journal_id = $2 ORDER BY id;

-- The reversal and the replacement of one journal (both columns are unique, so two rows at most).
-- name: ListCorrections :many
SELECT id, reversal_of, amends_id FROM journal_entries
WHERE user_id = @user_id AND (reversal_of = @id::uuid OR amends_id = @id::uuid);

-- No row means it was reversed already; reversed_at is set once (BR-06).
-- name: MarkJournalReversed :execrows
UPDATE journal_entries SET reversed_at = now() WHERE user_id = $1 AND id = $2 AND reversed_at IS NULL;

-- History (FR-TXN-04), newest first (BR-45). Amended journals and their amendment reversals are left out (BR-07).
-- The order key (occurred_at, created_at, not a reversal, id) is the same in every window, ORDER BY and cursor.
-- running_balance_minor needs account_id (a Wallet covers its Pockets). It is the balance of every visible journal
-- older than the page (one sum) plus a window sum over the postings from the oldest to the newest page row only.
-- postings.occurred_at is the journal's (post() copies it, journal_guard freezes it), so the p.occurred_at bounds only help the index.
-- shortcut: the older sum still reads that history on every page; the trigger to store a running balance is in BR-45.
-- name: ListJournals :many
WITH visible AS NOT MATERIALIZED (
  SELECT j.* FROM journal_entries j
  WHERE j.user_id = @user_id AND NOT EXISTS (
    SELECT 1 FROM journal_entries n WHERE n.user_id = @user_id AND n.amends_id = COALESCE(j.reversal_of, j.id))
), tree AS (
  SELECT a.id FROM accounts a
  WHERE a.user_id = @user_id AND (a.id = sqlc.narg('account_id')::uuid OR a.parent_account_id = sqlc.narg('account_id')::uuid)
), page AS (
  SELECT v.* FROM visible v
  WHERE (sqlc.narg('account_id')::uuid IS NULL OR EXISTS (
      SELECT 1 FROM postings p WHERE p.user_id = @user_id AND p.journal_id = v.id AND p.account_id IN (SELECT id FROM tree)))
    AND (sqlc.narg('envelope_id')::uuid IS NULL OR EXISTS (
      SELECT 1 FROM postings p
      WHERE p.user_id = @user_id AND p.journal_id = v.id AND p.envelope_id = sqlc.narg('envelope_id')::uuid
        AND (sqlc.narg('account_id')::uuid IS NULL OR p.account_id IN (SELECT id FROM tree))))
    AND (sqlc.narg('type')::text IS NULL OR v.type = sqlc.narg('type')::text)
    -- BR-49, as ListFlowByCategory counts it: a reversal under the category its original has now.
    AND (sqlc.narg('flow_codes')::text[] IS NULL OR (
      SELECT t.type = @flow_type::text AND (COALESCE(c.code, 'none') = ANY(sqlc.narg('flow_codes')::text[]) OR pc.code = ANY(sqlc.narg('flow_codes')::text[]))
      FROM journal_entries t LEFT JOIN categories c ON c.id = t.category_id LEFT JOIN categories pc ON pc.id = c.parent_id
      WHERE t.id = COALESCE(v.reversal_of, v.id) AND t.user_id = @user_id))
    AND (sqlc.narg('from_date')::date IS NULL OR v.occurred_at >=
      sqlc.narg('from_date')::date::timestamp AT TIME ZONE (SELECT u.timezone FROM users u WHERE u.id = @user_id))
    AND (sqlc.narg('to_date')::date IS NULL OR v.occurred_at <
      (sqlc.narg('to_date')::date + 1)::timestamp AT TIME ZONE (SELECT u.timezone FROM users u WHERE u.id = @user_id))
    -- ADR-0048: the note, the place as a row writes it, or a category whose name the client matched.
    AND (sqlc.narg('search')::text IS NULL OR strpos(lower(v.note), lower(sqlc.narg('search')::text)) > 0
      OR EXISTS (
        SELECT 1 FROM postings p
        JOIN accounts a ON a.id = p.account_id AND a.user_id = @user_id
        LEFT JOIN accounts w ON w.id = a.parent_account_id AND w.user_id = @user_id
        LEFT JOIN envelopes e ON e.id = p.envelope_id AND e.user_id = @user_id AND NOT e.is_system
        WHERE p.user_id = @user_id AND p.journal_id = v.id
          AND strpos(lower(concat_ws(' ', w.name, a.institution_name, a.name, e.name)), lower(sqlc.narg('search')::text)) > 0)
      OR EXISTS (
        SELECT 1 FROM journal_entries t JOIN categories c ON c.id = t.category_id LEFT JOIN categories pc ON pc.id = c.parent_id
        WHERE t.id = COALESCE(v.reversal_of, v.id) AND t.user_id = @user_id
          AND (c.code = ANY(sqlc.narg('search_codes')::text[]) OR pc.code = ANY(sqlc.narg('search_codes')::text[]))))
    AND (sqlc.narg('before_at')::timestamptz IS NULL
      OR (v.occurred_at, v.created_at, v.type <> 'REVERSAL', v.id) < (sqlc.narg('before_at')::timestamptz,
        sqlc.narg('before_created_at')::timestamptz, sqlc.narg('before_not_reversal')::boolean, sqlc.narg('before_id')::uuid))
  ORDER BY v.occurred_at DESC, v.created_at DESC, v.type <> 'REVERSAL' DESC, v.id DESC
  LIMIT @max_rows
), oldest AS (
  SELECT occurred_at, created_at, type <> 'REVERSAL' AS not_reversal, id FROM page
  ORDER BY occurred_at, created_at, type <> 'REVERSAL', id LIMIT 1
), newest AS (
  SELECT occurred_at, created_at, type <> 'REVERSAL' AS not_reversal, id FROM page
  ORDER BY occurred_at DESC, created_at DESC, type <> 'REVERSAL' DESC, id DESC LIMIT 1
), span AS (
  SELECT v.id, sum(sum(p.amount_minor)) OVER (ORDER BY v.occurred_at, v.created_at, v.type <> 'REVERSAL', v.id) AS moved_minor
  FROM visible v
  JOIN postings p ON p.journal_id = v.id AND p.user_id = @user_id
  CROSS JOIN oldest o CROSS JOIN newest n
  WHERE sqlc.narg('account_id')::uuid IS NOT NULL
    AND p.account_id IN (SELECT id FROM tree)
    AND p.occurred_at BETWEEN o.occurred_at AND n.occurred_at
    AND (v.occurred_at, v.created_at, v.type <> 'REVERSAL', v.id) >= (o.occurred_at, o.created_at, o.not_reversal, o.id)
    AND (v.occurred_at, v.created_at, v.type <> 'REVERSAL', v.id) <= (n.occurred_at, n.created_at, n.not_reversal, n.id)
  GROUP BY v.id, v.occurred_at, v.created_at, v.type
), before_page AS (
  SELECT COALESCE(sum(p.amount_minor), 0) AS balance_minor
  FROM visible v
  JOIN postings p ON p.journal_id = v.id AND p.user_id = @user_id
  CROSS JOIN oldest o
  WHERE sqlc.narg('account_id')::uuid IS NOT NULL
    AND p.account_id IN (SELECT id FROM tree)
    AND p.occurred_at <= o.occurred_at
    AND (v.occurred_at, v.created_at, v.type <> 'REVERSAL', v.id) < (o.occurred_at, o.created_at, o.not_reversal, o.id)
)
SELECT pg.id, pg.type, pg.occurred_at, pg.created_at, pg.note, pg.reversed_at, pg.reversal_of, pg.amends_id,
  (COALESCE(s.moved_minor, 0) + (SELECT b.balance_minor FROM before_page b))::bigint AS running_balance_minor
FROM page pg
LEFT JOIN span s ON s.id = pg.id
ORDER BY pg.occurred_at DESC, pg.created_at DESC, pg.type <> 'REVERSAL' DESC, pg.id DESC;

-- name: ListPostingsByJournals :many
SELECT * FROM postings WHERE user_id = @user_id AND journal_id = ANY(@journal_ids::uuid[]) ORDER BY id;

-- The first journal of each amend chain: the money that left (or, for income, arrived) there.
-- name: ListOriginalAmounts :many
WITH RECURSIVE chain AS (
  SELECT j.id AS newest_id, j.amends_id AS id FROM journal_entries j
  WHERE j.user_id = @user_id AND j.id = ANY(@journal_ids::uuid[]) AND j.amends_id IS NOT NULL
  UNION ALL
  SELECT c.newest_id, j.amends_id FROM chain c
  JOIN journal_entries j ON j.id = c.id AND j.user_id = @user_id
  WHERE j.amends_id IS NOT NULL
)
SELECT DISTINCT ON (c.newest_id) c.newest_id, abs(p.amount_minor)::bigint AS amount_minor, p.currency
FROM chain c
JOIN journal_entries j ON j.id = c.id AND j.user_id = @user_id AND j.amends_id IS NULL
JOIN postings p ON p.journal_id = j.id AND p.user_id = @user_id
ORDER BY c.newest_id, p.amount_minor;

-- FR-TRF-07: the newest ALLOCATION of the account still in force. An amended one is already reversed, so the chain's newest wins.
-- name: GetLastAllocation :one
SELECT j.id, j.occurred_at FROM journal_entries j
WHERE j.user_id = @user_id AND j.type = 'ALLOCATION' AND j.reversed_at IS NULL
  AND EXISTS (SELECT 1 FROM postings p WHERE p.user_id = @user_id AND p.journal_id = j.id AND p.account_id = @account_id)
ORDER BY j.occurred_at DESC, j.created_at DESC, j.id DESC
LIMIT 1;

-- The Budget lines of an allocation (the Free Funds posting is the negative one); archived Budgets are left out.
-- name: ListAllocationLines :many
SELECT p.envelope_id::uuid AS envelope_id, p.amount_minor
FROM postings p
JOIN envelopes e ON e.id = p.envelope_id AND e.user_id = p.user_id
WHERE p.user_id = @user_id AND p.journal_id = @journal_id AND p.amount_minor > 0 AND NOT e.is_archived
ORDER BY p.id;
