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

-- name: InsertJournal :one
INSERT INTO journal_entries (user_id, type, occurred_at, note, reversal_of, amends_id)
VALUES ($1, $2, $3, $4, $5, $6)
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

-- The only column edited in place (FR-TXN-05).
-- name: SetJournalNote :execrows
UPDATE journal_entries SET note = @note WHERE user_id = @user_id AND id = @id;

-- name: ListPostings :many
SELECT * FROM postings WHERE user_id = $1 AND journal_id = $2 ORDER BY id;

-- The reversal and the replacement of one journal (both columns are unique, so two rows at most).
-- name: ListCorrections :many
SELECT id, reversal_of, amends_id FROM journal_entries
WHERE user_id = @user_id AND (reversal_of = @id::uuid OR amends_id = @id::uuid);

-- No row means it was reversed already; reversed_at is set once (BR-06).
-- name: MarkJournalReversed :execrows
UPDATE journal_entries SET reversed_at = now() WHERE user_id = $1 AND id = $2 AND reversed_at IS NULL;
