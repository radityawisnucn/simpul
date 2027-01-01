<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 2. Requirements

### 2.1 Functional requirements

**AUTH (authentication and account)**

| ID | Requirement | Pri | Surf |
| --- | --- | --- | --- |
| FR-AUTH-01 | Register with email, display name and password. Email unique case-insensitively, trimmed and lower-cased. Password at least 10 characters and not in a common-password list. Returns a session. | M | B A P |
| FR-AUTH-02 | Log in with email and password. Failure message is generic (no user enumeration). | M | B A P |
| FR-AUTH-03 | Sign in with Google. The backend verifies the Google ID token (audience = our client IDs). Unknown verified email creates a user; a known email with email_verified = true links google_sub to the existing user automatically. Linking to an account that has a password clears that password and revokes its sessions (pre-account-takeover guard; the owner can set a new password). | M | B A P |
| FR-AUTH-04 | Access token lives 15 minutes. Refresh token lives 30 days and rotates on every use. Reuse of a rotated token revokes the whole token family. | M | B |
| FR-AUTH-05 | Logout revokes the current refresh token family. | M | B A P |
| FR-AUTH-06 | Forgot password: request a 6-digit OTP sent by email (valid 10 minutes, at most 5 attempts, at most 3 requests per hour per email). Reset with OTP and new password revokes all token families. The request endpoint always answers 202 for a well-formed email. | M | B A P |
| FR-AUTH-07 | Delete account: requires password (or a fresh Google sign-in for Google-only users) and hard-deletes the user and all owned data in one transaction. | M | B A P |
| FR-AUTH-08 | GET /auth/me returns id, displayName, email, role, locale, baseCurrency, timezone, incomeFrequency, incomeAnchor, ratio, isOnboarded, isDemo, hasPassword, hasGoogle, demoExpiresAt (null unless demo). | M | B |
| FR-AUTH-09 | Demo start ("Try without an account") creates an isolated demo user (role DEMO, expires in 24 h, 30 days once its user has set it up), not onboarded. Registering, logging in or Google from a demo takes its data along (`demoToken`, BR-42, ADR-0072). Rate limited. | M | B A P |
| FR-AUTH-10 | Change password (users with a password) and set a password (Google-only users). | S | B A P |
| FR-AUTH-11 | Spaces (ADR-0030): list and add separate sets of money under one login, at most five, and switch between them. A new Space runs onboarding. Not for demo users. | S | B A P |

**ONB (onboarding)**

| ID | Requirement | Pri | Surf |
| --- | --- | --- | --- |
| FR-ONB-01 | GET /onboarding/catalog returns: institution catalog, envelope presets, recurring presets, asset classes, supported currencies. | M | B |
| FR-ONB-02 | Language (auto-detected id or en) and timezone (IANA, from the device). The base currency (IDR or USD) is the currency of the Wallets; only with Wallets in both does the Wallets step ask which one Budgets use (ADR-0061). | M | A P |
| FR-ONB-03 | Asked before Budgets, and only when Budgets are set up; otherwise monthly on the 25th until changed (ADR-0069): income frequency (DAILY, WEEKLY, BIWEEKLY, MONTHLY) and the date of the next or last payday (income anchor). DAILY needs no anchor. | M | A P |
| FR-ONB-04 | Step 3: add Wallets (ADR-0018, ADR-0020). Each has a type (Bank, E-wallet, Cash), an institution picked from card art or monograms, a name, an opening balance and a card design; a preview card follows the input and several Wallets can be added in a row. At least one Wallet is required. Assets are not part of onboarding (ADR-0018 R3). | M | A P |
| FR-ONB-05 | Currency and the budgeted flag of each Wallet are pre-filled from the catalog and can be changed (for example Bybit: USD, tracking). A tracking Wallet skips budgets (step 5). | M | A P |
| FR-ONB-06 | Step 4 (optional, skippable): split a Wallet's opening balance into Pockets (ADR-0020). A Pocket takes currency and budgeted flag from its Wallet; Pocket balances add up to the Wallet balance. The first Pocket holds what the others leave, worked out by itself (ADR-0073). | M | A P |
| FR-ONB-07 | Step 5: say what the money in each Pocket (or Wallet without Pockets) is for. Pick Budget presets or create custom ones; each Budget is a Spending limit (end of day, week or month), a Bill (day of the month, BR-36 clamps short months) or a Saving (target date), stored as in ADR-0018. Limit, target and kind belong to the Budget and are asked once; a second Pocket using the same Budget only asks for the amount taken from it (R1). The wizard does not allow allocating more than what a Pocket holds (R2); the rest stays in Free Funds. The monthly choice reads "Until payday" when income is monthly and "Monthly" otherwise (BR-23). Each Budget takes an icon (ADR-0037). The presets are the EXPENSE categories as tiles, and a part of one can be picked for its name and icon (ADR-0073). | M | A P |
| FR-ONB-08 | Review shows the tree Total aset > Wallet > Pocket > Budget; confirming calls POST /onboarding/complete and ends on a done screen. Add another Wallet loops back to step 3. | M | A P |
| FR-ONB-09 | POST /onboarding/complete runs everything in one database transaction: profile update, Wallets and Pockets, opening-balance journals, Budgets (with limit, target and date), allocation journals, recurring items for Bills, is_onboarded = true. `assets` is sent empty. All or nothing. Requires Idempotency-Key. | M | B |
| FR-ONB-10 | A second call returns 409 ONBOARDING_ALREADY_COMPLETED and changes nothing. | M | B |
| FR-ONB-11 | Route guard on the server (403 ONBOARDING_REQUIRED on every domain endpoint) and on the client. | M | B A P |
| FR-ONB-12 | The wizard draft survives app backgrounding, signing in and an expired session. It lives in memory, so a PWA reload loses it (ADR-0034). | S | A P |
| FR-ONB-13 | Limits: 1 to 40 accounts (Pockets count, D-69), 0 to 30 envelopes, opening balance 0 to 999,999,999,999 minor units. | M | B A P |
| FR-ONB-14 | "Try without an account" opens Home on sample data at once, in a Space of its own (ADR-0072). Sample data is five months of a lived-in account (ADR-0038): journals with categories, Budgets, targets, bills, investments and member cards. Somebody signed in gets the same data in a Space of its own, which can be removed (ADR-0061). It is created through the ledger in one transaction, marks the user onboarded and opens Home. Requires Idempotency-Key. | M | B A P |
| FR-ONB-15 | Product tour of three steps on the user's own data after onboarding, or after a demo user takes sample data: record an expense, Budgets and their deadlines, Bills and "Paid". Every step can be skipped, the tour can be replayed from Settings, it never creates a journal by itself, and a step with nothing to show is left out (ADR-0018 R4). A fourth step about savings targets follows the Budgets step for a user who has a target (D-91). Whether it was seen is stored on the device only. | S | A P |
| FR-ONB-16 | Sample data tried without an account says, as it opens, that it is deleted after 24 hours; where setup is kept without an account, a line says that it stays 30 days and comes along to an account (FR-AUTH-09, BR-42, ADR-0072). | S | A P |
| FR-ONB-18 | Get started opens setup without an account. The draft stays in memory; after the review the user creates an account, logs in or goes on without one, and only then is it sent (ADR-0034). An account that is already set up opens as it is and the draft is dropped. | M | A P |
| FR-ONB-17 | Welcome shows five slides (the knot, all money in one place, Budgets and Dana Bebas, recording in three steps (amount, Wallet, Budget), a tracker not a bank) above a fixed panel: Get started, Try without an account, "Already have an account? Log in". A language switch sits above the slides (ADR-0034). The knot ends as the logo alone and the cards slide shows bank cards (ADR-0037). Each drawing plays once; reduce motion shows end states (ADR-0023). | S | A P |
| FR-ONB-19 | Setup starts by asking what to set up: Wallets (always), Budgets, Goals, Bills, Assets, Member cards. The steps follow in that order, only those picked, and each after Wallets can be skipped (ADR-0069). | M | A P |
| FR-ONB-20 | Goals go with POST /onboarding/complete as SAVINGS envelopes with a target. Bills (monthly, no envelope), assets and member cards are sent right after it through their own endpoints; a failure keeps the setup, is counted on the done screen and can be tried again without sending twice (ADR-0069). | M | A P |

**ACC (accounts)**

| ID | Requirement | Pri | Surf |
| --- | --- | --- | --- |
| FR-ACC-01 | Create account: name 1 to 40 chars, type BANK, EWALLET or CASH, institution (catalog code or custom name), currency (IDR or USD), budgeted flag, color, opening balance. A budgeted account must be in the user's base currency. | M | B A P |
| FR-ACC-02 | List accounts grouped by institution with group subtotals and a grand total in base currency (tracking accounts converted at the reference rate). | M | B A P |
| FR-ACC-03 | Account detail: balance, envelope cells (budgeted accounts), journal history with running balance. | M | B A P |
| FR-ACC-04 | Update name, color, institution, sort order. Type and currency are immutable. | S | B A P |
| FR-ACC-05 | Toggle budgeted on or off only when the account balance is zero. | S | B A P |
| FR-ACC-06 | Adjust balance: the user types the real balance; the system posts an ADJUSTMENT journal for the difference to the account's Free Funds cell. | M | B A P |
| FR-ACC-07 | Archive only when every cell of the account is zero. Archived accounts accept no new postings and are hidden by default. Archiving a Wallet archives its Pockets in the same transaction. | M | B A P |
| FR-ACC-08 | Pocket (ADR-0020, D-69): a Wallet may have Pockets, one level deep. A Pocket has a name and a color; type, institution, currency and the budgeted flag are the Wallet's. A Wallet with active Pockets holds no money of its own (its balance is the sum of its active Pockets); archived Pockets do not count. Creating a new Pocket of a Wallet that holds money moves that money, balance and every non-zero cell, into the new Pocket in one journal (TKT-10). | M | B A P |
| FR-ACC-09 | Pick the card design or the colour of a Wallet (ADR-0029). | S | B A P |

**ENV (envelopes)**

| ID | Requirement | Pri | Surf |
| --- | --- | --- | --- |
| FR-ENV-01 | Each user has one system envelope Free Funds ("Dana Bebas") created at registration. It cannot be renamed, archived or given a limit. | M | B |
| FR-ENV-02 | Create envelope: name 1 to 40 chars (unique case-insensitively among active envelopes), icon, color, kind NEEDS, WANTS or SAVINGS, default category, optional budget limit with period NONE, DAILY, WEEKLY or MONTHLY, optional target amount and target date (SAVINGS only). Its category can be a part of another and gives a new Budget its name and icon (ADR-0073). | M | B A P |
| FR-ENV-03 | List envelopes with total balance (sum of cells in budgeted accounts), spent in the current period, limit progress, target progress, overspent flag. | M | B A P |
| FR-ENV-04 | Envelope detail: total, cells per account, period spending, required contribution per period (SAVINGS with target date), history. | M | B A P |
| FR-ENV-05 | Update name, icon, color, kind, limit, period, target, target date, default category. | S | B A P |
| FR-ENV-06 | Archive only when every cell of the envelope is zero. | M | B A P |
| FR-ENV-07 | Reorder envelopes. | C | B A P |
| FR-ENV-08 | Split a savings goal into named parts that fill in order (BR-53), share the goal as a picture, and create one from a typed or spoken line (ADR-0041). | S | B A P |

**TXN (journals: income, expense, corrections)**

| ID | Requirement | Pri | Surf |
| --- | --- | --- | --- |
| FR-TXN-01 | Record INCOME: account, amount above 0, optional category (INCOME type), occurredAt, note up to 140 chars. Money lands in the account's Free Funds cell (or the account itself for tracking accounts). | M | B A P |
| FR-TXN-02 | Record EXPENSE: account, amount above 0, optional envelope (default Free Funds), category (default from envelope), occurredAt, note. Rejected with 409 INSUFFICIENT_FUNDS if the account balance would go below zero. A cell may go negative (overspent); the response carries a warning flag. | M | B A P |
| FR-TXN-03 | occurredAt between now minus 5 years and now plus 5 minutes. Backdating is allowed. | M | B |
| FR-TXN-04 | List journals with filters (account, envelope, category, type, date range, text in the note, Wallet, Pocket, Budget or category (ADR-0048)) and cursor pagination (default 20, max 100), newest first (order in BR-45). | M | B A P |
| FR-TXN-05 | Edit note and category only (in place). In the app the transaction is one sheet that unlocks in place; note and category alone are this edit, anything else is FR-TXN-07 (ADR-0050). | S | B A P |
| FR-TXN-06 | Reverse a whole journal: creates a REVERSAL journal that mirrors every posting, sets reversed_at on the original. Once only; a reversal cannot be reversed; OPENING_BALANCE cannot be reversed; rejected if any account would go below zero. | M | B A P |
| FR-TXN-07 | Amend ("Ubah"): reverse plus create a corrected journal in one database transaction. History shows the pair folded as "changed from X". | M | B A P |
| FR-TXN-08 | Journal detail shows all postings, category, note, reversal links. | M | A P |
| FR-TXN-09 | Every journal-creating request requires an Idempotency-Key. | M | B A P |
| FR-TXN-10 | Create accepts optional source; v1.0 accepts only MANUAL (SYSTEM is used internally). AI_TEXT and AI_RECEIPT are reserved and rejected. | C | B |
| FR-TXN-11 | Quick text entry: one line ("kopi 25k gopay kemarin") is parsed on the device (BR-47) and fills the Add form as it is typed or said; nothing is saved until the user saves. | S | A P |
| FR-TXN-12 | The amount keypad supports + − × ÷ and a 000 key; the saved amount is the evaluated result. Every amount in a form is typed on the same pad (ADR-0073). | S | A P |
| FR-TXN-13 | Offline, the Add form can be kept as a draft on the device. A draft is sent only when the user saves it online, with one Idempotency-Key per draft. Drafts are deleted on logout. | S | A P |
| FR-TXN-14 | Voice entry (ADR-0031): the platform's recogniser fills the quick text line (FR-TXN-11). Hidden where the platform has none. | S | A P |

**TRF (transfers and allocation)**

| ID | Requirement | Pri | Surf |
| --- | --- | --- | --- |
| FR-TRF-01 | Envelope transfer inside one budgeted account: from envelope, to envelope, amount. Account balance unchanged. | M | B A P |
| FR-TRF-02 | Account transfer between two accounts of the same currency: from account and envelope, to account and envelope (default: the same envelope on both sides; tracking side has no envelope). | M | B A P |
| FR-TRF-03 | FX transfer between accounts of different currencies: two amounts (out and in), the form pre-fills the "in" amount from the reference rate; implied rate stored on the journal; warning (not blocking) when the implied rate differs from the reference by more than 5%. | M | B A P |
| FR-TRF-04 | Rejects same account and same envelope, archived account or envelope, foreign ownership (404), insufficient account balance (409). | M | B |
| FR-TRF-05 | Locks all involved account rows in ascending id order. | M | B |
| FR-TRF-06 | Allocate income ("Bagikan Pemasukan"): move money from one account's Free Funds into several envelope cells of the same account in one journal. | M | B A P |
| FR-TRF-07 | "Repeat last allocation" pre-fills the form with the previous allocation of the same account. | S | B A P |
| FR-TRF-08 | "Fill shortfalls" pre-fills each envelope with the amount missing to reach its period limit or required SAVINGS contribution. | C | B A P |
| FR-TRF-09 | Overspent cell helper: suggests covering from Free Funds of the same account, else from another positive cell of the same account. | S | A P |

**BUD (budget periods)**

| ID | Requirement | Pri | Surf |
| --- | --- | --- | --- |
| FR-BUD-01 | GET /budget/current returns the current income period (start, end), per envelope: limit, period window, spent, remaining, overspent cells, plus Free Funds total and end-of-period projection. | M | B |
| FR-BUD-02 | Periods are computed from (frequency, anchor, timezone, today); nothing is stored and no reset job exists. | M | B |
| FR-BUD-03 | End-of-period projection: "expected money left until payday" (BR-31). | S | B A P |
| FR-BUD-04 | SAVINGS envelope with target date shows the required contribution per income period (BR-29). | S | B A P |
| FR-BUD-05 | Ratio card: spending on NEEDS and WANTS and money set aside in SAVINGS this period (BR-39), as shares against the user's target ratio (default 50/30/20, editable in steps of 5, total 100). Can be hidden. | C | B A P |
| FR-BUD-06 | ~~Streaks~~ over budget periods (BR-38), cut from v1.0 (D-66). The recording streak is FR-RPT-06. | - | - |
| FR-BUD-07 | GET /budget/current returns safe to spend per day (BR-46). Limit bars mark the elapsed share of the window. | M | B A P |

**RPT (activity and reports)** — reports are in base currency; foreign-currency income and expense are converted at the reference rate of their local date (BR-35).

| ID | Requirement | Pri | Surf |
| --- | --- | --- | --- |
| FR-RPT-01 | GET /reports/summary: net worth (cash + assets − debts) in a display currency, period inflow, period outflow, Free Funds total. | M | B A P |
| FR-RPT-02 | GET /reports/cashflow: series by day, week or month with inflow, outflow, net. | M | B A P |
| FR-RPT-03 | ~~Spending by envelope and by category reports~~ Cut from v1.0 (D-66); the category half is back as FR-RPT-05. | - | - |
| FR-RPT-04 | ~~Calendar report~~ Cut from v1.0 (D-66). | - | - |
| FR-RPT-05 | GET /reports/categories: spending per category (BR-49), shown as a donut on Activity. | S | B A P |
| FR-RPT-06 | GET /reports/streak and a Streak sheet (ADR-0060): small with the count, the longest run and this week; pulled up also the month and the milestones 7, 30, 100 and 365 (BR-50). The flame's size and colour follow the run: from day 1, 7, 30 and 100 (ADR-0055). The flame is Simpul's knot on fire; reaching a level is played once with movement, vibration and sound (ADR-0058). | S | B A P |
| FR-RPT-07 | Overview page: one screen of tiles from the existing reports, each opening its page (ADR-0032). | S | A P |
| FR-RPT-08 | Home's spending and income follow a span of days picked from shortcuts or a calendar, at most a year, and the currency picked on the toggle (ADR-0039). | S | A P |
| FR-RPT-09 | Categories and cashflow for one account with its Pockets; Activity draws the chart of the account picked (ADR-0042). | S | B A P |
| FR-RPT-10 | Home tiles: up to four, picked by the user and kept on the device; the transactions below follow the period picked (ADR-0042). | S | A P |
| FR-RPT-11 | A part of the spending chart opens its transactions by day, for the account the chart is on, with the figure of the chart; `GET /journals` takes `spentOn` (BR-49, ADR-0043). | S | B A P |
| FR-RPT-12 | Activity can be narrowed to a period (this month, 7, 14 or 30 days, 3 months, picked dates): chart, spending, income, list and search alike (ADR-0049). | S | A P |

**FX (exchange rates)**

| ID | Requirement | Pri | Surf |
| --- | --- | --- | --- |
| FR-FX-01 | A background job updates USD to IDR from Frankfurter (ECB reference rates) automatically every day at 00:30 Asia/Jakarta (after the ECB publication), retrying hourly up to 6 times when the call fails. It stores one row per rate date with source. Days without an ECB publication (weekends, ECB holidays) keep the last rate. On first start it backfills 5 years of daily history from the Frankfurter time-series endpoint so backdated journals can be converted (BR-35). | M | B |
| FR-FX-02 | GET /fx/latest returns the latest rate, rate date, source, fetched at. | M | B A P |
| FR-FX-03 | When the latest rate is older than 4 days, responses carry stale = true and the UI shows "rate as of <date>". On Home this shows without a tap; a current rate is told only by a tap on the total while the other currency is on (ADR-0050). | M | B A P |
| FR-FX-04 | Home, Wallet and assets have one IDR/USD display toggle stored per device; switching it moves nothing on Home (ADR-0050). Display only; ledger amounts never change. | M | A P |

**WLT (wealth)**

| ID | Requirement | Pri | Surf |
| --- | --- | --- | --- |
| FR-WLT-01 | Create, update, archive assets: class STOCK, CRYPTO, MUTUAL_FUND, GOLD, DEPOSIT, DEBT; name; optional symbol; quantity; average buy price (optional); current unit price; quote currency IDR or USD; deposit maturity date and interest rate (info only); note. The type, symbol and currency follow from the name until they are chosen by hand (ADR-0073). A recognised name goes over a type chosen before it (ADR-0074). | M | B A P |
| FR-WLT-02 | IDX stocks (IDR) are entered in lots and stored in shares (1 lot = 100 shares); a stock in USD is counted in shares. | M | A P |
| FR-WLT-03 | Wealth overview: total investments, debts, net worth, unrealized PnL per asset and total, in the display currency. | M | B A P |
| FR-WLT-04 | Asset list grouped by class. | M | A P |
| FR-WLT-05 | DEBT class subtracts from net worth. | C | B A P |
| FR-WLT-06 | A coin the server knows, or gold, can follow the market price; every other price is entered by hand (ADR-0073). The asset shows "price updated <date>". | M | B A P |
| FR-WLT-07 | Swap units of one holding for another (BR-51) from the asset, its class or Wallet; the sheet works like a transfer and proposes what arrives at today's prices (ADR-0039). | S | B A P |
| FR-WLT-08 | Wallet and Home's net worth can leave kinds out (bank, e-wallet, cash, each asset class); the choice is kept on the device (ADR-0039). | S | A P |
| FR-WLT-09 | Sell units of a holding into a Wallet or Pocket (BR-52): the app proposes the market value, the user enters what was received (ADR-0040). | S | B A P |

**REC (bills and recurring)**

| ID | Requirement | Pri | Surf |
| --- | --- | --- | --- |
| FR-REC-01 | Create, update, pause, resume, delete recurring items: kind EXPENSE or INCOME, name, amount, account (currency follows the account), envelope (EXPENSE on budgeted accounts), category, cycle WEEKLY, BIWEEKLY, MONTHLY, QUARTERLY, YEARLY, anchor date, note. | M | B A P |
| FR-REC-02 | List with next due date, countdown, monthly-equivalent total in base currency (active EXPENSE items only; items in another currency are listed but left out of the total until exchange rates exist, D-86). | M | B A P |
| FR-REC-03 | Settle: "Mark as paid" (EXPENSE) or "Mark as received" (INCOME) creates the journal with an editable amount and date, then advances next due date by one cycle. Requires Idempotency-Key. "Mark as received" opens Allocate income. When the amount differs from the item's, a switch (off) also makes it the item's amount from the next due date on (D-122). | M | B A P |
| FR-REC-04 | Home shows items due within 7 days and overdue items. | M | A P |
| FR-REC-05 | ~~Android local bill notifications~~ Cut from v1.0 (D-66). | - | - |
| FR-REC-06 | Bills are one page: what is left, a calendar with a mark per bill on its due day (or the twelve months of a year), and a list or a stack of cards; a tap on a day or a drag over days shows only what falls on them, and only a row or card opens the detail; a paid bill says when it was paid; each bill has the mark of its service, an icon for the thing, or its letter (ADR-0052); detail and form are sheets; found from Home, the + menu, Overview and More; the form opens at full height with the due date last (ADR-0053), offers every Budget and can add one (ADR-0043, ADR-0046, ADR-0050, ADR-0051). | S | A P |
| FR-REC-07 | The name of a new bill suggests its category, cycle, kind and Budget; the Bills page offers expenses that come back like a bill and are not in the list (ADR-0073). It also shows a bill whose last payment differs, with the choice to take the new amount over (ADR-0074). | S | A P |

**CRD (member cards)**

| ID | Requirement | Pri | Surf |
| --- | --- | --- | --- |
| FR-CRD-01 | Create card: name, cardNumber up to 64 chars, codeFormat QR, CODE128, EAN13, CODE39, color, note. Validated per BR-40. | M | B A P |
| FR-CRD-02 | The app renders the code locally from the stored number and caches cards for offline viewing (secure storage on Android, an encrypted IndexedDB blob with a non-extractable key on the PWA, available while the app is open; ADR-0025). | M | A P |
| FR-CRD-03 | Delete card (soft delete). | M | B A P |
| FR-CRD-04 | The back of an open card and the full-screen page show a large code; while one is in sight Android raises screen brightness to maximum and restores it after; PWA shows a hint to raise brightness (ADR-0078). | S | A P |
| FR-CRD-05 | Favorite flag and manual sort; favorites first. | S | B A P |
| FR-CRD-06 | Card number encrypted at rest (AES-256-GCM, key from environment); last 4 stored for lists; plaintext returned only to the owner. | M | B |
| FR-CRD-08 | A card has a category; the cards on Wallet are one stack or grouped by it (ADR-0045). | S | B A P |
| FR-CRD-07 | Member cards have their own view on Wallet. A card opens where it lies, turns over to its code, and can fill the screen; the number is copied beside it (ADR-0078). Under it are the last expenses whose note names the shop; a card held for a moment moves within its stack (ADR-0079). | S | A P |

**SEC (app security)**

| ID | Requirement | Pri | Surf |
| --- | --- | --- | --- |
| FR-SEC-01 | ~~App lock (PIN, biometric)~~ Cut from v1.0 (D-66). | - | - |
| FR-SEC-02 | Permanent small notice "Personal finance tracker. Not a bank. No real money moves." on Settings; Welcome says it on its fifth slide (ADR-0034). | M | A P |
| FR-SEC-03 | Hide amounts: a switch on Home and in Settings, kept on the device, shows every held amount as `Rp ••••`; what the user is typing stays readable (ADR-0047). | S | A P |

**SYS (system)**

| ID | Requirement | Pri | Surf |
| --- | --- | --- | --- |
| FR-SYS-01 | /health/live and /health/ready (database reachable, migrations applied). | M | B |
| FR-SYS-02 | OpenAPI 3.0 document and Swagger UI served by the backend. | M | B |
| FR-SYS-03 | Rate limits: auth 10 per minute per IP, OTP request 3 per hour per email, demo 10 per hour per IP, other endpoints 120 per minute per user. "Auth" means `POST` on register, login, google, password/forgot and password/reset; refresh, logout, change-password and health are not counted there. An IPv6 client is counted per /64. A refused call answers 429 `RATE_LIMITED` with `Retry-After`. | M | B |
| FR-SYS-04 | Hourly job deletes expired demo users and all their data. | M | B |
| FR-SYS-05 | X-Request-Id accepted or generated, echoed in responses, logs and error bodies; a client value longer than 64 characters is replaced by a generated id. | M | B |
| FR-SYS-06 | Daily reconciliation job and POST /admin/reconcile (ADMIN) run INV-1 and INV-2 checks; any drift is logged at error level (one record per broken invariant, with the ids). The endpoint answers 200 with `ok` and `violations`, also when there is drift. | M | B |
| FR-SYS-07 | Deterministic seed for tests. | M | B |
| FR-SYS-08 | Export the user's journals and postings as CSV (UTF-8). Text cells starting with = + - @ or a tab are escaped against spreadsheet formula injection. | S | B A P |
| FR-SYS-09 | A switch in Settings turns the app's own sounds off. On by default, kept on the device; a phone on silent stays silent (ADR-0058). | S | A P |

### 2.2 Non-functional requirements

| ID | Requirement |
| --- | --- |
| NFR-PERF-01 | API p95 under 300 ms for reads and under 500 ms for writes at 20 concurrent users on the production host. |
| NFR-PERF-02 | Android cold start to interactive under 2 s on a mid-range phone; lists scroll at 60 fps. |
| NFR-PERF-03 | PWA first load under 5 s on a good 4G connection; repeat loads under 2 s as conditional requests (no service worker, ADR-0027; measure on staging). |
| NFR-AVAIL-01 | The backend is always on (no sleeping tier). Target 99% monthly uptime, measured by an external monitor. If the server does not answer within 3 s, the app shows the "server unreachable" state with Retry. |
| NFR-SEC-01 | OWASP ASVS level 1. Argon2id password hashing. TLS only (Cloudflare edge). Secrets only in environment. |
| NFR-SEC-02 | Every query is scoped by the authenticated user id; cross-user access returns 404. |
| NFR-A11Y-01 | Touch targets at least 44 by 44; text scales with system font size up to 200% without clipping; color is never the only signal; every interactive widget has a semantics label and identifier. |
| NFR-COMPAT-01 | Android API 26 and above. iOS Safari 16.4 and above as a home-screen PWA. The owner's own native iPhone build: iOS 15 and above (ADR-0066). Desktop: latest Chrome, Edge, Safari, Firefox. |
| NFR-I18N-01 | UI in Indonesian and English, auto-detected from the device, switchable in Settings. Amounts formatted per locale (id-ID: Rp 1.250.000; en: Rp1,250,000 and $1,250.00). Timestamps stored in UTC, shown in the user's timezone. |
| NFR-DATA-01 | Money is an integer count of minor units everywhere (database BIGINT, Go int64, Dart int). Quantities, unit prices and FX rates are decimals (PostgreSQL NUMERIC, Go decimal type, API string, Dart Decimal). Binary floating point for money, prices, quantities or rates is forbidden and enforced by lint rule and review checklist. |
| NFR-OBS-01 | Structured JSON logs with requestId. No passwords, tokens, OTPs, card numbers or emails in logs. |
| NFR-MAINT-01 | Lint and format gates in CI (golangci-lint, dart analyze, dart format). Breaking API change requires a version bump; oasdiff guards it. |
| NFR-DOC-01 | Every endpoint documented in OpenAPI. One ADR per significant decision. |
| NFR-PRIV-01 | Privacy policy states that data lives on a privately operated server, what is stored, and how to delete it. Demo data is deleted within 25 h. Seeds contain no real personal data. |
| NFR-BACKUP-01 | Encrypted daily database dump to off-site object storage, 14 daily and 8 weekly copies retained; restore tested once per milestone from M3. |
| NFR-TEST-01 | Every interactive widget carries a Semantics identifier following `screen.element.kind` (Part 12.6) from M1 onward. |
