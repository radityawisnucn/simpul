<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 1. Product Brief

### 1.1 Problem

People in Indonesia keep money in many places at once. A typical young professional has 3 to 5 active bank accounts, several of which have their own internal sub-pockets (Jago, SeaBank, blu, Jenius), plus 2 or 3 e-wallets, some cash, and increasingly investments held in USD (crypto exchanges, US stock apps). They can see each balance in its own app but cannot answer three simple questions: how much do I have in total, what is each rupiah meant for, and how much can I still spend before payday. Loyalty cards add a fourth annoyance at the cashier.

### 1.2 Solution

Simpul ties every account, sub-pocket, e-wallet and asset into one place, entered by hand, with no bank connection.

- **Accounts** mirror where money physically sits (BCA Tahapan, Jago Liburan, GoPay, Bybit USD).
- **Envelopes** say what money is for (Food, Rent, Japan trip). One envelope can hold money in several accounts at once, so Food paid from Jago on Monday and from BCA on Tuesday adds up to one Food total.
- **Budget periods** follow the user's own payday rhythm (daily, weekly, bi-weekly or monthly).
- **Wealth** shows net worth across cash, investments and debts, viewable in IDR or USD with an automatic daily USD/IDR reference rate.
- **Bills & recurring** reminds the user of subscriptions and expected income, with one-tap settle.
- **Cards wallet** renders loyalty QR codes and barcodes offline.

Envelope budgeting is inspired by iBudgetAll (ARJB Studio). Simpul differs in three ways: a member-card wallet, real multi-currency with an automatic USD/IDR rate, and an onboarding built around Indonesian banks and e-wallets.

### 1.3 Goals

| Goal | Evidence |
| --- | --- |
| G1 A mobile app the owner and friends really use daily | Installed on the owner's and at least 5 friends' phones (Android APK or iOS PWA) by end of April 2027 |
| G2 A portfolio piece that proves correct money handling | Double-entry ledger, invariants, concurrency and property tests, documented ADRs |
| G3 A portfolio piece for QA | Test plan, test cases, bug reports, API/web/mobile automation with published reports (June 2027) |
| G4 A shipped product anyone can try | Public link that opens the PWA; demo without signup; APK and PWA reachable from the marketing site |

### 1.4 Success criteria

| ID | Criterion | How measured |
| --- | --- | --- |
| SC-1 | Beta used by the owner and at least 5 friends by 2027-04-30 | Count of active non-demo users |
| SC-2 | Go packages ledger, budget, fx have at least 85% line coverage; one concurrency test and one property test pass in CI | go test -cover report in CI |
| SC-3 | Reconciliation reports zero drift after 1,000 randomised operations | Property test result |
| SC-4 | 5 Flutter integration tests green on an Android emulator in CI | CI badge |
| SC-5 | PWA installable on iOS Safari (Add to Home Screen) and passes the Lighthouse PWA installability check | Manual check plus Lighthouse |
| SC-6 | Signed APK attached to a GitHub Release with SHA-256 checksum | Release page |
| SC-7 | API p95 under 300 ms for reads at 20 concurrent users on the production host | k6 run (Could) or server metrics |
| SC-8 | QA package published: test plan, at least 60 test cases, Newman, Playwright and Maestro suites green, report on GitHub Pages | Links in README (June 2027) |

### 1.5 Non-goals and anti-goals

**Non-goals for v1.0:** bank, e-wallet or broker connections; real money movement; automatic prices for stocks, crypto, mutual funds or gold; credit card and paylater accounts inside the ledger; App Store, TestFlight or Play Store distribution; Sign in with Apple; desktop-specific layout; AI features.

**Anti-goals (a failure even if it technically works):** any balance that disagrees with its ledger; an app that looks like an official bank app (no official bank logos; a permanent "not a financial institution" notice); features shipped without tests; code in the ledger path the owner cannot explain line by line.

### 1.6 Parked backlog (not in v1.0)

Challenges (v1.1), automatic crypto and stock prices, trade history and price history charts, debt and paylater accounts inside the ledger, Web Push for iOS PWA, TestFlight, Sign in with Apple, desktop layout, bank connections and transaction validation, YNAB import, camera scanning of cards, AI text and receipt entry (the `source` field stays reserved), draft budgets for the next cycle, physical cash envelopes, notification presets, k6 load test if cut.
