<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 18. Decision Log, Assumptions, Backlog

### 18.1 Decisions (grill-me session, 2026-12-03)

D-01 to D-22 are in 6.3. Product and domain decisions:

| ID | Decision | Round | Replaces (v0.1) |
| --- | --- | --- | --- |
| D-23 | Goal: real daily use by owner and friends, mobile showcase, QA portfolio | R2 | Portfolio demo only |
| D-24 | Capacity 20 h/week; beta 2027-04-30, marketing May, QA June, public release 2027-06-30 | R2, R5, R7 | Open question Q1 |
| D-25 | Real users allowed; no App Store or Play Store | R2 | Reviewer-only demo |
| D-26 | Name Simpul (no finance app with this name found on the App Store, 2026-12-03) | R2, R3 | Kantong |
| D-27 | Institutions shown as colored monograms, no official logos | R7 | — |
| D-28 | Mobile is the product; the web dashboard is replaced by the Flutter web build (PWA) | R2 | Next.js dashboard |
| D-29 | Marketing site in Astro after the beta, separate spec | R2, R3 | Next.js landing in core scope |
| D-30 | Cell model: envelopes are user-level, balances are per (account, envelope), each account has its own Free Funds; account balance = sum of its cells | R6, R7 | Pockets only, no accounts |
| D-31 | Account balance never negative; cells may be negative (overspent) | R1 | Pocket balance never negative |
| D-32 | No credit or paylater accounts in the ledger; debts only as Wealth snapshots (Could) | R1, R6 | — |
| D-33 | IDR and USD in v1.0: base currency chosen at onboarding; other-currency accounts are tracking accounts; automatic USD/IDR reference rate; FX transfers record both amounts | R2, R3 | IDR only |
| D-34 | Any account can be tracking via "Include in budget" off (zero balance to switch) | R5 | — |
| D-35 | Corrections through Edit (reversal + new journal) and Void; adjust balance through ADJUSTMENT | R1, R2, R4 | Reversal only, edit note/category |
| D-36 | Categories optional, system list only, default from envelope | R2 | Custom categories |
| D-37 | Envelope kinds NEEDS, WANTS, SAVINGS; ratio target editable, default 50/30/20 | R6, R7 | SPENDING, SAVING |
| D-38 | Soft limits per DAILY, WEEKLY or MONTHLY window; balances roll over; periods computed, never stored | R1, R3 | — |
| D-39 | Income frequency defines the main period; MONTHLY limits follow the pay cycle; user timezone stored | R2 | Asia/Jakarta default |
| D-40 | Wealth outside the ledger, manual prices for every class, NUMERIC quantities and prices, no trade or price history | R1, R3 | — |
| D-41 | Bills and recurring (expense and income) with Mark as paid or received; no automatic posting | R1, R6 | Subscriptions parked |
| D-42 | End-of-period projection, savings target dates, allocation helpers (Repeat last, Fill shortfalls) | R6 | — |
| D-43 | Calendar and streaks in v1.0 (Should); challenges in v1.1 | R7 | — |
| D-44 | Onboarding in 7 steps with institution and asset pickers, one atomic call; demo opens a fresh onboarding without sample data | R1, R7 | 3-step wizard, seeded demo |
| D-45 | Offline: cards and last Home snapshot only; writes need network | R1 | — |
| D-46 | App lock with PIN, biometrics on Android (Should) | R1 | — |
| D-47 | Email OTP reset and account deletion are Must; no email verification at signup | R2 | Delete account Could |
| D-48 | QA phase with Qase, Newman, Playwright, Maestro; semantics identifiers from M1 | R5 | Cypress |
| D-49 | Global envelope identity with per-account cells chosen over name matching and over iBudgetAll's per-account mode switch | R6, R7 | — |
| D-50 | Owner writes or reviews ledger, locking, idempotency, migrations and budget math line by line | R1 | — |
| D-51 | Design system paused (2026-12-03): first drafts looked generic; architecture (TKT-01, TKT-02) goes first with unstyled default widgets; design resumes when the owner brings visual references, before the first UI-heavy ticket (TKT-07 onboarding at the latest). Font choice (Plus Jakarta Sans) stays decided. | post-R8 | TKT-00 design before TKT-01 |
| D-52 | Migrations are incremental per ticket (TKT-02 creates only what the walking skeleton needs; later tickets add their tables) instead of one big initial migration; spec 8.3 remains the target schema | post-R8 | single 00001_init |
| D-53 | Local device testing uses the iOS Simulator (Safari, PWA) and Chrome; no Android emulator on the owner's Mac. The Android APK is still shipped and is tested only by the CI Android emulator jobs (14.2, 15.3) | owner, 2026-12-03 | — |
| D-54 | Hosting work is deferred to TKT-02D, scheduled in M6 before the beta: domain, homelab or VPS, Cloudflare Tunnel, Pages, R2 backups, pull-based deployer, staging and production. The host choice (homelab per ADR-0009, or a VPS) is reopened there. TKT-02 delivers only what runs locally and in CI: the api image, a production-like compose stack, an image smoke test and an APK build check  (ADR-0012) | owner, 2026-12-03 | A-11 |
| D-62 | Tabs: Home, Amplop, Aktivitas, Kekayaan; Lainnya behind the Home avatar (ADR-0017) | owner, 2026-12-08 | Home, Amplop, Kekayaan, Lainnya |
| D-63 | Home has four blocks led by Free Funds and safe to spend per day; limit bars mark elapsed time; plain empty states (ADR-0017) | owner, 2026-12-08 | seven Home blocks; setup checklist |
| D-64 | Calculator keypad, compact Add form, on-device quick text entry, offline draft, CSV export in v1.0; lent money as a tracking account; transfer fees by hand (ADR-0017) | owner, 2026-12-08 | send queue; receivables feature; fee field |
| D-65 | (Seven-step part replaced by D-71.) demo users choose sample data or empty; credit card accounts are the first v1.1 item and need their own ADR (ADR-0017) | owner, 2026-12-08 | three-step onboarding; credit cards in v1.0 |
| D-66 | Seven items cut now (16.6); beta 2027-05-31, public release 2027-07-31 (ADR-0017) | owner, 2026-12-08 | keep dates and drop the demo |
| D-67 | UI term for envelope becomes Wallet (was Amplop); navigation is an icon-only five-bead pill with Add in the center; Home order is total balance (all accounts), one Free Funds sentence, active card with account sheet, Used (left) and Money in (right), budget per category, recent transactions; one header button opens Streak, Reminder, Badge; palette Amethyst without yellow (ADR-0019) | owner, 2026-12-09 | Amplop, labelled tabs, quick-action tiles |
| D-68 | Money hierarchy Total aset > Wallet (account) > Pocket (child account) > Budget (envelope); Wallet tab shows cards; onboarding follows the hierarchy; type sizes and line heights on a 4 px scale (ADR-0020) | owner, 2026-12-10 | Wallet = envelope (ADR-0019) |
| D-69 | ADR-0020 is Accepted (owner, 2026-12-10, at the start of TKT-08). Schema: `accounts.parent_account_id` with a composite foreign key that keeps owner, currency and budgeted flag equal to the Wallet's; one level and the Pocket's copy of type and institution are enforced by the service; Wallet names are unique per institution, Pocket names per Wallet; Wallets and Pockets both count toward the account limit (BR-41); archiving a Wallet archives its Pockets; TKT-08 creates accounts at balance zero (opening balance, cell checks, converted totals and funded Wallet to Pocket conversion wait for TKT-10, 09, 19 and 10); ADR-0018 and ADR-0019 stay Proposed, ADR-0020 settles only their Wallet term | owner, 2026-12-10 | ADR-0019 Wallet = envelope |
| D-70 | Real bank card art may ship in the app, sourced from bank pages and listed in SOURCES.md; owner accepts the risk; repo stays private while the files are committed (ADR-0021) | owner, 2026-12-11 | logo-free skins only (ADR-0020) |
| D-71 | ADR-0018 and ADR-0019 are Accepted (owner, 2026-12-11, readings R1 to R5 of ADR-0018 and R1, R2, R5 of ADR-0019 as written). Onboarding is six steps in the ADR-0020 order with Limit, Bill and Saving Budgets and a three-step product tour; assets and the bills step leave onboarding; the tour is TKT-34 | owner, 2026-12-11 | seven steps (D-65), Worthful-style checklist |
| D-72 | TKT-10 defaults, pending owner review in the TKT-10 pull request: (1) `POST /accounts` always requires `Idempotency-Key`, because an opening balance or the move of a Wallet that holds money into a new Pocket writes a journal the client cannot predict; (2) a new Pocket of a Wallet that holds money (so it has no active Pockets) takes over its balance and every non-zero cell in one ACCOUNT_TRANSFER journal, and an `openingBalanceMinor` on the same request is a second journal; (3) requests with one key are serialised by a transaction advisory lock taken before every other lock, a key older than 24 hours counts as absent, and an hourly job deletes it; (4) amounts are 1 to 999,999,999,999 minor units (FR-ONB-13) and `occurredAt` is required; (5) `journal_entries` has no `category_id` and `recurring_item_id` until their tables exist; (6) no INV-5 verification query, because a budgeted toggle leaves history in the old shape; (7) a posting to a Wallet that has active Pockets is 409 `ACCOUNT_HAS_POCKETS`; (8) account deletion locks the user row with NO KEY UPDATE and then every account, which removes a deadlock with a posting in flight; (9) archived Pockets do not count (owner 2026-12-15): a Wallet whose Pockets are all archived takes postings again, shows its own balance, and a new Pocket on it takes its money over as in (2); there is no unarchive yet, and when one comes, unarchiving a Pocket under a Wallet that holds money is 409 `ACCOUNT_NOT_EMPTY` | owner, pending | ADR-0004, 0006, 0007, 0020 |
| D-73 | TKT-11 defaults, pending owner review in the TKT-11 pull request: (1) `POST /transfers/account` with the same account on both sides is 400 `SAME_SOURCE_AND_TARGET`, and moving between Budgets of one account is `/transfers/envelope`; (2) a budgeted source without `fromEnvelopeId` takes from Free Funds (as an expense); a target without `toEnvelopeId` (BR-14) is the source Budget when both sides are budgeted, Free Funds when only the target is budgeted, and none on a tracking target; (3) `CELL_OVERSPENT` is returned when the source cell ends below zero (cells may go negative, BR-03); (4) different currencies are 400 `CURRENCY_MISMATCH` until FX transfers land (TKT-19); (5) both endpoints answer with `TransferResult`: the journal, every touched account balance, every touched cell, and warnings; (6) the transfer review sheet moves to TKT-14, where the mobile screens live (owner, pending) | owner, pending | BR-03, BR-14, INV-9 |
| D-74 | The Flutter UI follows the FigCraft mockups, converted by hand from exported tokens; D-51 pause lifted; mockup-only features are not built without an ADR (ADR-0022) | owner, 2026-12-14 | D-51, plain widgets |
| D-75 | TKT-07 defaults, approved by the owner 2026-12-16 (backend and mobile connection, branch `tkt-07-connect-api`): (1) the Flutter institution list stays local, because it carries the card art and colours; the backend catalog (`apps/api/internal/catalog/catalog.json`) is the source for validation, and a Flutter test fails when the two code lists differ; (2) a Bill's due day is not stored until TKT-16 creates `recurring_items`, so `recurringItems` stays `[]` (a non-empty list is 400 `NOT_ALLOWED`), as does `assets`; (3) the wizard draft maps to `POST /onboarding/complete` like this: same-named Budgets of different Pockets become one envelope (ADR-0018 R1, case-insensitive) with one allocation per Pocket; a Limit is kind `NEEDS` (the preset Fun is `WANTS`) with `budgetPeriod` from the income frequency (daily DAILY, weekly and biweekly WEEKLY, monthly MONTHLY), `budgetLimitMinor` the amount entered and an allocation of the same amount; a Bill is kind `NEEDS` without a limit and an allocation of the amount; a Saving is kind `SAVINGS` with `targetMinor` the amount, no target date, and an allocation of the amount; a merged Budget's limit (Limit) and target (Saving) is the SUM of the leaf amounts, while allocations stay per leaf; in the app, money and Budget identity use server ids, and the same-name merge happens only in the draft and when the request is built; (4) an allocation larger than the Pocket's Free Funds is 409 `INSUFFICIENT_FUNDS` and nothing is saved (the wizard already prevents it, ADR-0018 R2); (5) the wizard does not send `timezone` (the app has no IANA source without a new dependency, which needs an ADR), so the server default `Asia/Jakarta` stays, and `profile.locale` is the active app language; (6) a demo user who picks sample data keeps the in-memory sample and calls no domain endpoint until TKT-31, a demo user who starts empty runs the wizard and completes like anyone else (limits 20 accounts and 15 Budgets); (7) until TKT-13 (history) and TKT-14 (budget engine) exist, Home's spent and income figures, Activity and the last-three list show only what was recorded in this session (display only), not read from the server; (8) the amount keypad keeps treating typed digits as minor units, so for USD (no decimal key) "5" is $0.05: FR-TXN-12 does not define it, and the owner decided on 2026-12-16 to leave it as it is for now (backlog, a later ticket); (9) a Wallet that gets Pockets in the same `complete` request sends `openingBalanceMinor` 0, any other value is 400 `NOT_ALLOWED` on `accounts[i].openingBalanceMinor` (the Pocket takes over its Wallet's money, so the Wallet's own balance would move silently); the money goes on the Pocket entries; (10) until `GET /budget/current` exists (TKT-14 backend), the app's `load()` uses 2 + N requests (accounts, Budgets, then one `GET /accounts/{id}` per budgeted top-level Wallet, because the list endpoints carry no cells) | owner, 2026-12-16 | ADR-0018, ADR-0020, BR-41, INV-9 |
| D-76 | Owner-approved 2026-12-16 for TKT-12 to TKT-14: (1) history order and running balance use `occurred_at`, then `created_at`, reversal first, then `id` (BR-45); (2) Wallets with Pockets keep refusing reverse and amend of old journals (INV-9); (3) BR-29 counts from the total at the start of the income period, so money set aside in the current period, onboarding allocations included, counts from the next one; (4) `PATCH /journals/{id}` edits the note only until categories exist | owner, 2026-12-16 | BR-29, BR-45, INV-9 |
| D-77 | Welcome is a pager of five slides with the way in fixed below it (Monveo's pattern, Worthful's wording); no separate intro route, no seen flag; splash and router wait for the splash intro itself. Owner chose four slides on 2026-12-17 and found the separate-carousel cut odd the same day; ADR-0023 Proposed. | ADR-0023 |
| D-78 | BR-29 `ListNetSince` keeps no `is_budgeted` or `is_archived` filter (issue #22). Tests show no drift: an archived or toggled account has zero cells, so its postings net against the account that received the money or leave the Budget. Filtering like `ListCells` would turn a move between accounts into new saving and shift `requiredPerPeriodMinor` | issue #22 | BR-26, BR-29, D-76 |

### 18.2 Details reviewed in round R8 (2026-12-03)

| ID | Detail | Outcome |
| --- | --- | --- |
| A-01 | The income anchor is stored as one date; its weekday, date or day of month is used depending on frequency. | Confirmed |
| A-02 | Free Funds is one system envelope per user whose cells live in each budgeted account. | Confirmed |
| A-03 | Allocation is its own journal type (ALLOCATION) so "Repeat last" can find it. | Confirmed |
| A-04 | A reversal keeps the original's occurred_at, so voided items disappear from their own period (v0.1 used now). | Confirmed |
| A-05 | MONTHLY envelope limits use the calendar month when income frequency is not MONTHLY. | Confirmed |
| A-06 | Recurring items store an anchor date so monthly clamping never drifts. | Confirmed |
| A-07 | Foreign-currency income and expense are converted at the reference rate of their local date and included in reports (BR-35, TC-API-042, 043). | **Changed** (was: base currency only) |
| A-08 | Archive of accounts needs a zero balance and all cells zero; budgeted toggle needs the same. | Confirmed |
| A-09 | Free Funds spending is shown as "Unassigned" and excluded from the ratio. | Confirmed |
| A-10 | PWA is hosted on Cloudflare Pages; only the API runs on the homelab. | Confirmed |
| A-11 | Staging environment from M1: main deploys to staging automatically, version tags promote the same image to production, pull-based deployer with health-check rollback (6.6, 15.1). Chosen for real-world practice. | **Deferred (D-54)** until TKT-02D |
| A-12 | Reference rate updated automatically every day (00:30 WIB, hourly retries, 5-year backfill); still flagged stale after 4 days without a new rate (FR-FX-01). | **Changed** (was: polled every 6 h) |
| A-13 | Bill notifications at 09:00 local time one day before due. | Confirmed |
| A-14 | Limits: 40 accounts, 30 envelopes, 50 cards, 100 assets, 50 recurring items; demo half, 500 journals. | Confirmed |
| A-15 | Argon2id parameters m = 64 MiB, t = 3, p = 2; revisit after the homelab hardware is known. | Confirmed |

Effort impact of the changes: staging and promotion about +10 h, now in TKT-02D (M6, D-54), report conversion about +6 h in TKT-17.

### 18.3 Open questions

None blocking. To settle in TKT-02D (D-54): exact domain availability (`simpul.my.id`) and the host (homelab hardware and disk encryption, or a VPS). To settle before TKT-07: the design system direction (D-51).

### 18.4 Backlog after v1.0

Challenges; automatic crypto (CoinGecko) and stock prices; trade and price history; credit card and paylater accounts in the ledger (first v1.1 item); Web Push for iOS PWA; TestFlight and Sign in with Apple; desktop layout; bank connections; YNAB import; camera card scan; AI text and receipt entry; next-cycle budget drafts; physical cash envelopes.

### 18.5 Next steps

1. ~~Check the assumptions in 18.2~~ done in R8.
2. TKT-00: ~~split this pack into `docs/spec/`~~ and ~~write ADRs 0001 to 0011~~ (done 2026-12-03); remaining: design system in `docs/design/`.
3. ~~Buy the domain and confirm homelab access~~ moved to TKT-02D (D-54, ADR-0012).
4. Break tickets into a tracker (GitHub Issues) and start TKT-01.
