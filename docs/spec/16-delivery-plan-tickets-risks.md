<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 16. Delivery Plan, Tickets, Risks

### 16.1 Method

Vertical slices: each ticket cuts through database, API, app and tests and is demoable on its own. Capacity: 20 hours per week. Milestones are calendar-checked at each month end; a slip of more than one week triggers the next cut-list item without debate.

### 16.2 Milestones

| Milestone | Outcome | Tickets | Hours | Done by |
| --- | --- | --- | --- | --- |
| M0 | Spec frozen (this pack) and design system | 00 | 30 | 2026-12-15 |
| M1 | Walking skeleton running locally and checked in CI (hosting deferred, D-54) | 01, 02 | 30 | 2027-01-08 |
| M2 | Auth (email, Google, OTP, delete), demo, onboarding (6 steps) and product tour | 03 to 07, 34 | 80 | 2027-01-31 |
| M3 | Accounts, envelopes and cells, ledger core, transfers, edit, void, adjust, history | 08 to 13 | 110 | 2027-03-07 |
| M4 | Budget periods, Home, allocation, recurring, reports, demo sample data, quick text, CSV export | 14 to 18, 31 to 33 | 96 | 2027-04-15 |
| M5 | FX job and FX transfers, wealth, cards | 19 to 21 | 70 | 2027-04-30 |
| M6 | Deploy pipeline (staging and production), PWA polish, hardening, release pipeline → **beta to friends** | 02D, 22 to 25 | 70 | 2027-05-31 |
| M7 | Marketing site, README, demo video | 26, 27 | 80 | 2027-06-30 |
| M8 | QA phase and **public release** | 28 to 30 | 80 | 2027-07-31 |

Dates revised by D-66 (ADR-0017). About 91 hours of new work (rough estimate) went in and about 60 came out through cuts; the hour column above is the original plan. M3 to M6 carry no buffer.

### 16.3 Tickets

| ID | Title | Blocked by | Delivers end to end | Size |
| --- | --- | --- | --- | --- |
| TKT-00 | Spec freeze and design system (design part paused, D-51) | none | this pack split into docs/spec (done), ADRs 0001 to 0011 (done), design tokens and components in docs/design | M |
| TKT-01 | Repository and tooling | 00 | monorepo, Go module, Flutter app, contract folder, generators wired, lint and format, CI skeleton, docker compose, CLAUDE.md, semantics id constants file | M |
| TKT-02 | Walking skeleton (local, D-54) | 01 | api image, production-like compose stack run locally, CI image smoke test and staging APK build check | S |
| TKT-03 | Email auth | 02 | register, login, refresh rotation, logout, me; secure storage (Android) and cookie flow (web) | L |
| TKT-04 | Google Sign-In | 03 | Google on Android and web, automatic linking, set password | M |
| TKT-05 | Password reset and account deletion | 03 | OTP by Resend, reset, change password, delete account with purge flag | M |
| TKT-06 | Demo workspace | 03 | demo start, hourly purge, demo start rate limit (BR-41 limits land with each table's ticket) | S |
| TKT-07 | Onboarding | 03, 08, 09 (schema only) | catalog endpoint, institution catalog JSON, 6-step setup wizard in the ADR-0020 order (language and currency, payday, Wallets, Pockets, Budgets per Pocket, review) with the Limit, Bill and Saving types (ADR-0018), atomic complete, route guards, draft persistence; checks `institutionCode` against the catalog on account create and update. Backend and mobile wiring done on branch `tkt-07-connect-api` (stacked on PR #16): `GET /onboarding/catalog`, the catalog check, `PATCH /me` (display name, locale, timezone, income schedule), `POST /onboarding/complete` (atomic, idempotent; `ledger.Allocate`), see 9.3 and D-75; in the app the wizard completes against the server, Home, Wallet and Budget read the server, Catat and Transfer post to the ledger (one `Idempotency-Key` and one `occurredAt` per attempt), the language is saved on the account, and a Flutter test fails when the institution list and the API catalog differ. Not here: Activity history and Home's Spent and Income figures read from the server (TKT-13, TKT-14; until then Home sums this session's records, D-75 item 7); sample data for demo users (TKT-31); a Bill's due day (TKT-16); a decimal key for USD amounts (owner decided 2026-12-16 to leave it for a later ticket, D-75 item 8); one `GET /budget/current` read instead of 2 + N requests (TKT-14 backend, D-75 item 10); localized institution names (the cash name 'Tunai' is the same text on both sides); the backend keeps `recurringItems` and `assets` empty (TKT-16, TKT-20; D-75 item 2); a `timezone` from the wizard (needs an IANA source, an ADR); presets, categories and asset classes in the catalog; reading history or period figures back from the server (TKT-13, TKT-14; D-75 item 7); the demo sample data (TKT-31; D-75 item 6); the product tour (TKT-34) | L |
| TKT-08 | Accounts | 03 | Wallet and Pocket (ADR-0020, D-69): create, list grouped with Pockets nested, detail, update, budgeted toggle, archive, onboarded guard (403 ONBOARDING_REQUIRED), demo limit of 20 accounts (BR-41). Not here: opening balance (TKT-10), cells in detail (TKT-09), history (TKT-13), converted totals (TKT-19), institution catalog check (TKT-07) | M |
| TKT-09 | Envelopes and cells | 08 | Free Funds at registration, envelope CRUD, cells table, list with totals, detail with cells; account detail gains `cells`; archive and budgeted toggle also require every cell to be zero (INV-7, BR-11); demo limit of 15 envelopes (BR-41) | M |
| TKT-10 | Ledger core | 09 | journals and postings, LedgerService, locks, idempotency, income and expense, overspent warning, triggers, reconciliation queries; opening balance on account create; LedgerService rejects a posting to a Wallet that has active Pockets (INV-9); turning a funded Wallet into one with Pockets moves its balance in one journal; demo limit of 500 journals; completes TC-API-038 "with journals" (demo purge removes an expired demo user that has journals; triggers allow the purge). Not here: `categoryId` and `recurring_item_id` (their tables come later), journal list and detail (TKT-12, 13), an INV-5 query (D-72) | L |
| TKT-11 | Transfers | 10 | envelope transfer, same-currency account transfer, concurrency test, property test. Not here: FX transfer (built in TKT-19); the transfer review screen is built in the mobile UI branch and calls these endpoints in TKT-14; allocation/reversal/amend/adjust in the property test (TKT-12, 15) | L |
| TKT-12 | Corrections | 10 | void, edit (amend), adjust balance, journal detail, note edit. Amend covers INCOME, EXPENSE, ENVELOPE_TRANSFER and ACCOUNT_TRANSFER; amend of FX_TRANSFER came with TKT-19 and amend of ALLOCATION with TKT-15. Reverse and amend are also 409 `ARCHIVED`, `ACCOUNT_HAS_POCKETS` (INV-9) or `NOT_REVERSIBLE` (an account changed `isBudgeted` since, INV-5), see BR-06. Migration 00007 narrows `journal_guard` to `note` and a first `reversed_at`; `category_id` returns with categories (BR-09) | M |
| TKT-13 | History | 10 | journal list, filters, search, cursor, running balance | M |
| TKT-14 | Budget engine and Home | 10 | pure period functions, /budget/current, envelope progress, Home layout, transfer review screen wired to `POST /transfers/*` (screen built in the mobile UI branch, in-memory data until then). Backend half done: period functions, period figures on every Budget, `GET /budget/current` with `safeToSpendPerDayMinor` (BR-46); `incomeDueMinor` and `billsDueMinor` are out of the 9.3 payload until TKT-16 counts recurring items (not yet in the decision log, owner to confirm). Mobile half done (D-88): Home's Safe to spend, Spent and Income come from `GET /budget/current` and `GET /reports/summary`, Activity and the last three from `GET /journals` (first page); the transfer review was already wired to `POST /transfers/*` (TKT-07). `load()` stays at 2 + N requests plus the two period reads, because `/budget/current` carries no cells per account and no Free Funds id (D-75 item 10 needs a backend change first). Not here: load more on Activity, rows for ALLOCATION, ADJUSTMENT, FX_TRANSFER and corrections, the `foreignCurrencyExcluded` notice | L |
| TKT-15 | Allocate income | 14 | allocation journal, Repeat last, Fill shortfalls, Free Funds card. Backend done on branch `tkt-15-allocate-income`: `POST /allocations`, `GET /allocations/last` and `/shortfalls`, amend of ALLOCATION, migration 00008 (`categories` and `category_id`, BR-09 and BR-10, also on income, expense, Budgets and the catalog), D-85. Mobile half done (D-89): the Allocate income screen (S36) with Repeat last and Fill shortfalls on `POST /allocations`, `GET /allocations/last` and `/shortfalls`, an "Alokasikan" button in the Home Free Funds block, and an "Alokasikan" action on the snackbar after an income; a demo on sample data allocates in memory. Not here: the S35 "Gaji masuk" result screen, a category chip on Add, the overspent-cell cover helper (FR-TRF-09), amending an allocation from Activity | M |
| TKT-16 | Bills and recurring | 14 | recurring CRUD, settle, due list, projection, monthly totals, demo limit (BR-41); counts bills in `/budget/current` (BR-31, BR-46). Backend done (PR #31) (stacked on `tkt-15-allocate-income`): migration 00009 (`recurring_items`, `journal_entries.recurring_item_id`, guard), `internal/recurring` (schedule functions BR-34, BR-36, BR-37, service), `GET/POST /recurring-items`, `PATCH/DELETE /recurring-items/{id}`, `POST /recurring-items/{id}/settle`, `projection.incomeDueMinor` and `billsDueMinor`, D-86. Mobile half done (D-90): the Bills screens (S57 to S59) read and write `/recurring-items` through a `BillsRepository` (a demo on sample data keeps its items in memory): list with the monthly total (FR-REC-02), create, mark paid or received with one key per identical attempt, pause, resume and delete, and the 7-day card on Home (FR-REC-04). Not here: editing an existing item's amount, cycle or anchor, "Mark as received" opening Allocate income (TKT-15 mobile), a category chip and a note on the form, undo of a settle | M |
| TKT-17 | Reports (calendar cut, D-66) | 14, 19 | summary, cashflow, ratio card, foreign-currency conversion per journal date. Backend done (PR #36) except the conversion: `internal/report`, `GET /reports/summary`, `/reports/cashflow` and `/reports/ratio`, read-only in one `REPEATABLE READ` transaction, no migration, D-81. Without `fx_rates` (TKT-19) foreign-currency journals are left out and flagged (`foreignCurrencyExcluded`, `excludedJournalCount`) and `displayCurrency` other than the base currency is refused; the conversion per journal date (BR-35) and `approximated` come with TKT-19. Mobile half done (branch `tkt-17-mobile`): the Reports screen reads the calendar month, the Budget ratio card and a six month trend from these endpoints, with the foreign-currency note counting the journals left out; no chart dependency | M |
| TKT-18 | Savings targets (streaks cut, D-66) | 14 | required contribution. Backend done (PR #32): BR-29 was already built in TKT-14, so the ticket is an audit that pins its edges with tests (target date today or past, target reached, void, list, single read and `/budget/current` agree, target validation answers 400), D-82. Mobile half done on branch `tkt-18-mobile` (D-91): the "Target baru" tile and form (Budget plus first allocation), target progress, date and required contribution on the Budget detail, and a tour step for targets; the white spotlight cut-out is not built | S |
| TKT-19 | FX | 11 | daily Frankfurter job with retries, 5-year backfill, /fx/latest, FX transfer, display toggle, net worth conversion, converted grand total on `GET /accounts` (FR-ACC-02). Backend merged (PR #28; migration 00009, `internal/fx`, `GET /fx/latest`, `POST /transfers/fx`, amend of FX_TRANSFER, `grandTotal` and `fx` on `GET /accounts`, D-79). Mobile half done in the `tkt-19-mobile` branch (D-92): FX transfer form with two amounts, implied rate and the 5% warning, reference-rate label and converted grand total on Home and the Wallet tab, notices for foreign journals the figures leave out, FX rows in Activity, a Wallet in dollars in the demo. Not here: a display toggle (IDR/USD) on Home and the Wallet tab (Wealth has its own), amend of an FX transfer in the app, net worth conversion (TKT-20, done), the `FX_SOURCE_URL` setting | M |
| TKT-20 | Wealth | 19 | assets CRUD, lots, wealth summary, PnL, debts, demo limit (BR-41). Backend done (PR #30) (migration 00010, `internal/wealth`, `GET/POST /assets`, `PATCH /assets/{id}`, `POST /assets/{id}/archive`, `GET /wealth/summary` with the FX stamp, D-80). Not here: the mobile half (the Wealth screens still use in-memory data; wire them to these endpoints, lots as shares / 100 in the UI, the IDR/USD display toggle, the "rate as of" label), net worth on Home, a 100-asset limit message in the app | M |
| TKT-21 | Member cards | 03 | encrypted storage, wallet UI, code rendering, offline cache, brightness, demo limit (BR-41). Backend and contract done (D-83): `GET/POST /cards`, `PATCH/DELETE /cards/{id}`, `CARD_ENC_KEY`, BR-40, limit 50 or 25. Mobile (D-84, PR #34): API-backed screens, local code rendering for CODE128, EAN13 and CODE39, Android offline copy, brightness. Waiting for the owner: QR drawing (ADR-0024) and the PWA offline copy (ADR-0025) | L |
| TKT-22 | PWA polish | 21 | manifest, icons, service worker update prompt, phone frame on wide screens, capability layer, iOS Safari pass. Partly done (branch `tkt-22-pwa-polish`): manifest and index.html (name, description, Amethyst colours, `lang`, `id`, `scope`, categories, `apple-mobile-web-app-capable`), the phone frame at app level above 600 px, the capability layer (exists since TKT-21). The update prompt is built without a service worker (ADR-0027: Flutter 3.41 generates none; `boot.js` compares `version.json`, `_headers` never caches the page). Not done: icons wait for the owner's logo, and the iOS Safari pass needs a device | M |
| TKT-23 | ~~App lock and notifications~~ cut (D-66) | - | - | - |
| TKT-24 | Hardening | 13, 19 | rate limits, headers, CORS, CSP, log hygiene, daily reconciliation job, depguard rules, gitleaks, govulncheck. Done (D-87): auth 10 per minute per IP and 120 per minute per user (`RATE_LIMITS`), IPv6 per /64, security headers and no-store on bearer routes, localhost CORS in local, `apps/mobile/web/_headers` CSP, log hygiene tests, daily `reconcile` job and `POST /admin/reconcile`, two more depguard rules, `security.yml`, module bumps for govulncheck., and the OTP, refresh token and audit log cleanup jobs of 8.6. Not here: a shared limiter for more than one API instance | M |
| TKT-02D | Deploy pipeline (D-54) | 02 | domain bought; host chosen (homelab or VPS); tunnel live; staging and production compose projects; pull-based deployer with health-check rollback; main → staging and tag → production promotion; PWA on Pages (both branches); staging APK artifact and STAGING banner; backup job running with a restore drill | L |
| TKT-25 | Release pipeline and beta | 02D, 22, 24 | signed APK on tag, checksum, install guides, restore drill, beta invitations | S |
| TKT-26 | Marketing site | 25 | separate spec; Astro site live | L |
| TKT-27 | README, docs and demo video | 25 | README with architecture, screenshots, links; docs synced; 2-minute video | M |
| TKT-28 | QA manual | 25 | plan, cases in Qase, exploratory sessions, bug reports, fixes | L |
| TKT-29 | QA automation | 28 | Newman, Playwright, Maestro suites in CI, reports on Pages | L |
| TKT-30 | Public release and retro | 26, 27, 29 | v1.0.0 tag, announcement links, retro notes, scorecard SC-1 to SC-8 | S |
| TKT-31 | Demo sample data | 07, 11, 16 | sample or empty choice, seeded through the ledger. Done (D-93): `POST /onboarding/sample` (demo users only, `Idempotency-Key`, no body) seeds five accounts, six Budgets, the allocations, one income and four expenses in one transaction; the start screen calls it and Home then reads the server. No bills (D-93) | M |
| TKT-32 | Quick text entry | 10 | on-device parser (BR-47) with table tests, quick line on Add | L |
| TKT-33 | CSV export | 13 | export endpoint and Settings action | S |
| TKT-34 | Product tour | 07 | three-step tour on the user's own data, replay from Settings, demo sheet before a demo starts (FR-ONB-15, FR-ONB-16); account period figures in the detail header (ADR-0018 R5) are scoped here or in a later ticket | M |

Frontier at start: TKT-00. After TKT-03: 04, 05, 06, 08 and 21 can run in any order.

### 16.4 Definition of Ready and Done

**Ready:** linked US and FR ids; acceptance criteria; screen ids; contract entries drafted in openapi.yaml; test case ids listed; blockers closed.

**Done:** OpenAPI updated and generated code committed; all linked tests pass in CI; coverage gate met; semantics identifiers on every new interactive widget; ID and EN strings added; accessibility checked (large text, screen reader labels); reviewed with a fresh-context reviewer (AI) and by the owner line by line for ledger, locking, idempotency, migrations and budget math; deployed and demonstrated on Android and PWA (until TKT-02D: demonstrated locally in iOS Simulator Safari against `make stack-up`, and the APK built in CI; D-54); ADR written for any new decision.

### 16.5 Risk register

| ID | Risk | Likelihood | Impact | Mitigation |
| --- | --- | --- | --- | --- |
| R-01 | Scope larger than 20 h per week allows | High | High | fixed dates, cut list, monthly check |
| R-02 | Homelab outage (power, internet) | Medium | Medium | uptime monitor, backups to R2, VPS move runbook |
| R-03 | Data loss | Low | Critical | nightly encrypted backups, restore drill each milestone from M3 |
| R-04 | Ledger concurrency or rounding bug | Low | Critical | locks, constraints, concurrency and property tests, reconciliation |
| R-05 | Flutter web performance or text input issues on iOS Safari | Medium | Medium | test on real iPhones from M1; CanvasKit vs skwasm check; keep screens light |
| R-06 | PWA limits disappoint iPhone friends (no notifications, no brightness) | Medium | Low | capability matrix communicated in install guide; TestFlight later if budget appears |
| R-07 | Frankfurter unavailable | Low | Low | keep last rate, stale flag, optional second source later |
| R-08 | Google OAuth verification friction | Medium | Low | basic scopes only (openid, email, profile); test users during beta |
| R-09 | Owner cannot explain AI-written code | Medium | High | owner writes or reviews core packages line by line; decision diary per ticket |
| R-10 | Contract drift between API and app | Medium | High | generated code both ends, CI diff, oasdiff |
| R-11 | Timezone and period bugs | Medium | Medium | pure functions with exhaustive unit tests (TC-API-026 to 028) |
| R-12 | Retrofitting test ids late | Low (mitigated) | Medium | semantics identifiers required from M1 |

### 16.6 Cut list

**Already cut from v1.0 (D-66):** k6 load test, app lock (FR-SEC-01), local notifications (FR-REC-05), streaks (FR-BUD-06), calendar (FR-RPT-04), Activity beyond cashflow and history (FR-RPT-03), wealth donut.

**If still late, drop in this order:** quick text entry (FR-TXN-11), offline draft (FR-TXN-13), CSV export (FR-SYS-08).

**Never cut:** journal and postings with invariants, transfers with idempotency, concurrency and property tests, atomic onboarding, demo workspace, multi-currency with FX, PWA and APK distribution, backups.
