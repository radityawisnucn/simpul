<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 10. Business Rules and Calculations

### 10.1 Ledger rules

| ID | Rule |
| --- | --- |
| BR-01 | Request amounts are integers above 0; signs exist only on postings. |
| BR-02 | Only LedgerService inserts postings or changes `accounts.balance_minor` and cells, always inside a transaction that holds `FOR UPDATE` locks on every involved account row, taken in ascending id order. Cells are never locked separately. |
| BR-03 | An operation is rejected with INSUFFICIENT_FUNDS if any involved account's current balance would go below zero. Cells may go negative. |
| BR-04 | Posting shape per journal type: INCOME 1 posting (+) to the account's Free Funds cell or tracking account; EXPENSE 1 posting (−) to (account, envelope or Free Funds) or tracking account; ENVELOPE_TRANSFER 2 postings on one account; ALLOCATION 1 negative Free Funds posting and N positive envelope postings on one account; ACCOUNT_TRANSFER 2 postings, one per account, same currency (the move of a Wallet that holds money into a new Pocket is an ACCOUNT_TRANSFER with one such pair per non-zero cell, or one pair without envelope on a tracking Wallet); FX_TRANSFER 2 postings, different currencies, `fx_rate` = implied rate; ADJUSTMENT 1 posting (+ or −) to Free Funds or tracking account; OPENING_BALANCE 1 posting (+) to Free Funds or tracking account; REVERSAL mirrors every posting of the original. |
| BR-05 | `occurred_at` between now − 5 years and now + 5 minutes. Postings copy `occurred_at` from their journal. |
| BR-06 | Reversal: allowed once per journal; not for REVERSAL or OPENING_BALANCE; mirrors every posting; takes the original's `occurred_at` (so the pair nets out in the same period) and `created_at` = now; sets `reversed_at` on the original; rejected if any account would go below zero. Also rejected with 409 `ARCHIVED` (an account or Budget of the journal is archived), `ACCOUNT_HAS_POCKETS` (a Wallet that now has active Pockets, INV-9; owner-approved 2026-12-16, D-76) or `NOT_REVERSIBLE` (an account changed `isBudgeted` since, INV-5): such a journal cannot be voided until the cause is undone. The `ARCHIVED` and `isBudgeted` cases are defaults pending owner review. |
| BR-07 | Amend = reversal (BR-06) + new journal with `amends_id` = original id, in one transaction. Allowed for INCOME, EXPENSE, ENVELOPE_TRANSFER, ACCOUNT_TRANSFER, FX_TRANSFER, ALLOCATION; FX_TRANSFER is allowed since TKT-19 (the new journal stores its own implied rate). An amended ALLOCATION keeps Free Funds at or above zero on the net of the reversal and the new journal. A new journal keeps the category of the original unless the amendment sets one (BR-10). History lists only the newest journal of an amend chain, labelled with the original amount. |
| BR-08 | Adjust balance posts `real − current` as ADJUSTMENT to the Free Funds cell (budgeted) or the account (tracking); a zero difference is rejected as VALIDATION_FAILED. A negative adjustment may make Free Funds negative but never the account. |
| BR-09 | Only `note` and `category_id` of a journal change after creation (PATCH). The category changes only on a live INCOME or EXPENSE journal: a REVERSAL keeps the copy of its original's, and a voided or amended-away journal keeps its own, so the pair never splits (409 `NOT_REVERSIBLE`, D-85); its note stays editable. |
| BR-10 | Categories: INCOME journals use INCOME categories, EXPENSE journals use EXPENSE categories, others have none. Category defaults to the envelope's default category. |
| BR-11 | A budgeted account's currency equals the user's base currency. Turning `is_budgeted` on or off is allowed only at zero balance with all cells zero. |
| BR-12 | Archived accounts and envelopes accept no postings. Archive requires every cell to be zero (INV-7). Free Funds can never be archived. |
| BR-13 | Idempotency keys are scoped to the user and valid 24 hours. The request hash covers method, path and canonical body. |
| BR-14 | Same-currency account transfers default the target envelope to the source envelope if the target account is budgeted, otherwise none. |

### 10.2 Period rules

| ID | Rule |
| --- | --- |
| BR-20 | All calendar logic uses the user's IANA timezone. A journal's local date is `occurred_at` converted to that timezone. |
| BR-21 | Income period containing local date `t`: DAILY: \[t, t\]. WEEKLY: start = latest date ≤ t with the anchor's weekday; end = start + 6. BIWEEKLY: k = floor((t − anchor) / 14 days); start = anchor + 14k; end = start + 13. MONTHLY: d = day of month of the anchor; s(m) = min(d, last day of month m); start = s(this month) if t ≥ s(this month) else s(previous month); end = s(next month after start) − 1 day. |
| BR-22 | Changing frequency or anchor takes effect immediately; periods are recomputed, nothing is migrated. |
| BR-23 | Envelope limit windows: DAILY = local day; WEEKLY = Monday to Sunday; MONTHLY = the income period when frequency is MONTHLY, otherwise the calendar month. A Budget without a limit counts its spending over the income period. |
| BR-24 | Spent(envelope, window) = −(sum of EXPENSE postings of the envelope with local date in the window) − (sum of REVERSAL postings mirroring those EXPENSE postings with local date in the window). Because reversals keep the original date, a voided expense disappears from its period. |
| BR-25 | Remaining = limit − spent (may be negative; UI shows "over by"). Limits are soft: warnings only. |
| BR-26 | Envelope total = sum of its cells in budgeted, non-archived accounts. Overspent cells = cells below zero. |

### 10.3 Money, FX and valuation

| ID | Rule |
| --- | --- |
| BR-27 | Currency exponents: IDR 0, USD 2 (a deliberate deviation from ISO 4217 for IDR; ADR-0005). |
| BR-28 | Conversion of an amount: `to_minor = round_half_even(from_minor × 10^(e_to − e_from) × r)` where r is the USD→IDR reference rate for USD→IDR and 1/r for IDR→USD, computed with 20 significant digits before rounding. |
| BR-29 | Required contribution for a SAVINGS envelope with target and target date: remaining = max(target − start_total, 0), where start_total is the envelope total (BR-26) at the start of the current income period: the current total minus the net of the postings in it whose local date (BR-20) is on or after the period start, so the figure does not move while the user saves or spends during the period; n = number of income periods from the current period start to the period containing the target date, both counted, at least 1; required = ceil(remaining / n). An account archived or toggled to tracking since the period start still counts: its postings stay in the net, because it had to be empty first and the money went to another account or out of the Budget (D-78). Null when no target date. |
| BR-30 | Asset value in its quote currency: `round_half_even(quantity × current_price × 10^e_quote)` minor. Cost = same with avg_buy_price. Unrealized PnL = value − cost; PnL % = PnL / cost with one decimal; both null without avg_buy_price. Stocks: quantity in shares; UI lots = shares / 100. Quantity and prices are exact decimals (never float64); value and cost above 999,999,999,999 minor units are refused; the PnL % is half-even at one decimal and omitted when cost is 0; a DEBT has no PnL (D-80). |
| BR-31 | Projection ("expected left until payday") = sum of budgeted account balances + sum of expected INCOME occurrences of active recurring items on budgeted accounts with due date ≤ period end − sum of expected EXPENSE occurrences (overdue included) with due date ≤ period end. A weekly bill inside a monthly period counts every occurrence. An overdue INCOME is not counted, only an overdue EXPENSE is (D-86). |
| BR-32 | Net worth (display currency X) = Σ convert(account balances) + Σ convert(value of non-debt assets) − Σ convert(value of DEBT assets). Each item is converted and rounded, then summed. Accounts are the active Wallets (a Wallet with Pockets counts its Pockets once, INV-9), the same figures as `grandTotal` of `GET /accounts`; the latest rate is used (not BR-35's per-date rate) and the answer names its date and fetch time; no rate is needed when every item is already in the display currency (D-80). |
| BR-33 | FX deviation warning when \|implied − reference\| / reference > 5%. If no reference rate exists, the transfer is allowed and no warning is computed. The implied rate is IDR minor × 100 / USD minor rounded half-even to 10 decimals, and the reference is the rate of the journal's local date as in BR-35 (D-79). |
| BR-34 | Monthly-equivalent of a recurring item: WEEKLY × 52 / 12, BIWEEKLY × 26 / 12, MONTHLY × 1, QUARTERLY / 3, YEARLY / 12, rounded down, converted to base currency at the reference rate. |
| BR-35 | Reports (cashflow, by envelope, by category, calendar, ratio) count INCOME and EXPENSE journals (and their reversals) in base currency. A foreign-currency journal is converted per journal with BR-28 at the reference rate whose rate date is the latest one on or before the journal's local date; if none exists, the oldest stored rate is used and the report carries `approximated: true`. Transfers, allocations, adjustments and opening balances are excluded. Foreign-currency expenses have no envelope, so they appear under "Unassigned" in envelope and ratio reports. |

### 10.4 Recurring, streaks, ratio

| ID | Rule |
| --- | --- |
| BR-36 | Next due date = anchor advanced by n cycles, where n is the number of settled occurrences since the anchor; MONTHLY, QUARTERLY, YEARLY clamp to the last day of the month (anchor 31 gives 28 or 29 Feb, then 31 Mar, not 28 Mar). |
| BR-37 | Pausing keeps `next_due_date`; resuming moves it to the first occurrence ≥ today, and so does a new anchor or cycle. Paused items are excluded from reminders, projection and monthly totals. A new item starts at its anchor (at most 366 days back); settling moves it one occurrence on from the stored date, not to the first one after today (D-86). |
| BR-38 | Streaks are computed over closed income periods, newest first, at most 24 back. NEEDS streak: periods in which every NEEDS envelope total was ≥ 0 at the period end. SAVINGS streak: periods in which the combined SAVINGS envelope total grew. The current open period never breaks a streak. |
| BR-39 | Ratio: shares of current-period spending by envelope kind; spending from Free Funds shows as "Unassigned" and is excluded from the ratio. Target ratio is the user's ratio (steps of 5, sum 100). |

### 10.5 Cards, limits, formatting

| ID | Rule |
| --- | --- |
| BR-40 | Card numbers are trimmed. EAN13: 13 digits with a valid check digit. CODE39: A-Z, 0-9, space and - . $ / + %. QR and CODE128: printable ASCII up to 64 characters. |
| BR-41 | Per-user limits: 40 active accounts (Wallets and Pockets both count), 30 active envelopes (plus Free Funds), 50 cards, 100 assets, 50 recurring items. Demo users: 20, 15, 25, 50, 25 and 500 journals. |
| BR-42 | Demo users cannot change password, set email or delete the account (it expires). |
| BR-43 | Emails are trimmed and lower-cased. Passwords have at least 10 characters, are never logged, and are hashed with Argon2id (m = 64 MiB, t = 3, p = 2). |
| BR-44 | Display formatting happens only in clients: id locale `Rp 1.250.000` and `US$1.250,00`; en locale `Rp1,250,000` and `$1,250.00`. IDR never shows decimals. |
| BR-45 | Journals are ordered ascending by occurred_at, then created_at, then reversals before non-reversals, then id; the list is the exact descending mirror, and the cursor holds all four. So a void follows the journal it voids, and journals recorded in one transaction count the reversal first. Running balance per account = window sum over postings in this same ascending order. shortcut: the query computes it for the page only (the sum of every visible journal older than the page, plus a window sum from the oldest to the newest page row); no index on the full key and no stored balance, because the unfiltered order already runs from `ix_journal_user_time` (measurements: `apps/api/perf/`, issue #23). The older sum still reads that history, so a page with `accountId` slows down as the journals older than it grow. Trigger: such a page over 100 ms; then store the running balance per posting. |
| BR-46 | (ADR-0017) Safe to spend per day = floor(max(pool, 0) / days). pool = Free Funds total + sum of positive cells of NEEDS and WANTS envelopes in budgeted accounts − active recurring EXPENSE occurrences on budgeted accounts that are overdue or due by the end of the income period. days = days from today to the period end, counting today. |
| BR-47 | Quick text entry reads: an amount (`25000`, `25.000`, `25k`, `25rb`, `1,5jt`), an account name, an envelope or category name, and `hari ini`, `kemarin`, `today` or `yesterday`; the remaining words become the note. One transaction per line; anything not matched is left for the user to choose. |
| BR-48 | (ADR-0020, D-69) Pockets: one level (a Pocket's parent has no parent); the parent must be active and belong to the user; when it holds money (balance or any non-zero cell) the new Pocket takes all of it over in one ACCOUNT_TRANSFER journal, so a Wallet with active Pockets always holds nothing itself (INV-9); archived Pockets do not count, so a Wallet whose Pockets are all archived takes postings again and its next new Pocket takes its money over the same way; a Pocket takes `type`, institution, `currency` and `is_budgeted` from its Wallet. A Wallet's balance is the sum of its active Pockets when it has any. Archiving a Wallet archives its Pockets in the same transaction and needs every balance to be zero (BR-12). Wallet names are unique per user and institution, Pocket names per Wallet, among active accounts. The limit check (BR-41) runs under a `FOR NO KEY UPDATE` lock on the user row so two concurrent creates cannot pass the limit together; a plain `FOR UPDATE` would deadlock with foreign key checks of a transaction that holds account locks. |
