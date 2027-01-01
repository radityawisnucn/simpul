<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 9. API Contract

### 9.1 Conventions

- Base path `/api/v1`. JSON, camelCase. Source of truth: `packages/contract/openapi.yaml`.
- **Money:** `{ "amountMinor": 1850000, "currency": "IDR" }`. Integers only.
- **Decimals** (quantity, prices, rates): strings, for example `"0.12500000"`, `"18412.0000000000"`.
- **Dates:** `occurredAt` RFC 3339 with offset; calendar dates `YYYY-MM-DD` interpreted in the user's timezone.
- **Auth:** Android sends `Authorization: Bearer <access>`; web sends the access token the same way and relies on the refresh cookie only for `/auth/refresh` and `/auth/logout`. Every request sends `X-Client: android` or `X-Client: web`; it is required on `/auth/register`, `/auth/login`, `/auth/refresh`, `/auth/logout` and `/auth/demo`, because it decides where the refresh token travels.
- **Refresh cookie (web):** `simpul_refresh`, `HttpOnly`, `SameSite=Strict`, `Path=/api/v1/auth`, `Secure` in every environment except `APP_ENV=local`. Android never receives it; it gets `refreshToken` in the body instead.
- **CSRF (web):** the cookie endpoints (`/auth/refresh`, `/auth/logout`) require `X-Requested-With: simpul` and an `Origin` equal to the allowed app origin, else 403 `FORBIDDEN`.
- **Caching:** every `/auth/*` response carries `Cache-Control: no-store`.
- **Idempotency:** `Idempotency-Key: <uuid>` required on every endpoint that creates a journal or completes onboarding. The all-zero UUID is not a key: it is 400 `VALIDATION_FAILED` on field `Idempotency-Key`.
- **Pagination:** `?limit=20&cursor=<opaque>`; response `{ "items": [...], "nextCursor": "..." | null }`.
- **Errors:** `application/problem+json` with `type`, `title`, `status`, `detail` (English), `code`, `requestId`, optional `errors` (field list).
- **Warnings:** successful writes may return `"warnings": ["CELL_OVERSPENT", "FX_RATE_DEVIATION"]`.
- **Concurrency on metadata:** PATCH bodies include `version`; stale version returns 409 VERSION_CONFLICT.

### 9.2 Endpoint catalogue

| Method and path | Purpose | Auth | Idem |
| --- | --- | --- | --- |
| POST /auth/register | register with email | public | no |
| POST /auth/login | login with email | public | no |
| POST /auth/google | sign in with Google ID token | public | no |
| POST /auth/demo | start demo workspace (returns a session); 429 after 10 starts per hour per client IP, `Retry-After` in seconds | public | no |
| POST /onboarding/sample | seed sample data for a demo user (FR-ONB-14); the data is fixed by the server, no body (D-93) | demo | yes |
| GET /export/journals.csv | CSV export of every posting of the user's journals (FR-SYS-08, D-94); attachment, UTF-8, formula-safe text cells | user | no |
| POST /auth/refresh | rotate refresh token | refresh | no |
| POST /auth/logout | revoke family | refresh | no |
| POST /auth/password/forgot | send OTP (always 202) | public | no |
| POST /auth/password/reset | reset with OTP | public | no |
| POST /auth/password/change | change or set password | user | no |
| GET /auth/me | profile | user | no |
| POST /auth/space | switch to another Space; spends the refresh token, answers with a session | refresh token | no |
| GET /spaces, POST /spaces | list and add Spaces (five at most, the sample one not counted; a Space of a demo is a demo) | user | no |
| POST /spaces/sample | a Space filled with the sample data, or the one there is (ADR-0061) | user | yes |
| DELETE /spaces/{id} | remove a Space with everything in it; the main one and the one the session is in are 403 SPACE_RESTRICTED (ADR-0074) | user | no |
| PATCH /me | display name, locale, timezone, income frequency and anchor (ratio and show ratio card are not patchable yet) | user | no |
| DELETE /me | delete account (password or fresh Google token in body) | user | no |
| GET /onboarding/catalog | institutions, currencies and categories (presets and asset classes arrive with their tickets) | user | no |
| POST /onboarding/complete | atomic setup | user | yes |
| GET /accounts | list grouped by institution, Pockets nested, totals | onboarded | no |
| POST /accounts | create a Wallet or a Pocket, with an optional opening balance; a new Pocket of a Wallet that holds money takes it over | onboarded | yes |
| GET /accounts/{id} | detail with cells; history is `GET /journals?accountId=` | onboarded | no |
| PATCH /accounts/{id} | name, color, card design, institution, sort, isBudgeted (zero balance only) | onboarded | no |
| POST /accounts/{id}/adjust | adjust to real balance | onboarded | yes |
| POST /accounts/{id}/archive | archive; a Wallet archives its Pockets too (all balances zero) | onboarded | no |
| GET /envelopes | list with totals and period figures, Free Funds first | onboarded | no |
| POST /envelopes | create | onboarded | no |
| GET /envelopes/{id} | detail with cells and period figures; history is `GET /journals?envelopeId=` | onboarded | no |
| PATCH /envelopes/{id} | update | onboarded | no |
| POST /envelopes/{id}/archive | archive (all cells zero) | onboarded | no |
| POST /envelopes/reorder | new order | onboarded | no |
| GET /journals | list with filters, cursor | onboarded | no |
| GET /journals/{id} | detail with postings | onboarded | no |
| PATCH /journals/{id} | note and category | onboarded | no |
| POST /journals/income | record income | onboarded | yes |
| POST /journals/expense | record expense | onboarded | yes |
| POST /journals/{id}/reverse | void | onboarded | yes |
| POST /journals/{id}/amend | edit by reversal + new journal | onboarded | yes |
| POST /transfers/envelope | envelope to envelope in one account | onboarded | yes |
| POST /transfers/account | account to account, same currency | onboarded | yes |
| POST /transfers/fx | account to account, USD and IDR (FR-TRF-03) | onboarded | yes |
| POST /allocations | allocate Free Funds of one account to envelopes | onboarded | yes |
| GET /allocations/last?accountId= | last allocation of an account (for Repeat last) | onboarded | no |
| GET /allocations/shortfalls?accountId= | suggested amounts (Fill shortfalls) | onboarded | no |
| GET /budget/current | period, envelope figures, Free Funds, projection | onboarded | no |
| GET /budget/streaks | streak counts | onboarded | no |
| GET /reports/summary?displayCurrency= | net worth, period inflow and outflow | onboarded | no |
| GET /reports/cashflow?from&to&granularity | series | onboarded | no |
| GET /reports/spending-by-envelope?from&to | breakdown | onboarded | no |
| GET /reports/categories?from&to | spending per category (BR-49) | onboarded | no |
| GET /reports/streak?from&to | recording streak (BR-50) | onboarded | no |
| GET /reports/calendar?month= | per day | onboarded | no |
| GET /reports/ratio | kind shares vs target for current period | onboarded | no |
| GET /fx/latest | latest reference rate | user | no |
| GET /market/price?assetClass&symbol | price of a coin or a gram of gold (ADR-0073) | open | no |
| GET /assets | list | onboarded | no |
| POST /assets | create | onboarded | no |
| PATCH /assets/{id} | update | onboarded | no |
| POST /assets/{id}/archive | archive | onboarded | no |
| POST /assets/swap | move units of one asset into another (BR-51) | onboarded | versions |
| POST /assets/{id}/sell | sell units into an account (BR-52) | onboarded | yes |
| GET /wealth/summary?displayCurrency= | totals, allocation, PnL | onboarded | no |
| GET /recurring-items | list with monthly total | onboarded | no |
| POST /recurring-items | create | onboarded | no |
| PATCH /recurring-items/{id} | update, pause, resume | onboarded | no |
| DELETE /recurring-items/{id} | delete (journals keep a null link) | onboarded | no |
| POST /recurring-items/{id}/settle | mark paid or received | onboarded | yes |
| GET /cards | list | onboarded | no |
| POST /cards | create | onboarded | no |
| PATCH /cards/{id} | update | onboarded | no |
| DELETE /cards/{id} | soft delete | onboarded | no |
| GET /health/live, /health/ready | health | public | no |
| GET /openapi.yaml, /docs | contract and Swagger UI | public | no |
| POST /admin/reconcile | run reconciliation; 200 `{ok, violations}` where `violations` maps an invariant (`INV-1`, `INV-2a`, `INV-2b`, `INV-4`, `INV-7`, `INV-8`, `INV-9`) to the ids that break it; 403 `FORBIDDEN` unless role ADMIN | admin | no |

"onboarded" = authenticated and is_onboarded; otherwise 403 ONBOARDING_REQUIRED.

### 9.3 Payload shapes (key endpoints)

```json
// POST /auth/register   (X-Client required)
{ "email": "rani@example.com", "password": "min 10 chars", "displayName": "Rani" }
// POST /auth/login      (same errors for unknown email and wrong password: 401 INVALID_CREDENTIALS)
{ "email": "rani@example.com", "password": "..." }
// POST /auth/google     (X-Client required; 200 Session, same shape as login)
{ "idToken": "google id token" }
// Signature, issuer, audience, expiry, email_verified and a non-empty email are checked; any failure is 401 INVALID_CREDENTIALS.
// Lookup order: google_sub, then verified email (auto-link, sets hasGoogle), else a new user without password. Missing field: 400 VALIDATION_FAILED.
// Auto-linking an account that has a password clears that password (hasPassword becomes false) and revokes all its refresh tokens
// before the new session is issued (pre-account-takeover guard; the owner can set a new password).
// POST /auth/password/change   (Bearer; 204 no body)
{ "currentPassword": "required only when the user already has a password", "newPassword": "min 10 chars" }
// Errors: 400 VALIDATION_FAILED (weak or missing field), 401 INVALID_CREDENTIALS (wrong currentPassword) or UNAUTHENTICATED, 403 DEMO_RESTRICTED (demo user).
// A Google-only user omits currentPassword to set a first password; afterwards email login works.
// POST /auth/password/forgot   (public; always 202 with an empty body for a well-formed email, known or not, demo, rate-limited or mail failure; malformed email: 400 VALIDATION_FAILED)
{ "email": "rani@example.com" }
// POST /auth/password/reset    (public; 204 no body; revokes every refresh token family of the user)
{ "email": "rani@example.com", "code": "6 digits from the mail", "newPassword": "min 10 chars" }
// Errors: 400 VALIDATION_FAILED (weak password or missing field), 401 OTP_INVALID (wrong, expired, used or locked code, and unknown email: same body).
// The code is valid 10 minutes, locks after 5 wrong attempts, and at most 3 codes are issued per email per hour.
// PATCH /me                    (Bearer; 200 Me; only the fields present change; allowed for demo users and before onboarding)
{ "displayName": "1..60 runes, trimmed", "locale": "id|en", "timezone": "IANA name", "incomeFrequency": "DAILY|WEEKLY|BIWEEKLY|MONTHLY", "incomeAnchor": "2026-12-25" }
// Errors: 400 VALIDATION_FAILED (displayName REQUIRED or TOO_LONG, locale, timezone or incomeFrequency INVALID, incomeAnchor REQUIRED when a non-DAILY frequency has no anchor sent or stored), 401 UNAUTHENTICATED.
// An explicit null counts as absent. DAILY clears the anchor. baseCurrency, ratio and show ratio card are not patchable here (currency is set by onboarding/complete).
// DELETE /me                   (Bearer, X-Client required; 204 no body, web refresh cookie cleared)
{ "password": "for a user with a password", "googleIdToken": "fresh token (iat at most 5 minutes) for a Google-only user" }
// Errors: 400 VALIDATION_FAILED (password REQUIRED for a password user, googleIdToken REQUIRED for a Google-only user), 401 INVALID_CREDENTIALS (wrong password or token) or UNAUTHENTICATED, 403 DEMO_RESTRICTED (demo user).
// POST /auth/refresh and /auth/logout: Android body below; web sends no body, the cookie travels itself
{ "refreshToken": "opaque" }

// 201 (register, demo) or 200 (login, refresh): Session
{
  "accessToken": "jwt",
  "accessTokenExpiresAt": "2026-12-04T10:15:00Z",
  "refreshToken": "opaque",   // Android only; web omits it and gets Set-Cookie: simpul_refresh=...
  "user": { "id": "uuid", "displayName": "Rani", "email": "rani@example.com", "isOnboarded": false, "isDemo": false }
}
```

```json
// GET /envelopes?includeArchived=false   (Bearer, onboarded; 200)
{ "items": [ { "id": "uuid", "name": "Dana Bebas", "isSystem": true, "kind": null, "icon": "wallet", "color": "#34C759",
    "budgetPeriod": "NONE", "budgetLimitMinor": null, "targetMinor": null, "targetDate": null, "targetParts": [], "sortOrder": 0,
    "isArchived": false, "version": 0, "createdAt": "2026-12-14T10:00:00Z",
    "total": { "amountMinor": 0, "currency": "IDR" }, "overspent": false } ],
  "total": { "amountMinor": 0, "currency": "IDR" } }
// GET /envelopes/{id} adds "cells": [ { "accountId": "uuid", "balance": Money } ] of budgeted, active accounts.
// GET /accounts/{id} likewise adds "cells": [ { "envelopeId": "uuid", "balance": Money } ] to the account and each Pocket.
// POST /envelopes   (201 Envelope). budgetPeriod other than NONE needs budgetLimitMinor; targetMinor only on SAVINGS.
{ "name": "Liburan", "kind": "SAVINGS", "targetMinor": 8000000, "targetDate": "2027-12-01",
  "targetParts": [ { "name": "Tiket", "amountMinor": 3000000, "paid": false } ] }
// Errors: 400 VALIDATION_FAILED, 409 NAME_TAKEN, 409 LIMIT_REACHED (BR-41).
// Limit and target are 1 to 999,999,999,999 minor units. Target progress is total / targetMinor, computed by the client.
// targetParts (BR-53) needs a target: up to 20, together at most targetMinor. PATCH replaces them all; [] removes them. paid is optional and false by default.
// PATCH /envelopes/{id}: version required (409 VERSION_CONFLICT). budgetPeriod NONE removes the limit; targetMinor
// keeps the date and 0 removes both; a kind other than SAVINGS removes the target. Free Funds takes only
// icon, color and sortOrder (409 SYSTEM_ENVELOPE). Archived: 409 ARCHIVED.
// POST /envelopes/{id}/archive (204). 409 ENVELOPE_NOT_EMPTY if any cell is not zero, SYSTEM_ENVELOPE, ARCHIVED.
// Every Envelope also carries "window": { "period": "DAILY", "start": "2026-12-03", "end": "2026-12-03" },
// "spentMinor": 20000, "remainingMinor": 30000 | null, "requiredPerPeriodMinor": 333334 | null (see GET /budget/current).
// Not built yet: POST /envelopes/reorder (FR-ENV-07; sortOrder is patchable).
// "defaultCategoryId": "uuid | null" (an EXPENSE category, BR-10) is on every Envelope, and optional on create and update; see TKT-15 below.

// POST /accounts   (Bearer, onboarded; 201 Account). Always needs Idempotency-Key (428 without): an opening balance or the move of a Wallet that holds money into a new Pocket writes a journal, and the client cannot know beforehand. Add "openingBalanceMinor": 250000 (0 to 999,999,999,999) to post an OPENING_BALANCE journal on the new account (Free Funds on a budgeted one).
// Wallet:
{ "name": "Tabungan", "type": "BANK", "institutionCode": "JAGO", "institutionName": "Bank Jago", "currency": "IDR", "isBudgeted": true, "color": "#1F6FEB" }
// Pocket (D-69): only name, color and the parent; type, institution, currency and isBudgeted come from the Wallet and may not be sent:
{ "name": "Dana darurat", "parentAccountId": "uuid", "color": "#34C759" }
// Account (response of POST, GET one and PATCH; list items have the same shape plus pockets)
{ "id": "uuid", "parentAccountId": null, "name": "Tabungan", "type": "BANK", "institutionCode": "JAGO", "institutionName": "Bank Jago",
  "currency": "IDR", "isBudgeted": true, "balance": { "amountMinor": 0, "currency": "IDR" }, "color": "#1F6FEB", "sortOrder": 0,
  "isArchived": false, "version": 0, "createdAt": "2026-12-10T10:00:00Z",
  "pockets": [ /* Account[] on a Wallet that has Pockets (active only, except a list with includeArchived=true); omitted on a Pocket */ ] }
// balance of a Wallet with Pockets is the sum of its active Pockets (INV-9). Pockets are never nested deeper.
// GET /accounts?includeArchived=false   (200)
{ "groups": [ { "institutionCode": "JAGO", "institutionName": "Bank Jago", "accounts": [ /* Wallets, Pockets nested */ ],
                "subtotals": [ { "amountMinor": 0, "currency": "IDR" } ] } ],
  "totals": [ { "amountMinor": 0, "currency": "IDR" } ],
  "grandTotal": { "amountMinor": 0, "currency": "IDR" },
  "fx": { "rate": "18500", "rateDate": "2026-12-17", "stale": false } }
// subtotals and totals hold one Money per currency, Wallets only (a Pocket is already inside its Wallet).
// grandTotal (FR-ACC-02, TKT-19) is every Wallet in the user's base currency: each Wallet is converted with BR-28 at the latest reference rate and rounded,
// then summed (BR-32). fx names that rate (IDR per USD), its rate date and whether it is stale (older than 4 days, FR-FX-03); it is null when no
// Wallet needed a conversion. When one is needed and no rate is stored, grandTotal and fx are both null (never a guess) and the rest of the list is unchanged.
// Groups are keyed by lower(institutionName) and ordered by their first Wallet (sortOrder, then creation time). Wallets and Pockets use the same order.
// PATCH /accounts/{id}   (version required: a missing or null version is 400 VALIDATION_FAILED with field `version` code REQUIRED; a non-integer version is 400 VALIDATION_FAILED without a field list, because the generated binder rejects it; 0 is a valid version; 200 Account; 409 VERSION_CONFLICT when stale)
{ "version": 0, "name": "Tabungan utama", "color": "#34C759", "institutionCode": "JAGO", "institutionName": "Bank Jago", "sortOrder": 1, "isBudgeted": false }
// All fields except version are optional. type and currency are immutable and not part of the body. A Pocket accepts name, color and sortOrder only.
// sortOrder is a 32-bit integer; a value outside the int32 range is 400 VALIDATION_FAILED.
// institutionName without institutionCode clears the Wallet's institutionCode to null; send both to keep a code. institutionCode without institutionName is 400 REQUIRED on institutionName.
// isBudgeted: 409 ACCOUNT_NOT_EMPTY unless the balance is zero (BR-11, cells from TKT-09); true on a non-base-currency account: 400 CURRENCY_MISMATCH.
// Changing a Wallet's institution or isBudgeted applies to its Pockets in the same transaction.
// POST /accounts/{id}/archive   (204). 409 ACCOUNT_NOT_EMPTY if the account or any of its Pockets is not zero. Archiving twice: 409 ARCHIVED.
// Errors on create: 400 VALIDATION_FAILED (field list), 400 CURRENCY_MISMATCH (budgeted but not base currency), 404 NOT_FOUND (parent is not yours or unknown),
// 409 NAME_TAKEN (Wallet: same institution and name; Pocket: same Wallet and name), 409 LIMIT_REACHED (BR-41), 409 ARCHIVED (parent archived),
// 422 IDEMPOTENCY_KEY_REUSED, 428 IDEMPOTENCY_KEY_REQUIRED, 403 ONBOARDING_REQUIRED.
// A Pocket under a Wallet that holds money (balance or any non-zero cell) takes all of it over in one ACCOUNT_TRANSFER journal (INV-9); the response shows the Pocket's balance.
```

```json
// POST /journals/expense
{
  "accountId": "uuid",
  "envelopeId": "uuid | null",
  "amountMinor": 50000,
  "categoryId": "uuid | null",
  "occurredAt": "2026-12-03T12:30:00+07:00",
  "note": "Nasi padang"
}
// 201
{
  "journal": { "id": "uuid", "type": "EXPENSE", "occurredAt": "...", "postings": [
    { "accountId": "uuid", "envelopeId": "uuid", "amountMinor": -50000, "currency": "IDR" } ] },
  "balances": { "account": { "id": "uuid", "balanceMinor": 850000 },
                "cell": { "accountId": "uuid", "envelopeId": "uuid", "balanceMinor": -10000 } },
  "warnings": ["CELL_OVERSPENT"]
}
```

TKT-10 builds `POST /journals/expense` and `POST /journals/income` (the same body without `envelopeId`; income always lands in the account's Free Funds cell, or on a tracking account). Both need `Idempotency-Key`: the same key with the same request within 24 hours replays the first 201, the same key with another request is 422 `IDEMPOTENCY_KEY_REUSED`, and a missing key is 428. A stored key is answered (replay or 422) before the body is validated, so a replay still succeeds after `occurredAt` has left the BR-05 window, and another request with an invalid body is 422, not 400 (TC-API-024). What differs from the example above: `categoryId` is optional and follows BR-10 (TKT-15, below); `occurredAt` is required and lies between five years ago and five minutes ahead (BR-05); `amountMinor` is 1 to 999,999,999,999; `note` is trimmed, 140 characters at most, and null when empty; `envelopeId` on a tracking account is 400 `ENVELOPE_NOT_ALLOWED`; an expense without `envelopeId` on a budgeted account is taken from Free Funds; `balances.cell` is absent for a tracking account and `warnings` is always a list. Also 409 `INSUFFICIENT_FUNDS`, `ARCHIVED` and `ACCOUNT_HAS_POCKETS`, 404 `NOT_FOUND` (account or envelope is not the user's), 409 `LIMIT_REACHED` (demo user at 500 journals, BR-41).

```json
// POST /transfers/account (same currency)
{ "fromAccountId": "uuid", "fromEnvelopeId": "uuid|null", "toAccountId": "uuid", "toEnvelopeId": "uuid|null",
  "amountMinor": 200000, "occurredAt": "...", "note": null }

// POST /transfers/fx (different currencies, TKT-19, D-79)
{ "fromAccountId": "uuid", "fromEnvelopeId": "uuid|null", "toAccountId": "uuid", "toEnvelopeId": null,
  "amountOutMinor": 1850000, "amountInMinor": 10000, "occurredAt": "...", "note": "Top up Bybit" }
// 201 TransferResult: journal.type FX_TRANSFER, journal.fxRate "18500" (the implied IDR per USD, stored on the journal),
// "referenceRate": "18412" (null when no rate is stored), "warnings": []  (or ["FX_RATE_DEVIATION"])

// GET /fx/latest   (200; any signed-in user)
{ "base": "USD", "quote": "IDR", "rate": "18447.5", "rateDate": "2026-12-17", "source": "frankfurter-ecb",
  "fetchedAt": "2026-12-17T17:30:02Z", "stale": false }
// stale is true when rateDate is more than 4 days before today in Asia/Jakarta (FR-FX-03). 503 FX_UNAVAILABLE when no rate is stored yet.
```

TKT-11 builds `POST /transfers/envelope` (`accountId`, `fromEnvelopeId`, `toEnvelopeId`, `amountMinor`, `occurredAt`, `note`) and the same-currency form of `POST /transfers/account`; two currencies there stay 400 `CURRENCY_MISMATCH`, because the different-currency form is its own endpoint, `POST /transfers/fx` (TKT-19, D-79). Both need `Idempotency-Key` and behave as in TKT-10 (428, replay, 422 `IDEMPOTENCY_KEY_REUSED`; a stored key is answered before validation). Validation of `amountMinor`, `occurredAt` and `note` is the same as for income and expense. Defaults (D-73): the same account on both sides of `/transfers/account` is 400 `SAME_SOURCE_AND_TARGET` (moving between Budgets of one account is `/transfers/envelope`; the same Budget on both sides of that one is also `SAME_SOURCE_AND_TARGET`); a budgeted source without `fromEnvelopeId` takes from Free Funds; a missing `toEnvelopeId` (BR-14) lands in the source Budget when both accounts are budgeted, in Free Funds when only the target is budgeted, and nowhere on a tracking target; an envelope id on a tracking side is 400 `ENVELOPE_NOT_ALLOWED`. The response is 201 `TransferResult`: `journal` (type `ENVELOPE_TRANSFER` or `ACCOUNT_TRANSFER`), `balances` with `accounts` and `cells` (every touched row, never null) and `warnings`, which holds `CELL_OVERSPENT` when the source cell ends below zero (cells may go negative, BR-03). Other errors: 409 `INSUFFICIENT_FUNDS` (a source account would go below zero), `ARCHIVED` (either Budget or either account), `ACCOUNT_HAS_POCKETS` (a Wallet with active Pockets on either side, INV-9), 404 `NOT_FOUND` (account or Budget is not the user's), 409 `LIMIT_REACHED` (demo user at 500 journals), 400 `VALIDATION_FAILED`.

```json
// POST /assets   (TKT-20, D-80; no Idempotency-Key; 201 Asset)
{ "assetClass": "STOCK", "name": "Bank Central Asia", "symbol": "BBCA", "quantity": "250", "avgBuyPrice": "4000",
  "currentPrice": "4510.5", "quoteCurrency": "IDR" }
// 201: the same fields plus id, maturityDate null, interestRatePct null, note null, priceUpdatedAt, isArchived false, version 0, createdAt and, in the quote currency (BR-30):
//   "value": {"amountMinor": 1127625, "currency": "IDR"}, "cost": {"amountMinor": 1000000, ...}, "unrealizedPnl": {"amountMinor": 127625, ...}, "unrealizedPnlPct": "12.8"
//   cost, unrealizedPnl and unrealizedPnlPct are null without avgBuyPrice.

// GET /wealth/summary?displayCurrency=IDR   (displayCurrency defaults to the user's base currency)
{ "displayCurrency": "IDR",
  "accountsTotal": {"amountMinor": 1228290, "currency": "IDR"}, "totalInvestments": {...}, "debts": {...}, "netWorth": {...},
  "allocation": [{"assetClass": "STOCK", "value": {...}, "sharePct": "54.9"}],
  "unrealizedPnl": {"amount": {...}, "pct": "0.1"},
  "assets": [{"id": "uuid", "assetClass": "STOCK", "name": "...", "symbol": "BBCA", "quoteCurrency": "IDR", "value": {...}, "unrealizedPnl": {...}, "unrealizedPnlPct": "12.8"}],
  "fx": {"rate": "18500", "rateDate": "2026-12-17", "rateFetchedAt": "2026-12-17T17:30:02Z", "stale": false} }
```

TKT-20 builds the five endpoints above. `GET /assets` answers groups by class in the order STOCK, CRYPTO, MUTUAL_FUND, GOLD, DEPOSIT, DEBT (assets oldest first); `assetClass` filters one class and `includeArchived` adds archived assets; a class that is not one of the six is 400 `VALIDATION_FAILED`. Quantity and prices are decimal strings (quantity above 0, at most 16 integer and 8 decimal digits; prices 16 and 4); `interestRatePct` is 0 to 100 with 3 decimals; `name` 60, `symbol` 20 and `note` 140 characters at most. Validation lists every field at once: `REQUIRED`, `INVALID`, `TOO_LONG`, and `NOT_ALLOWED` for `maturityDate` or `interestRatePct` on a class other than DEPOSIT and DEBT; DEPOSIT and DEBT take quantity 1 (left out means 1). A value or cost above 999,999,999,999 minor units is `INVALID` on `currentPrice` or `avgBuyPrice`. 409 `LIMIT_REACHED` at 100 active assets (50 for a demo user, BR-41); archived ones do not count. `PATCH /assets/{id}` needs `version` (a missing one is 400 `VALIDATION_FAILED`, stale is 409 `VERSION_CONFLICT`, archived is 409 `ARCHIVED`), keeps the class and quote currency, and an empty string clears `symbol`, `avgBuyPrice`, `interestRatePct` and `note`. `POST /assets/{id}/archive` answers 204. A foreign id is 404 `NOT_FOUND` on every route. `GET /wealth/summary` converts each Wallet balance, asset value and PnL with BR-28 on its own and sums the rounded results (BR-32): `netWorth = accountsTotal + totalInvestments - debts`, where `accountsTotal` is the same sum of active Wallets that `GET /accounts` uses for `grandTotal`. Items already in the display currency need no rate; when any conversion is needed and no rate is stored the answer is 503 `FX_UNAVAILABLE`. `fx` tells which rate was used (`rateDate`), when it was last stored (`rateFetchedAt`) and whether it is stale (more than 4 days old, FR-FX-03); it is null when no rate was needed. A DEBT has `unrealizedPnl` null. The mobile Wealth screens still hold in-memory data; wiring them is a later change. Since ADR-0073 an asset has `followsMarket`, only for a CRYPTO or GOLD `symbol` that `GET /market/price` knows (400 `NOT_ALLOWED` on `followsMarket`); the job then keeps `currentPrice` and `priceUpdatedAt`, without a new version. `GET /market/price` needs no session and answers `usd`, `idr`, `source`, `fetchedAt` and `stale`; 404 `NOT_FOUND` for a symbol that is not followed, 503 `PRICE_UNAVAILABLE` while there is none.

TKT-19 builds `POST /transfers/fx` and `GET /fx/latest`. The transfer needs `Idempotency-Key` and behaves like the other transfers (428, replay, 422 `IDEMPOTENCY_KEY_REUSED`, accounts locked in ascending id order, foreign ids 404). `amountOutMinor` leaves the source in its currency and `amountInMinor` arrives in the target's; both are 1 to 999,999,999,999. The two accounts must differ in currency (400 `SAME_CURRENCY`; the same account twice is 400 `SAME_SOURCE_AND_TARGET`). The implied rate is IDR minor × 100 / USD minor whichever side is USD, rounded half-even to the ten decimals of `fx_rate` and stored on the journal; a rate that does not fit `numeric(20,10)` (above 9,999,999,999) is 400 `VALIDATION_FAILED` on `amountInMinor`. A missing `fromEnvelopeId` or `toEnvelopeId` on a budgeted side means Free Funds; an envelope id on a tracking side is 400 `ENVELOPE_NOT_ALLOWED`. The reference rate for the deviation check (BR-33) is the one of the journal's local date, as in BR-35: the latest rate on or before it, else the oldest stored one. It is returned as `referenceRate`; with no rate stored it is null and no warning is computed. The job that fills `fx_rates` runs at 00:30 Asia/Jakarta (FR-FX-01), retries hourly up to 6 times, and on an empty table also loads the 5 years before the oldest stored rate in chunks of at most a year (D-79).

TKT-12 builds the corrections. Both need `Idempotency-Key`, answer 201 with the same `TransferResult` as a transfer, and `note` is 140 characters at most.

- `POST /journals/{id}/amend` replaces the journal in full (FX_TRANSFER too since TKT-19: it takes the ids of ACCOUNT_TRANSFER plus `amountInMinor`, with `amountMinor` the amount that leaves the source; the new journal stores its own implied rate and may carry `FX_RATE_DEVIATION`): it reverses it (BR-06) and records the corrected one of the same type with `amendsId`, in one transaction, checking balances on the net result. `amountMinor` (1 to 999,999,999,999) and `occurredAt` (BR-05) are required. The original type decides the ids: INCOME takes `accountId`; EXPENSE `accountId` and optionally `envelopeId`; ENVELOPE_TRANSFER `accountId`, `fromEnvelopeId`, `toEnvelopeId`; ACCOUNT_TRANSFER `fromAccountId`, `toAccountId` and optionally `fromEnvelopeId`, `toEnvelopeId`. A missing id is 400 `REQUIRED`, an id of another type 400 `NOT_ALLOWED`. TKT-15 adds ALLOCATION: the body is `accountId`, `occurredAt` and `lines` as in `POST /allocations`, without `amountMinor` (400 `NOT_ALLOWED`), and Free Funds is judged on the net, so the old total is given back before the new one is taken (409 `INSUFFICIENT_FUNDS`). `lines` on another type is 400 `NOT_ALLOWED` on `lines`. Other types are 409 `NOT_REVERSIBLE`; a journal already reversed or amended is 409 `ALREADY_REVERSED`.
- `POST /journals/{id}/reverse` voids a journal (BR-06) with a REVERSAL at the original `occurredAt`. It needs `Idempotency-Key` and answers 201 with a `TransferResult`. A REVERSAL, an OPENING_BALANCE, or a journal whose account changed `isBudgeted` after it was written is 409 `NOT_REVERSIBLE`; the last one because its cells would no longer add up (INV-5). Reverse and amend of a journal that touches a Wallet with active Pockets are 409 `ACCOUNT_HAS_POCKETS` (INV-9).
- `POST /accounts/{id}/adjust` takes `{ "balanceMinor": 34500, "note": null }`: what the account really holds, 0 to 999,999,999,999. It records an ADJUSTMENT for the difference, at the time of the request, on the Free Funds cell of a budgeted account (which may go negative and warns) or on a tracking account (BR-08). A missing or null `balanceMinor` is 400 `REQUIRED` (0 is valid); no difference is 400 `UNCHANGED` on `balanceMinor`.

`PATCH /journals/{id}` (FR-TXN-05) takes `{ "note": "..." }` and answers 200 with the journal detail of `GET /journals/{id}`. It changes the note, the category or both in place, on any journal of the user, in one transaction (BR-09; TKT-15 adds `categoryId`, see below). With neither `note` nor `categoryId` (`{}` or a misspelled field) the answer is 400 `REQUIRED` on `note` and nothing changes; null or an empty string clears it. It is validated as on the other journal endpoints (trimmed, 140 characters at most, 400 `TOO_LONG`); a value that is not a string is 400 `INVALID`. No `Idempotency-Key`. A journal that is not the user's is 404 `NOT_FOUND`.

TKT-13 builds `GET /journals?accountId&envelopeId&type&from&to&q&qCategories&limit&cursor`; ADR-0043 adds `spentOn`: category codes with commas between them, or `none` for spending without one. It lists the EXPENSE journals and their reversals that BR-49 counts under them; an unknown code matches nothing. The response is `{ "items": [...], "nextCursor": "..." | null }`; each item has `id`, `type`, `occurredAt`, `note`, `postings`, `reversedAt`, `reversalOf`, `originalAmountMinor`, `originalCurrency` and `runningBalanceMinor`.

- The list is newest first (BR-45): `occurredAt`, then the time the journal was recorded, then a REVERSAL below the other journals of that instant, then id. A void therefore sits directly above the journal it voids, unless something else was recorded at the same `occurredAt` in between.
- Filters combine. With both `accountId` and `envelopeId`, one posting must match both. An `accountId` or `envelopeId` that is not the user's is 404 `NOT_FOUND`; archived ones can be listed. There is no category filter yet (FR-TXN-04 lists one; see D-85).
- `from` and `to` are calendar dates in the user's timezone, both inclusive; `to` before `from` is 400. `q` is trimmed and matched, ignoring case, anywhere in the note or in the place of a posting: institution, Wallet, Pocket and Budget with one space between them (ADR-0048). `qCategories` holds category codes with commas between them; a journal under one of them matches as well, and without `q` it does nothing. `limit` is 1 to 100 (default 20); another value, an unknown `type`, a `q` over 140 characters (the length of a note) or an unreadable `cursor` (over 256 characters, or not one that `nextCursor` gave) is 400 `INVALID` on that field. The cursor holds only a position, so the client repeats the filters with it.
- `accountId` on a Wallet covers its Pockets too, and each item then has `runningBalanceMinor`: the balance after that journal in list order, over the whole history and not only the filtered rows (BR-45). A backdated entry older than the money it spends shows a negative figure. Without `accountId` it is null. This is the account history of FR-ACC-03.
- Amended journals and the reversals their amendments posted are not listed; the newest journal of the chain carries the amount and currency of the first one (BR-07), otherwise both fields are null. A voided journal and its REVERSAL are both listed.

```json
// POST /allocations
{ "accountId": "uuid", "occurredAt": "...", "lines": [
  { "envelopeId": "uuid-food", "amountMinor": 1000000 },
  { "envelopeId": "uuid-savings", "amountMinor": 1500000 } ] }
```

```json
// POST /onboarding/complete
{
  "profile": { "locale": "id", "baseCurrency": "IDR", "timezone": "Asia/Jakarta",
               "incomeFrequency": "MONTHLY", "incomeAnchor": "2026-12-25" },
  "accounts": [
    { "clientRef": "a1", "institutionCode": "jago", "institutionName": "Bank Jago", "type": "BANK",
      "name": "Jago", "currency": "IDR", "isBudgeted": true, "openingBalanceMinor": 0 },
    { "clientRef": "a1p", "parentRef": "a1", "name": "Utama", "openingBalanceMinor": 3000000 },
    { "clientRef": "a2", "institutionCode": "bybit", "institutionName": "Bybit", "type": "EWALLET",
      "name": "Spot", "currency": "USD", "isBudgeted": false, "openingBalanceMinor": 25000 } ],
  "envelopes": [
    { "clientRef": "e1", "name": "Makan", "kind": "NEEDS", "icon": "fork",
      "budgetPeriod": "DAILY", "budgetLimitMinor": 50000 },
    { "clientRef": "e2", "name": "Dana Darurat", "kind": "SAVINGS", "icon": "shield",
      "targetMinor": 6000000, "targetDate": "2027-06-30" } ],
  "allocations": [
    { "accountRef": "a1p", "envelopeRef": "e1", "amountMinor": 1000000 },
    { "accountRef": "a1p", "envelopeRef": "e2", "amountMinor": 1500000 } ],
  "assets": [],
  "recurringItems": [
    { "name": "Listrik", "accountRef": "a1p", "envelopeRef": "e1", "amountMinor": 300000, "dueDay": 20 } ]
}
```

TKT-07 builds the backend of onboarding: `GET /onboarding/catalog`, the `institutionCode` check, `PATCH /me` and `POST /onboarding/complete`. The three endpoints are open to a user who has not finished setup (no `ONBOARDING_REQUIRED`).

- **Catalog.** `GET /onboarding/catalog` returns `institutions` (`code`, `name`, `type` BANK, EWALLET or CASH, default `currency`, default `budgeted`; 29 entries from `apps/api/internal/catalog/catalog.json`) and `currencies` (`IDR`, `USD`). It carries no card art, colours or monograms; the app keeps those locally (D-75 item 1). Brokers and exchanges are `budgeted: false`. An `institutionCode` on `POST /accounts`, on `PATCH /accounts/{id}` and in `POST /onboarding/complete` must be a catalog code (exact, lower-case); anything else is 400 `VALIDATION_FAILED` with `institutionCode` `UNKNOWN`. A custom institution sends `institutionName` without a code.
- **`PATCH /me`.** The fields are `displayName`, `locale`, `timezone`, `incomeFrequency` and `incomeAnchor`; only the fields present change and an explicit `null` counts as absent. `displayName` is trimmed and has 1 to 60 runes (`REQUIRED` or `TOO_LONG`); `locale` is `id` or `en`; `timezone` is an IANA name; a frequency other than DAILY needs an anchor in the request or already stored (`incomeAnchor` `REQUIRED`), and DAILY clears the anchor. The base currency, the ratio and show ratio card are not patchable here. It takes the user-row lock `NO KEY UPDATE`, as account create does, so it serialises with `complete` and loses no write.
- **`POST /onboarding/complete`.** All or nothing in the transaction `Idempotency-Key` opens: a missing key is 428 `IDEMPOTENCY_KEY_REQUIRED`, the all-zero UUID is 400 `VALIDATION_FAILED` on `Idempotency-Key`, a stored key is answered before the body is validated (replaying the first 201, even though the user is onboarded by then), and the same key with another body is 422 `IDEMPOTENCY_KEY_REUSED`. Order inside the transaction: lock the user row; a user who is already onboarded gets 409 `ONBOARDING_ALREADY_COMPLETED` and nothing changes; write the profile (locale, base currency, timezone, income schedule); create Wallets, then Pockets, in request order, each with its own `OPENING_BALANCE` journal when `openingBalanceMinor` is above zero; create Budgets; one `ALLOCATION` journal per allocation account, moving Free Funds into the Budget cells; set `is_onboarded`.
- **`POST /onboarding/sample`** (TKT-31, D-93). The demo user's "Use sample data" (FR-ONB-14): the same transaction as `complete`, then about 200 journals over five months, five bills, nine assets and three member cards (ADR-0038), each through its own package. No body; `Idempotency-Key` as `complete` (a replay answers the stored 201). A user who is not a demo user is 403 `DEMO_ONLY`; an onboarded one is 409 `ONBOARDING_ALREADY_COMPLETED`. The answer is the `OnboardingResult` of `complete`.
  - **Request.** `profile` needs `locale`, `baseCurrency` (`IDR` or `USD`) and `incomeFrequency`, plus `incomeAnchor` unless DAILY. `timezone` is optional; when absent the stored value (default `Asia/Jakarta`) stays (D-75 item 5). `cardDesign` on a Wallet entry is the card art picked during setup (ADR-0034), with the format of `PATCH /accounts/{id}`. `clientRef` names an entry inside this request and must be unique among accounts and, separately, among Budgets. A Pocket entry has `parentRef`, the `clientRef` of an earlier Wallet entry, and sends only `name` and `openingBalanceMinor`; the other Wallet fields on a Pocket are `NOT_ALLOWED`. A Wallet that gets Pockets in the same request sends `openingBalanceMinor` 0; any other value is 400 `NOT_ALLOWED` on `accounts[i].openingBalanceMinor`, because the Pocket takes over its Wallet's money (D-75 item 9). Amounts are 0 to 999,999,999,999 (opening balance) and 1 to 999,999,999,999 (allocation). `assets` must be empty or absent: anything in it is 400 `NOT_ALLOWED`. Each `recurringItems` entry is a Bill with a due day: `name`, `accountRef` (a budgeted Pocket, or a budgeted Wallet without Pockets), `envelopeRef`, `amountMinor` and `dueDay` (1 to 31). It becomes a monthly expense item in the same transaction, first due on the next such day in the user's timezone (a shorter month clamps to its last day), and counts toward the item limit (BR-41, 409 `LIMIT_REACHED`). An allocation account is a budgeted Pocket, or a budgeted Wallet without Pockets; an allocation larger than the account's Free Funds cell is 409 `INSUFFICIENT_FUNDS` (D-75 item 4).
  - **Response.** 201 `OnboardingResult`: `isOnboarded` true, `accounts` and `envelopes`, each a list of `{clientRef, id}` in request order, so the client maps its drafts to server ids.
  - **Field errors.** 400 `VALIDATION_FAILED` lists every problem at once, and `field` points into the request (`accounts[2].parentRef`, `allocations[0].envelopeRef`, `profile.incomeAnchor`, `envelopes[1].budgetLimitMinor`). The codes added by this endpoint: `UNKNOWN` (an `institutionCode` that is not in the catalog, a `parentRef` or `accountRef` or `envelopeRef` that names nothing earlier or listed, a `parentRef` that comes later in the list), `DUPLICATE` (a `clientRef` used twice, or the same account and Budget pair in two allocations), `NOT_A_WALLET` (`parentRef` names a Pocket), `NOT_BUDGETED` (an allocation to a tracking account), `HAS_POCKETS` (an allocation to a Wallet that has Pockets, INV-9) and `NOT_ALLOWED` (a Wallet field on a Pocket, an opening balance on a Wallet that gets Pockets, non-empty `assets`). `REQUIRED`, `INVALID`, `TOO_SHORT` and `TOO_LONG` keep their meaning from the other endpoints.
  - **Other errors.** 409 `LIMIT_REACHED` (more than 40 accounts, Pockets included, or 30 Budgets; demo users 20 and 15, BR-41), 409 `NAME_TAKEN` (two active Wallets with one name, two Pockets with one name under one Wallet, or a duplicate Budget name), 400 `CURRENCY_MISMATCH` (a budgeted Wallet not in the base currency), 409 `INSUFFICIENT_FUNDS`, 409 `ONBOARDING_ALREADY_COMPLETED`, 401 `UNAUTHENTICATED`. Whatever the error, no account, Budget, journal or profile change is saved and `is_onboarded` stays false.
  - **Locks.** Idempotency key (advisory), the user row, then the account rows; Budgets are read after the accounts and cells are never locked on their own. The accounts of one request are rows this transaction inserted, so locking them waits for no one.

```json
// GET /budget/current   (Bearer, onboarded; 200)
{
  "period": { "start": "2026-11-25", "end": "2026-12-24", "frequency": "MONTHLY" },
  "freeFundsTotalMinor": 500000,
  "safeToSpendPerDayMinor": 65909,
  "projection": { "expectedLeftMinor": 1450000 },
  "envelopes": [
    { "id": "uuid", "name": "Makan", "kind": "NEEDS", "totalMinor": 950000,
      "window": { "period": "DAILY", "start": "2026-12-03", "end": "2026-12-03" },
      "limitMinor": 50000, "spentMinor": 20000, "remainingMinor": 30000,
      "overspentCells": [], "requiredPerPeriodMinor": null } ],
  "currency": "IDR"
}
```

TKT-15 builds categories and allocations.

- **Categories (BR-09, BR-10).** `GET /onboarding/catalog` also returns `categories`: `[{ "id", "code", "type": "EXPENSE | INCOME", "icon" }]`, EXPENSE first, in display order; clients localize the name by `code`. `categoryId` (nullable uuid) is accepted on `POST /journals/income` (an INCOME category) and `POST /journals/expense` (an EXPENSE category; without one, an expense on a Budget takes the Budget's `defaultCategoryId`, Free Funds has none), is returned by `GET /journals/{id}` and every `JournalDetail`, and may be set on `POST /journals/{id}/amend` (INCOME and EXPENSE only; without it the new journal keeps the original's category). A REVERSAL copies the category of the journal it voids. An unknown id is 400 `VALIDATION_FAILED` with `UNKNOWN` on `categoryId`, one of the other type `WRONG_TYPE`, and any category on another type `NOT_ALLOWED`. `PATCH /journals/{id}` sets or clears (null) it on INCOME and EXPENSE journals only; a refused category leaves the note unchanged. A REVERSAL takes no category edit (400 `NOT_ALLOWED`, set or null), and a journal that is already voided or was replaced by an amendment is 409 `NOT_REVERSIBLE` for a category edit, so a journal and its reversal keep the same category; its note can still be changed. `defaultCategoryId` on `POST /envelopes` and `PATCH /envelopes/{id}` (null clears it) must be an EXPENSE category (`defaultCategoryId`: `UNKNOWN`, `WRONG_TYPE`); Free Funds takes none (409 `SYSTEM_ENVELOPE`). Each has a `parent` code since ADR-0073, null for a whole one; the parts follow it. `spentOn`, `earnedOn` and `qCategories` with a whole category match its parts too. `POST /onboarding/complete` takes `categoryCode` for a Budget (400 `UNKNOWN`, `WRONG_TYPE`) and `targetParts` for a goal.
- **`POST /allocations`** (FR-TRF-06) takes `{ "accountId", "occurredAt"?, "lines": [{ "envelopeId", "amountMinor" }] }` and answers 201 with the `JournalDetail` of the ALLOCATION: one negative posting on the account's Free Funds cell for the total and one positive posting per line (BR-04); the account balance does not change. `Idempotency-Key` is required (428 without; replay, 422 `IDEMPOTENCY_KEY_REUSED` as for the other journal endpoints). `occurredAt` defaults to now and otherwise follows BR-05. A total above the Free Funds cell of that account is 409 `INSUFFICIENT_FUNDS` and nothing is written, also when two requests race. Field errors (400 `VALIDATION_FAILED`, `field` as `lines[1].envelopeId`): `lines` `INVALID` (not 1 to 30 lines), `amountMinor` `INVALID` (1 to 999,999,999,999), `envelopeId` `REQUIRED`, `DUPLICATE` (a Budget twice) and `NOT_ALLOWED` (Free Funds). Also 404 `NOT_FOUND` (account or Budget not the user's), 409 `ARCHIVED`, 409 `ACCOUNT_HAS_POCKETS`, 400 `ENVELOPE_NOT_ALLOWED` (tracking account), 409 `LIMIT_REACHED` (demo, BR-41). A voided allocation gives the money back; the cell of a Budget that has spent it goes negative and warns, as for any void (BR-06).
- **`GET /allocations/last?accountId=`** (FR-TRF-07) answers `{ "journalId", "occurredAt", "lines": [{ "envelopeId", "amountMinor" }] }` for the newest allocation of that account that is not voided (by `occurredAt`, then creation; an amended one counts through its newest version); Budgets archived since are left out. An account without one is 200 `{ "lines": [] }`, not 404. `accountId` missing or not a uuid is 400; not the user's is 404.
- **`GET /allocations/shortfalls?accountId=`** (FR-TRF-08) answers `{ "items": [{ "envelopeId", "suggestedMinor", "basis": "LIMIT | TARGET" }] }`, one per active Budget that lacks something, in Budget order. `LIMIT`: a Budget with a limit gets `remainingMinor` (BR-25) less what its cell on this account holds, when positive. `TARGET`: a Budget without a limit but with a target date gets `requiredPerPeriodMinor` (BR-29), not reduced by money already set aside this period. Nothing is capped by Free Funds and Free Funds is not looked at: the client compares the total with it. An overspent Budget (`remainingMinor` below zero), one without limit or date, and one already covered are left out. A tracking account has no cells, so its list is empty. `accountId` as for `last`.

TKT-14 builds `GET /budget/current` and the period figures of every Envelope. Nothing is stored: all of it comes from the pay cycle, the timezone and today (FR-BUD-02).

- `envelopes` holds the active Budgets without Free Funds, in the order of `GET /envelopes`. `overspentCells` is a list of `{ "accountId", "balanceMinor" }` below zero. `totalMinor` counts budgeted, active accounts (BR-26).
- `window` is the limit window (BR-23). A Budget without a limit (`period` `NONE`), Free Funds included, counts its spending over the income period and has null `limitMinor` and `remainingMinor`.
- `spentMinor` is BR-24: expenses by the local day of `occurredAt`; a voided expense cancels out, an amended one counts once, transfers do not count.
- `requiredPerPeriodMinor` is BR-29, set on active Budgets with a target date. It is computed from the total at the start of the income period, so it stays the same while money is moved in or out during the period.
- `safeToSpendPerDayMinor` is BR-46 and `projection.expectedLeftMinor` is BR-31. Since TKT-16 both count the active recurring items on active budgeted accounts: `projection.incomeDueMinor` and `billsDueMinor` are the INCOME occurrences due from today to the period end and the EXPENSE occurrences that are overdue or due on or before it (every occurrence counts, so a weekly bill counts once per week left in the period). `expectedLeftMinor` is the balances of budgeted accounts plus `incomeDueMinor` minus `billsDueMinor`; the safe-to-spend pool leaves out the Free Funds of a Pocket that holds money for a goal and none for a NEEDS or WANTS Budget (`freeFundsTotalMinor` and `expectedLeftMinor` keep them, ADR-0065), loses `billsDueMinor` and is floored at zero, and income is not added to it before it lands (D-86).

TKT-16 builds the recurring items (FR-REC-01 to 03).

- **`GET /recurring-items`** answers `{ "items": [RecurringItem], "currency", "monthlyTotalMinor", "monthlyTotalExcludesForeign" }`. Active items come first, ordered by `nextDueDate`, then paused ones. `RecurringItem` is `{ id, kind (EXPENSE | INCOME), name, amountMinor, currency, accountId, envelopeId, categoryId, cycle, anchorDate, nextDueDate, daysUntilDue, monthlyEquivalentMinor, isActive, note, lastSettledAt, createdAt }`. `daysUntilDue` counts from today in the user's timezone (negative when overdue) and is null when paused; `monthlyEquivalentMinor` is BR-34 and is null for an item whose currency is not the base currency. `monthlyTotalMinor` adds the equivalents of the active EXPENSE items in the base currency; an active EXPENSE item in another currency is left out and sets `monthlyTotalExcludesForeign` (exchange rates arrive with TKT-19, D-86).
- **`POST /recurring-items`** takes `{ kind, name, amountMinor, accountId, envelopeId?, categoryId?, cycle, anchorDate, note? }` and answers 201 with the item. The currency is the account's; `nextDueDate` starts at `anchorDate` (BR-36). Field errors (400 `VALIDATION_FAILED`): `name` `REQUIRED`, `TOO_LONG` (60) or `INVALID`; `kind` and `cycle` `REQUIRED` or `INVALID`; `amountMinor` `INVALID` (1 to 999,999,999,999); `anchorDate` `REQUIRED`, or `INVALID` when more than 366 days before today; `note` `TOO_LONG` (140) or `INVALID`; `envelopeId` `NOT_ALLOWED` on an INCOME; `categoryId` `UNKNOWN` or `WRONG_TYPE` against the item's kind (BR-10, `category.Check`). Also 404 `NOT_FOUND` (account or Budget not the user's), 400 `ENVELOPE_NOT_ALLOWED` (a Budget on a tracking account), 409 `ARCHIVED` (account or Budget), 409 `ACCOUNT_HAS_POCKETS`, 409 `LIMIT_REACHED` (50 items, demo 25, paused ones count; checked under the user row lock, BR-41, BR-48).
- **`PATCH /recurring-items/{id}`** takes any of `name`, `amountMinor`, `accountId`, `envelopeId` (null clears), `categoryId` (null clears), `cycle`, `anchorDate`, `note` (null clears), `isActive`, and answers 200 with the item; the kind never changes. Pausing keeps `nextDueDate`; resuming, or a new `anchorDate` or `cycle`, moves it to the first occurrence on or after today (BR-37). Field errors as on create; an `accountId` in another currency is 400 `CURRENCY_MISMATCH`; 404 for another user's item.
- **`DELETE /recurring-items/{id}`** answers 204; the journals it settled stay and their `recurringItemId` becomes null. 404 for another user's item.
- **`POST /recurring-items/{id}/settle`** takes an optional `{ amountMinor?, occurredAt? }` (defaults: the item's amount, now; BR-05 and the amount range as for income and expense) and answers 201 with the `JournalDetail`, whose `recurringItemId` is the item's. It writes an EXPENSE (or INCOME) on the item's account, Budget (Free Funds when none) and category through the ledger and sets `nextDueDate` to the next occurrence after the stored one, `lastSettledAt` to now, in the same transaction. A late item advances one occurrence per settle, so the missed ones stay visible. `Idempotency-Key` is required (428; replay; 422 `IDEMPOTENCY_KEY_REUSED`). Errors: 404 `NOT_FOUND`, 409 `RECURRING_PAUSED`, 409 `INSUFFICIENT_FUNDS` (the item stays as it was), 409 `VERSION_CONFLICT` (the item was edited, or settled by another request, between the read and the lock; nothing is written and the client reloads), plus the errors of income and expense. The mobile "Mark as received" opens Allocate income afterwards (client side). `JournalDetail` has the new field `recurringItemId` (null for any other journal and after the item is deleted).
- **`GET /reports/summary?displayCurrency=`** answers `{ currency, period {start, end}, netWorthMinor, periodInflowMinor, periodOutflowMinor, freeFundsTotalMinor, approximated, foreignCurrencyExcluded, excludedJournalCount }`. `netWorthMinor` adds the balances of the active accounts in `displayCurrency`, budgeted and tracking, leaf accounts only (a Wallet with Pockets holds nothing itself, so no Pocket is counted twice); assets and debts join it with TKT-20. Inflow and outflow are INCOME and EXPENSE journals of the income period that holds today (BR-21) by local date (BR-20); a REVERSAL counts under the type of its original and keeps its date, so a voided journal nets to zero in its own period (BR-24) and an amend chain counts once. Transfers, allocations, adjustments and opening balances are no flow (BR-35). `freeFundsTotalMinor` is Free Funds on budgeted, active accounts. An INCOME or EXPENSE journal in a currency other than `displayCurrency` is converted on its own with BR-28 at the rate of its local date (BR-35, D-95): `approximated` is true when at least one counted journal used a rate dated after its own day (the oldest stored rate). With no rate stored the journal is left out: `foreignCurrencyExcluded` is true and `excludedJournalCount` counts the live ones in the range (D-81). Net worth and Free Funds convert each account in another currency at the latest rate (BR-32); an account that holds money with no rate stored is left out and sets `foreignCurrencyExcluded`. `displayCurrency` is `IDR` or `USD` (empty means the base currency); any other code is 400 `VALIDATION_FAILED`, field `displayCurrency` code `UNSUPPORTED`. Cashflow and ratio have no such parameter and answer in the base currency.
- **`GET /reports/cashflow?from&to&granularity`** (`from` and `to` required local dates, both included; `granularity` `day`, `week` or `month`) answers `{ currency, granularity, from, to, series [{ start, inflowMinor, outflowMinor, netMinor }], approximated, foreignCurrencyExcluded, excludedJournalCount }`. The series holds every bucket from the one of `from` to the one of `to`, zero when empty, so no history is `[0, 0, ...]` and never null. `start` is the day, the Monday of the week or the 1st of the month; the first bucket may start before `from` and counts only days inside the range. Field errors (400 `VALIDATION_FAILED`): `to` `BEFORE_FROM`, `to` `RANGE_TOO_LONG` (more than 366 days), `granularity` `INVALID`; a missing or malformed `from`, `to` or `granularity` is 400 as for any parameter.
- **`GET /reports/ratio`** answers `{ currency, period, kinds [{ kind, spentMinor, shareTenths, targetPercent }], unassignedMinor, approximated, foreignCurrencyExcluded, excludedJournalCount }` (BR-39). `kinds` is always NEEDS, WANTS, SAVINGS; `spentMinor` is the net spending of the income period on that kind (voids netted out), and on SAVINGS what was set aside: the net moved into SAVINGS Budgets, expenses from them left out, never below zero (ADR-0065); `shareTenths` is its part of the three together in tenths of a percent (333 is 33.3%) in integer math, rounded half to even, and 0 when nothing was spent or set aside; `targetPercent` is the user's ratio. Spending from Free Funds or a tracking account, and spending in another currency (converted as in the summary, BR-35), is `unassignedMinor` and no part of the shares. The data is returned whatever `showRatioCard` says. FR-RPT-03 and FR-RPT-04 are cut (D-66): `spending-by-envelope`, `spending-by-category` and `calendar` are not built.

TKT-21 builds the backend of member cards (`GET /cards`, `POST /cards`, `PATCH /cards/{id}`, `DELETE /cards/{id}`; all need a Bearer token and an onboarded user). The app renders the code itself, so there is no image endpoint.

```json
// POST /cards   (201; the same object comes back from GET /cards in "items", and from PATCH)
{ "name": "Alfamart", "cardNumber": "4006381333931", "codeFormat": "EAN13", "color": "#0050A0", "note": "member sejak 2020" }
// 201
{ "id": "uuid", "name": "Alfamart", "cardNumber": "4006381333931", "cardNumberLast4": "3931", "codeFormat": "EAN13",
  "color": "#0050A0", "note": "member sejak 2020", "isFavorite": false, "sortOrder": 0,
  "createdAt": "...", "updatedAt": "..." }
```

- **Fields.** `name` and `cardNumber` are required on create; `codeFormat` defaults to `QR` and `color` to `#14160F`. A `note` of only spaces is stored as null. `PATCH` takes any of `name`, `cardNumber`, `codeFormat`, `color`, `note`, `isFavorite`, `sortOrder`; `note` sent as `""` clears it. A new card goes last in the manual order and is not a favorite. Cards carry no `version`: a PATCH is last write wins.
- **BR-40.** The number is trimmed, then checked per format on the state the card will have after the request: a `PATCH` that changes only `codeFormat` checks the stored number, one that changes only `cardNumber` checks the stored format. 400 `VALIDATION_FAILED` with `cardNumber` and `REQUIRED`, `TOO_LONG` (over 64) or `INVALID`; `codeFormat` and `color` with `INVALID`; `name` (60) and `note` (140) with `REQUIRED` or `TOO_LONG`. The error never repeats the number.
- **Plaintext.** Every card the owner receives, list included, carries `cardNumber` in plaintext, because the app renders the code and caches the list for offline use (FR-CRD-02). `cardNumberLast4` is for masked display. At rest only the AES-256-GCM blob and the last four characters exist (FR-CRD-06, D-83); the number is not written to logs or error bodies.
- **Order.** Favorites first, then `sortOrder`, then creation time.
- **Delete.** Soft delete, 204; the card disappears from every endpoint and no longer counts toward the limit. Another user's id, an unknown id and an already deleted card are all 404 `NOT_FOUND`.
- **Limit.** 409 `LIMIT_REACHED` at 50 active cards, 25 for a demo user (BR-41). The check runs under a `FOR NO KEY UPDATE` lock on the user row, as for accounts and Budgets.

### 9.4 Error codes

| HTTP | code | When |
| --- | --- | --- |
| 400 | VALIDATION_FAILED | field errors |
| 400 | SAME_SOURCE_AND_TARGET | same account on `/transfers/account`, or the same Budget on `/transfers/envelope` |
| 400 | ENVELOPE_NOT_ALLOWED | envelope given for a tracking account |
| 400 | ENVELOPE_REQUIRED | reserved; `POST /allocations` answers a line without `envelopeId` as 400 `VALIDATION_FAILED` with `REQUIRED` on `lines[i].envelopeId` (D-85) |
| 400 | CURRENCY_MISMATCH | same-currency transfer with different currencies, or budgeted account not in base currency |
| 400 | SAME_CURRENCY | `POST /transfers/fx` between two accounts of one currency (use `/transfers/account`) |
| 400 | SOURCE_NOT_SUPPORTED | source other than MANUAL |
| 401 | UNAUTHENTICATED | missing or invalid access token |
| 401 | INVALID_CREDENTIALS | login failure (generic) |
| 401 | REFRESH_REUSED | rotated refresh token used; family revoked |
| 401 | OTP_INVALID | wrong, expired, used or locked OTP, or unknown email (same body) |
| 403 | ONBOARDING_REQUIRED | domain endpoint before onboarding |
| 403 | FORBIDDEN | role check failed, or the web cookie guard failed (missing `X-Requested-With: simpul` or wrong `Origin` on `/auth/refresh` and `/auth/logout`) |
| 403 | DEMO_RESTRICTED | demo user calls password or delete endpoints |
| 403 | DEMO_ONLY | `POST /onboarding/sample` by a user who is not a demo user |
| 404 | NOT_FOUND | unknown or not owned |
| 405 | METHOD_NOT_ALLOWED | known path, wrong HTTP method |
| 409 | INSUFFICIENT_FUNDS | account would go below zero |
| 409 | ALREADY_REVERSED | journal reversed before |
| 409 | NOT_REVERSIBLE | reverse of a REVERSAL or OPENING_BALANCE; amend of any type other than INCOME, EXPENSE, ENVELOPE_TRANSFER, ACCOUNT_TRANSFER, FX_TRANSFER or ALLOCATION; reverse or amend where an account changed `isBudgeted` since the journal was written |
| 409 | ACCOUNT_NOT_EMPTY | archive or budgeted toggle with a non-zero balance or cells |
| 409 | ACCOUNT_HAS_POCKETS | income or expense on a Wallet that has active Pockets; post to one of them (INV-9) |
| 409 | ENVELOPE_NOT_EMPTY | archive envelope with non-zero cells |
| 409 | ARCHIVED | posting to, or changing, an archived account or envelope |
| 409 | SYSTEM_ENVELOPE | change to Free Funds that is not allowed |
| 409 | NAME_TAKEN | duplicate active name |
| 409 | LIMIT_REACHED | per-user limit (BR-41) |
| 409 | RECURRING_PAUSED | settle of a paused recurring item |
| 409 | VERSION_CONFLICT | stale version; also a settle of a recurring item that changed or was settled by another request meanwhile |
| 409 | ONBOARDING_ALREADY_COMPLETED | `POST /onboarding/complete` or `POST /onboarding/sample` for a user who is already onboarded (a replay with the stored key is the first 201 instead); nothing changes |
| 409 | EMAIL_TAKEN | register with an existing email (shown generically in UI) |
| 422 | IDEMPOTENCY_KEY_REUSED | same key, different payload |
| 428 | IDEMPOTENCY_KEY_REQUIRED | missing header |
| 429 | RATE_LIMITED | rate limit; the app says how long to wait when `Retry-After` is there, else to try again later |
| 500 | INTERNAL | unexpected server error; details are logged with the requestId, never returned |
| 503 | FX_UNAVAILABLE | no reference rate stored yet and one is needed |
| 503 | NOT_READY | /health/ready when the database does not answer within 2 seconds |

Field errors (`errors[]` on 400 `VALIDATION_FAILED`) carry `field` and one of the codes `REQUIRED`, `INVALID`, `TOO_SHORT`, `TOO_LONG`, `TOO_COMMON`, `NOT_ALLOWED` (the field may not be sent for this resource, e.g. a Pocket's currency), `UNCHANGED` (the value equals the current one), `NOT_A_WALLET` (`parentAccountId` names a Pocket, not a Wallet); a missing or invalid `X-Client` header is reported as field `X-Client`, code `INVALID`. Clients must tolerate unknown codes.

### 9.5 Contract governance

The OpenAPI file changes first, in the same PR as the code. CI regenerates the Go server interfaces and the Dart client and fails if the committed generated code differs. oasdiff fails the build on breaking changes unless the PR is labelled `breaking` and bumps the API version.
