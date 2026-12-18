-- Perf seed for ListJournals (issue #23): one user, one Wallet, three Pockets, 12 000 journals.
-- Run against a THROWAWAY database, never the dev one:
--   make perf-seed           (see Makefile: creates simpul_perf, migrates, seeds)
-- Mix: 70% EXPENSE, 20% INCOME, then reversals of every 40th journal and amendments of every 25th.
-- occurred_at spreads over ~3 years with deliberate ties so created_at / reversal / id tie-breaks are used.
\set ON_ERROR_STOP on
SELECT set_config('simpul.allow_purge', 'on', false);

INSERT INTO users (id, email, password_hash, display_name, is_onboarded, income_frequency, income_anchor)
VALUES ('00000000-0000-4000-8000-000000000001', 'perf@example.test', 'x', 'Perf', true, 'MONTHLY', '2024-01-01');

INSERT INTO accounts (id, user_id, parent_account_id, name, type, institution_name, currency, is_budgeted)
VALUES ('00000000-0000-4000-8000-0000000000a0', '00000000-0000-4000-8000-000000000001', NULL, 'Main', 'BANK', 'Perf Bank', 'IDR', true);
INSERT INTO accounts (id, user_id, parent_account_id, name, type, institution_name, currency, is_budgeted)
SELECT ('00000000-0000-4000-8000-0000000000a' || n)::uuid, '00000000-0000-4000-8000-000000000001',
       '00000000-0000-4000-8000-0000000000a0', 'Pocket ' || n, 'BANK', 'Perf Bank', 'IDR', true
FROM generate_series(1, 3) n;

-- Base journals. Times come in groups of 3 sharing one occurred_at.
CREATE TEMP TABLE seed AS
SELECT n,
  ('00000000-0000-4000-8001-' || lpad(n::text, 12, '0'))::uuid AS id,
  CASE WHEN n % 10 < 7 THEN 'EXPENSE' ELSE 'INCOME' END AS type,
  timestamptz '2024-01-01 00:00:00+00' + ((n / 3) * interval '131 minutes') AS occurred_at,
  timestamptz '2024-01-01 00:00:00+00' + (n * interval '37 seconds') AS created_at,
  ('00000000-0000-4000-8000-0000000000a' || (n % 4))::uuid AS account_id,
  (1000 + (n * 7919) % 90000)::bigint AS amount
FROM generate_series(1, 12000) n;

INSERT INTO journal_entries (id, user_id, type, occurred_at, note, created_at)
SELECT id, '00000000-0000-4000-8000-000000000001', type, occurred_at, 'seed ' || n, created_at FROM seed;
INSERT INTO postings (journal_id, user_id, account_id, amount_minor, currency, occurred_at)
SELECT id, '00000000-0000-4000-8000-000000000001', account_id,
       CASE WHEN type = 'EXPENSE' THEN -amount ELSE amount END, 'IDR', occurred_at FROM seed;

-- Reversals of every 40th journal, recorded at the same instant as the original (tests the tie-break).
INSERT INTO journal_entries (user_id, type, occurred_at, reversal_of, created_at)
SELECT '00000000-0000-4000-8000-000000000001', 'REVERSAL', occurred_at, id, created_at FROM seed WHERE n % 40 = 0;
INSERT INTO postings (journal_id, user_id, account_id, amount_minor, currency, occurred_at)
SELECT r.id, r.user_id, s.account_id, -p.amount_minor, 'IDR', r.occurred_at
FROM journal_entries r JOIN seed s ON s.id = r.reversal_of JOIN postings p ON p.journal_id = s.id;

-- Amendments: a later journal amends every 25th (not a multiple of 40) journal; the amended one drops out of the list.
INSERT INTO journal_entries (user_id, type, occurred_at, amends_id, note, created_at)
SELECT '00000000-0000-4000-8000-000000000001', type, occurred_at, id, 'amended ' || n, created_at + interval '1 day'
FROM seed WHERE n % 25 = 0 AND n % 40 <> 0;
INSERT INTO postings (journal_id, user_id, account_id, amount_minor, currency, occurred_at)
SELECT a.id, a.user_id, s.account_id, p.amount_minor + 1, 'IDR', a.occurred_at
FROM journal_entries a JOIN seed s ON s.id = a.amends_id JOIN postings p ON p.journal_id = s.id;

ANALYZE journal_entries;
ANALYZE postings;
SELECT count(*) AS journals, (SELECT count(*) FROM postings) AS postings FROM journal_entries;
