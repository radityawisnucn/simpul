# Runbook: reconciliation drift

Reconciliation compares the cached balances with the postings (spec 8.4). It runs once a day and at every API start, and on demand. Drift means a cached number and the ledger disagree. It should never happen: postings are append-only and only `internal/ledger` writes balances.

## Signal

- A log record at error level: `"msg":"reconciliation drift"`, with `invariant` (`INV-1`, `INV-2a`, `INV-2b`, `INV-4`, `INV-7`, `INV-8`, `INV-9`), `count` and `ids`. The ids are account ids, or journal ids for `INV-4`.
- A healthy run logs `reconciliation clean` at info level. `job failed` with name `reconcile` means the queries themselves failed (database down or slow), not drift.

## Check it now

An ADMIN user calls it. The role is set in the database only:

```sql
UPDATE users SET role = 'ADMIN' WHERE email = 'owner@example.com';
```

```bash
curl -s -X POST https://api.simpul.my.id/api/v1/admin/reconcile \
  -H "Authorization: Bearer $ACCESS_TOKEN"
```

The answer is 200 `{"ok": true, "violations": {}}` when clean, or `ok: false` with the ids per invariant. The call reads every user's data and takes a moment at beta size.

## What each invariant means

| Invariant | Meaning |
| --- | --- |
| INV-1 | An account's `balance_minor` differs from the sum of its postings |
| INV-2a, INV-2b | A cell differs from its postings, or a budgeted account differs from the sum of its cells |
| INV-4 | A transfer, allocation or Budget transfer journal does not sum to zero |
| INV-7 | An archived account or Budget still holds money in a cell |
| INV-8 | A posting's currency differs from its account's currency |
| INV-9 | A Wallet that has active Pockets holds money itself |

## What to do

1. Run the check twice a minute apart. A single reading can race a write that was in flight; drift that persists is real.
2. Do not edit postings or balances by hand. Postings are append-only and a hand edit hides the cause.
3. Find the cause from the ids: the account's journals (`journal_entries`, `postings`) around the time the drift first appeared in the daily log, and the deploys of that day.
4. If the cause is a bug, fix it with a test first and correct the balance with an `adjust` journal through the API, so the history shows it.
5. If the cause is unknown or the damage is wide, stop the API and restore from the latest backup (runbook: restore from backup), then replay what the logs can show.
