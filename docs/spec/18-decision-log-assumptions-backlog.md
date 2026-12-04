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
| D-51 | Design system paused (2026-12-03): first drafts looked generic; architecture (TKT-01, TKT-02) goes first with unstyled default widgets; design resumes when the owner brings visual references, before the first UI-heavy ticket (TKT-07 onboarding at the latest). Font choice (Plus Jakarta Sans) stays decided. **Pause lifted 2026-12-05 by D-55 (ADR-0014).** | post-R8 | TKT-00 design before TKT-01 |
| D-52 | Migrations are incremental per ticket (TKT-02 creates only what the walking skeleton needs; later tickets add their tables) instead of one big initial migration; spec 8.3 remains the target schema | post-R8 | single 00001_init |
| D-53 | Local device testing uses the iOS Simulator (Safari, PWA) and Chrome; no Android emulator on the owner's Mac. The Android APK is still shipped and is tested only by the CI Android emulator jobs (14.2, 15.3) | owner, 2026-12-03 | — |
| D-54 | Hosting work is deferred to TKT-02D, scheduled in M6 before the beta: domain, homelab or VPS, Cloudflare Tunnel, Pages, R2 backups, pull-based deployer, staging and production. The host choice (homelab per ADR-0009, or a VPS) is reopened there. TKT-02 delivers only what runs locally and in CI: the api image, a production-like compose stack, an image smoke test and an APK build check  (ADR-0012) | owner, 2026-12-03 | A-11 |
| D-55 | Design system resumes (2026-12-05) as document and gallery work on branch `tkt-00-design-system`, parallel to TKT-03; screens stay unstyled until the owner approves tokens. Order: references, direction, tokens (`docs/design/tokens.json`), components, mockups as a developer-only Flutter gallery with golden tests. Accent: owner collects references, Claude proposes at most two directions (ADR-0014) | owner, 2026-12-05 | pause until TKT-07; Figma or HTML mockups |
| D-56 | Home opens with the Free Funds banner as its single hero number (three states with text); net worth becomes a compact row with a hide-balance toggle (12.2) | owner, 2026-12-05 | net worth card first |
| D-57 | Saving a transaction returns with a "Batalkan" SnackBar (about 5 s) that posts a reversal; ResultView only for FX transfers, settling and failures (12.2) | owner, 2026-12-05 | result screen after every save |
| D-58 | No Liquid Glass or blur materials in v1.0; solid surfaces (12.1) | owner, 2026-12-05 | Liquid Glass via third-party packages |
| D-59 | Design direction: Tinta Indigo, primary `#181A8A` (dark mode `#B8BAFF`), neutrals tinted indigo, money states per `docs/design/DESIGN.md` | owner, 2026-12-05 | OVO-like purple `#4E2A9A` |
| D-60 | Palette replaced by five colors from the owner's reference: ink `#0A0B12`, paper `#F6F6F6`/white, indigo `#3020F2`, yellow `#FAFF01` (accent, only on indigo or ink), lavender `#F2EAFF`. Red and green kept as tokens but shown as little as possible; no gradient until the owner brings a reference. Supersedes D-59's color | owner, 2026-12-05 | Tinta Indigo `#181A8A` |
| D-61 | Bottom navigation is a floating dark pill with four labeled tabs, the active tab a yellow pill; Add is an indigo circle beside it. Home follows the reference layout: greeting pill, period chip, indigo Dana Bebas card, two lavender stat tiles, white list groups | owner, 2026-12-05 | flat tab bar |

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

None blocking. To settle in TKT-02D (D-54): exact domain availability (`simpul.my.id`) and the host (homelab hardware and disk encryption, or a VPS). To settle before TKT-07: approved tokens and components (direction decided, D-59).

### 18.4 Backlog after v1.0

Challenges; automatic crypto (CoinGecko) and stock prices; trade and price history; debt and paylater accounts in the ledger; Web Push for iOS PWA; TestFlight and Sign in with Apple; desktop layout; bank connections; YNAB import; camera card scan; AI text and receipt entry; next-cycle budget drafts; physical cash envelopes; Android home-screen widget and app shortcut for quick entry (D-55).

### 18.5 Next steps

1. ~~Check the assumptions in 18.2~~ done in R8.
2. TKT-00: ~~split this pack into `docs/spec/`~~ and ~~write ADRs 0001 to 0011~~ (done 2026-12-03); remaining: design system in `docs/design/` (resumed 2026-12-05, D-55).
3. ~~Buy the domain and confirm homelab access~~ moved to TKT-02D (D-54, ADR-0012).
4. Break tickets into a tracker (GitHub Issues) and start TKT-01.
