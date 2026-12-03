# ADR-0004: Journal + postings on (account, envelope) cells

Date: 2026-12-03. Status: Accepted.

## Context
Users hold money in many accounts and want one envelope (for example Food) that can be paid from any account, while still knowing which account holds the Food money. Matching envelopes by name across accounts breaks on typos. A model with two independent dimensions (account balances and envelope balances that must sum equally) needs two reconciliations.

## Decision
- Envelopes are defined once per user. Balances live in cells `(account, envelope)` in `account_envelope_balances`. Each budgeted account has its own Free Funds cell (one system envelope per user).
- Every money event is a `journal_entries` row with one or more `postings`; each posting hits one account and at most one envelope with a signed amount.
- Account balance = sum of its postings = sum of its cells (INV-1, INV-2). Account balance is never negative; cells may be negative (overspent).
- Tracking accounts (other currency or budgeting switched off) have postings without envelopes.
- Journals and postings are append-only (triggers); deletion only inside a purge transaction that sets `simpul.allow_purge`.

## Consequences
- One dimension to reconcile; strong per-account guarantee that envelope money exists in that account.
- Transfers between accounts choose an envelope on each side; allocation is a multi-posting journal.
- Archive requires every cell to be zero, not only the envelope total.

## Alternatives
Global envelopes with an equal-sum invariant (rejected after R6); per-account envelopes matched by name (rejected: fragile); single transactions row with two foreign keys (rejected: nullable columns and special cases).
