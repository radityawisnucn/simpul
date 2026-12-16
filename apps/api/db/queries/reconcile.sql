-- Reconciliation (spec 8.4). Each query runs over every user on purpose and returns the ids that break the
-- invariant; zero rows is healthy. INV-5 has no query: a budgeted toggle leaves history in the old shape.

-- INV-1: account balance against its postings.
-- name: ReconcileBalances :many
SELECT a.id::text AS ref
FROM accounts a LEFT JOIN postings p ON p.account_id = a.id
GROUP BY a.id, a.balance_minor
HAVING a.balance_minor <> COALESCE(SUM(p.amount_minor), 0);

-- INV-2a: cells against postings.
-- name: ReconcileCells :many
SELECT (c.account_id::text || '/' || c.envelope_id::text)::text AS ref
FROM account_envelope_balances c
LEFT JOIN postings p ON p.account_id = c.account_id AND p.envelope_id = c.envelope_id
GROUP BY c.account_id, c.envelope_id, c.balance_minor
HAVING c.balance_minor <> COALESCE(SUM(p.amount_minor), 0);

-- INV-2b: a budgeted account equals the sum of its cells.
-- name: ReconcileBudgetedSums :many
SELECT a.id::text AS ref
FROM accounts a LEFT JOIN account_envelope_balances c ON c.account_id = a.id
WHERE a.is_budgeted
GROUP BY a.id, a.balance_minor
HAVING a.balance_minor <> COALESCE(SUM(c.balance_minor), 0);

-- INV-4: same-currency transfers, allocations and envelope transfers sum to zero.
-- name: ReconcileZeroSums :many
SELECT j.id::text AS ref
FROM journal_entries j JOIN postings p ON p.journal_id = j.id
WHERE j.type IN ('ENVELOPE_TRANSFER', 'ALLOCATION', 'ACCOUNT_TRANSFER')
GROUP BY j.id
HAVING SUM(p.amount_minor) <> 0;

-- INV-8: a posting's currency is its account's.
-- name: ReconcileCurrencies :many
SELECT p.id::text AS ref
FROM postings p JOIN accounts a ON a.id = p.account_id
WHERE p.currency <> a.currency;

-- INV-9: a Wallet with active Pockets holds nothing itself, in its balance or in a cell.
-- name: ReconcileWalletsWithPockets :many
SELECT w.id::text AS ref
FROM accounts w
WHERE EXISTS (SELECT 1 FROM accounts c WHERE c.parent_account_id = w.id AND NOT c.is_archived)
  AND (w.balance_minor <> 0
       OR EXISTS (SELECT 1 FROM account_envelope_balances b WHERE b.account_id = w.id AND b.balance_minor <> 0));

-- INV-7: an archived account or Budget holds nothing in any cell.
-- name: ReconcileArchived :many
SELECT a.id::text AS ref
FROM accounts a JOIN account_envelope_balances c ON c.account_id = a.id
WHERE a.is_archived AND c.balance_minor <> 0
UNION
SELECT e.id::text
FROM envelopes e JOIN account_envelope_balances c ON c.envelope_id = e.id
WHERE e.is_archived AND c.balance_minor <> 0;
