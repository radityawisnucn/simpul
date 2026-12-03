<!-- Source of truth. Part of Simpul Spec Pack v1.0. Edit here, not in the archived single-file pack. -->

## 14. QA Strategy

### 14.1 Two layers

1. **Developer tests (M1 to M6, in every PR):** unit, integration, widget and integration tests written with the code; required for Definition of Done.
2. **QA phase (M8, June 2027, about 80 hours):** the owner acts as QA engineer and produces the QA portfolio: plan, cases, exploratory sessions, bug reports, automation suites and reports.

### 14.2 Developer test levels

| Level | Tool | Scope | Gate |
| --- | --- | --- | --- |
| Go unit | testing | budget periods (BR-21 to BR-26, BR-29, BR-31, BR-36 to BR-39), fx conversion, validation, card codes | every PR |
| Go integration | testing + testcontainers-go (PostgreSQL 16) | every endpoint's happy path and its error codes; triggers; reconciliation queries | every PR |
| Go concurrency | 100 goroutines doing crossed transfers on the same accounts | no deadlock; totals unchanged; INV-1 to INV-3 hold | every PR |
| Go property | 1,000 random operations (income, expense, transfers, allocation, reversal, amend, adjust) with a fixed seed plus a random seed | reconciliation returns zero rows | every PR |
| Contract | regenerate and diff; oasdiff | generated code committed; no unlabelled breaking change | every PR |
| Flutter unit | flutter test | money formatting, decimal parsing, period display, form validators | every PR |
| Flutter widget | flutter test | numpad, pickers, CodeView, error and empty states | every PR |
| Flutter integration | integration_test on Android emulator | 5 journeys: onboarding, expense with overspent warning, account transfer, FX transfer, card offline | nightly + release |

### 14.3 Developer test cases (minimum set)

| ID | Level | Case | Expected | Covers |
| --- | --- | --- | --- | --- |
| TC-API-001 | Int | register, duplicate email | 201; 409 EMAIL_TAKEN | AUTH-01 |
| TC-API-002 | Int | login wrong password vs unknown email | identical 401 bodies | AUTH-02 |
| TC-API-003 | Int | Google token valid, wrong audience, unverified email | 200; 401; 401 | AUTH-03 |
| TC-API-004 | Int | Google login with email of a password user | same user id, google_sub set | AUTH-03 |
| TC-API-005 | Int | refresh rotation then reuse of the old token | 200; 401 REFRESH_REUSED, family revoked | AUTH-04 |
| TC-API-006 | Int | OTP: wrong code 5 times, then correct code | 401 ×5, then 401 (locked); new OTP works | AUTH-06 |
| TC-API-007 | Int | delete account | all rows of the user gone, other users untouched | AUTH-07 |
| TC-API-008 | Int | domain endpoint before onboarding | 403 ONBOARDING_REQUIRED | ONB-11 |
| TC-API-009 | Int | onboarding complete, failure injected after accounts insert | nothing persisted | ONB-09 |
| TC-API-010 | Int | onboarding complete twice; replay with same key | 409; identical replay | ONB-10, TXN-09 |
| TC-API-011 | Int | budgeted USD account for an IDR user | 400 CURRENCY_MISMATCH | BR-11 |
| TC-API-012 | Int | expense above account balance | 409, nothing changed | BR-03 |
| TC-API-013 | Int | expense above cell, within account | 201, cell negative, warning CELL_OVERSPENT | TXN-02 |
| TC-API-014 | Int | envelope on tracking account | 400 ENVELOPE_NOT_ALLOWED | INV-5 |
| TC-API-015 | Int | account transfer with envelopes | balances and cells as US-20 | TRF-02 |
| TC-API-016 | Int | FX transfer with 6% deviation | 201 with FX_RATE_DEVIATION | TRF-03, BR-33 |
| TC-API-017 | Int | allocation exceeding Free Funds within account balance | 201, Free Funds negative | TRF-06 |
| TC-API-018 | Int | reverse twice; reverse a reversal; reverse opening balance | 409 ALREADY_REVERSED; 409 NOT_REVERSIBLE ×2 | BR-06 |
| TC-API-019 | Int | reverse an income already spent | 409 INSUFFICIENT_FUNDS | BR-06 |
| TC-API-020 | Int | amend expense amount and envelope | reversal + new journal; balances as US-23 | BR-07 |
| TC-API-021 | Int | adjust balance down by 65,500 | ADJUSTMENT −65,500 on Free Funds | BR-08 |
| TC-API-022 | Int | archive envelope with +50,000 and −50,000 cells | 409 ENVELOPE_NOT_EMPTY | INV-7 |
| TC-API-023 | Int | direct UPDATE or DELETE on postings | exception; purge with allow_purge succeeds | INV-6 |
| TC-API-024 | Int | idempotency: same key different body | 422 | BR-13 |
| TC-API-025 | Int | another user's account id | 404 | NFR-SEC-02 |
| TC-API-026 | Unit | MONTHLY anchor 31 across Feb, leap year, Dec to Jan | correct starts and ends | BR-21 |
| TC-API-027 | Unit | WEEKLY and BIWEEKLY periods around anchor | correct windows | BR-21 |
| TC-API-028 | Unit | DAILY window in Asia/Makassar near midnight | US-25 figures | BR-20, BR-24 |
| TC-API-029 | Unit | spent excludes voided expense in its own period | spent unchanged after void | BR-24 |
| TC-API-030 | Unit | required contribution with 3 periods left | ceil division | BR-29 |
| TC-API-031 | Unit | projection with weekly bill in monthly period | every occurrence counted | BR-31 |
| TC-API-032 | Unit | IDR↔USD conversion half-even edge values | exact expected minors | BR-28 |
| TC-API-033 | Unit | asset value and PnL with 8-decimal quantity | exact | BR-30 |
| TC-API-034 | Unit | recurring advance from 31 Jan monthly | 28/29 Feb, 31 Mar | BR-36 |
| TC-API-035 | Unit | streaks with a broken period in the middle | count stops at break | BR-38 |
| TC-API-036 | Int | card with bad EAN13; valid card; inspect database | 400; 201; stored bytes differ from plaintext | CRD-01, CRD-06 |
| TC-API-037 | Int | FX job with Frankfurter stubbed: success, failure, stale | row stored; last kept; stale flag after 4 days | FX-01, FX-03 |
| TC-API-038 | Int | demo purge removes expired demo with journals | no rows remain; triggers allow purge | SYS-04 |
| TC-API-039 | Int | rate limit on login | 429 after 10 per minute | SYS-03 |
| TC-API-040 | Conc | 100 parallel crossed transfers | no deadlock, totals equal | BR-02 |
| TC-API-041 | Prop | 1,000 random operations | zero reconciliation rows | INV-1, INV-2 |
| TC-API-042 | Int | IDR user with a USD expense on Saturday; rates stored for Friday and Monday | report converts at Friday's rate; per-journal rounding | BR-35 |
| TC-API-043 | Int | journal dated before the oldest stored rate | converted with the oldest rate, `approximated: true` | BR-35 |
| TC-API-044 | Int | FX job: first start backfill, daily run, failure then hourly retry | 5 years stored; new row; retried up to 6 times | FX-01 |

### 14.4 QA phase deliverables (M8)

| Deliverable | Tool | Content |
| --- | --- | --- |
| Test plan | Markdown in `qa/` | scope, risks, environments, entry and exit criteria, schedule |
| Test cases | Qase (free) + CSV export in repo | at least 60 cases across all modules, with priority and traceability to FR ids |
| Exploratory testing | charters in `qa/exploratory/` | at least 6 sessions: onboarding, overspent flows, FX, amend chains, PWA install on iOS, offline cards |
| Bug reports | GitHub Issues template | steps, expected, actual, evidence, severity, priority, environment |
| API automation | Postman collection + Newman in CI | auth, onboarding, ledger, error codes |
| Web E2E | Playwright (TypeScript) against the PWA with semantics enabled | 10 to 15 journeys by semantics identifier |
| Mobile E2E | Maestro flows on the APK (Android emulator in CI) | 8 journeys |
| Security checks | OWASP ZAP baseline against staging; token and cookie checks | report |
| Reports | Allure or Playwright HTML + Newman HTML published to GitHub Pages | linked from README |

### 14.5 Quality gates

PR: lint, format, unit, integration, concurrency, property, contract checks green; coverage of ledger, budget, fx ≥ 85%. Release (beta): integration tests green, reconciliation clean on production, backup restore tested. Public release: QA exit criteria met (no open critical or high bugs, all must cases pass).
