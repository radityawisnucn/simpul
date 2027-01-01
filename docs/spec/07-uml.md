<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 7. UML

### 7.1 Domain class diagram

```mermaid
classDiagram
  class User {
    uuid id
    string email
    string displayName
    Role role
    string locale
    Currency baseCurrency
    string timezone
    IncomeFrequency incomeFrequency
    date incomeAnchor
    int ratioNeeds
    int ratioWants
    int ratioSavings
    bool isOnboarded
    bool isDemo
  }
  class Account {
    uuid id
    string name
    AccountType type
    string institutionCode
    string institutionName
    Currency currency
    bool isBudgeted
    long balanceMinor
    bool isArchived
  }
  class Envelope {
    uuid id
    string name
    EnvelopeKind kind
    bool isSystem
    BudgetPeriod budgetPeriod
    long budgetLimitMinor
    long targetMinor
    date targetDate
    GoalPart[] targetParts
    bool isArchived
  }
  class Cell {
    uuid accountId
    uuid envelopeId
    long balanceMinor
  }
  class JournalEntry {
    uuid id
    JournalType type
    datetime occurredAt
    string note
    decimal fxRate
    uuid reversalOf
    uuid amendsId
    datetime reversedAt
  }
  class Posting {
    long id
    uuid accountId
    uuid envelopeId
    long amountMinor
    Currency currency
  }
  class Category {
    string code
    CategoryType type
  }
  class RecurringItem {
    RecurringKind kind
    string name
    long amountMinor
    Cycle cycle
    date anchorDate
    date nextDueDate
    bool isActive
  }
  class Asset {
    AssetClass assetClass
    string name
    decimal quantity
    decimal avgBuyPrice
    decimal currentPrice
    Currency quoteCurrency
  }
  class MemberCard {
    string name
    bytes cardNumberEnc
    string last4
    CodeFormat codeFormat
    bool isFavorite
  }
  class FxRate {
    Currency base
    Currency quote
    decimal rate
    date rateDate
    string source
  }
  User "1" --> "*" Account
  User "1" --> "*" Envelope
  Account "1" --> "*" Cell
  Envelope "1" --> "*" Cell
  User "1" --> "*" JournalEntry
  JournalEntry "1" --> "1..*" Posting
  Posting "*" --> "1" Account
  Posting "*" --> "0..1" Envelope
  JournalEntry "*" --> "0..1" Category
  User "1" --> "*" RecurringItem
  RecurringItem "*" --> "1" Account
  User "1" --> "*" Asset
  User "1" --> "*" MemberCard
```

Note: INCOME, EXPENSE, ADJUSTMENT, OPENING_BALANCE and ASSET_SALE journals have exactly 1 posting (the other side is outside the system); transfers and FX transfers have exactly 2; allocations have 2 or more; reversals mirror the original.

### 7.2 Sequence: record an expense

```mermaid
sequenceDiagram
  participant App
  participant H as Handler
  participant I as Idempotency
  participant L as LedgerService
  participant DB as PostgreSQL
  App->>H: POST /journals/expense (Idempotency-Key K)
  H->>I: lookup (user, K)
  alt key exists, same hash
    I-->>H: stored response
    H-->>App: replay 201
  else new key
    H->>L: RecordExpense(cmd)
    L->>DB: BEGIN
    L->>DB: SELECT account FOR UPDATE
    L->>L: check owner, active, balance >= amount
    L->>DB: INSERT journal_entries
    L->>DB: INSERT postings (account, envelope, -amount)
    L->>DB: UPDATE accounts balance
    L->>DB: UPSERT account_envelope_balances
    L->>DB: INSERT idempotency_keys (hash, response)
    L->>DB: COMMIT
    L-->>H: result + warnings
    H-->>App: 201
  end
```

The idempotency row is written inside the same transaction as the journal, so a crash cannot leave one without the other.

### 7.3 Sequence: account transfer with envelopes

```mermaid
sequenceDiagram
  participant App
  participant L as LedgerService
  participant DB as PostgreSQL
  App->>L: transfer Jago·Food -> BCA·Food 200,000 (key K)
  L->>DB: BEGIN
  L->>DB: SELECT accounts WHERE id IN (a,b) ORDER BY id FOR UPDATE
  L->>L: same currency, both active, Jago balance >= 200,000
  L->>DB: INSERT journal ACCOUNT_TRANSFER
  L->>DB: INSERT posting (Jago, Food, -200,000)
  L->>DB: INSERT posting (BCA, Food, +200,000)
  L->>DB: UPDATE both accounts and both cells
  L->>DB: INSERT idempotency row
  L->>DB: COMMIT
```

### 7.4 Sequence: FX transfer

```mermaid
sequenceDiagram
  participant App
  participant L as LedgerService
  participant F as FxService
  participant DB as PostgreSQL
  App->>F: GET /fx/latest
  F-->>App: USD->IDR 18,412 (2026-12-02)
  App->>App: prefill in-amount 100.48 USD, user edits to 100.00
  App->>L: POST /transfers/account {out 1,850,000 IDR from BCA·FreeFunds, in 10,000 USD cents to Bybit}
  L->>DB: BEGIN, lock BCA and Bybit in id order
  L->>L: implied rate = 1,850,000 / 100.00 = 18,500, compare with reference, deviation 0.48%
  L->>DB: INSERT journal FX_TRANSFER fx_rate 18500
  L->>DB: INSERT posting (BCA, FreeFunds, -1,850,000 IDR)
  L->>DB: INSERT posting (Bybit, null, +10,000 USD)
  L->>DB: UPDATE balances, COMMIT
```

### 7.5 Sequence: onboarding complete

```mermaid
sequenceDiagram
  participant App
  participant O as OnboardingService
  participant L as LedgerService
  participant DB as PostgreSQL
  App->>O: POST /onboarding/complete (full draft, key K)
  O->>DB: BEGIN, advisory lock on key K
  O->>O: K stored? replay the first 201 (same body) or 422 IDEMPOTENCY_KEY_REUSED
  O->>O: validate whole draft (assets must be empty)
  O->>DB: LockUserForAccountLimit (SELECT user FOR NO KEY UPDATE, never FOR UPDATE, BR-48)
  O->>O: is_onboarded already true? 409 ONBOARDING_ALREADY_COMPLETED
  O->>DB: UPDATE users (locale, currency, timezone, income)
  O->>DB: INSERT Wallets, then Pockets, each with its OpeningBalance journal when balance > 0
  O->>DB: INSERT envelopes (Free Funds exists since registration)
  O->>L: one ALLOCATION journal per allocation account (lock its account tree first)
  O->>DB: UPDATE users SET is_onboarded = true
  O->>DB: INSERT idempotency row, COMMIT
```

### 7.6 Sequence: amend (Edit)

```mermaid
sequenceDiagram
  participant App
  participant L as LedgerService
  participant DB as PostgreSQL
  App->>L: POST /journals/{id}/amend {new amount, account, envelope, ...} (key K)
  L->>DB: BEGIN, load original, lock all accounts of original and new in id order
  L->>L: original not reversed, type amendable
  L->>DB: INSERT REVERSAL (reversal_of = id, occurred_at = original occurred_at), mirrored postings
  L->>DB: UPDATE original reversed_at = now()
  L->>DB: INSERT new journal (amends_id = id) and postings
  L->>L: every touched account balance >= 0 else rollback 409
  L->>DB: UPDATE balances, idempotency row, COMMIT
```

### 7.7 Sequence: settle a recurring item

```mermaid
sequenceDiagram
  participant App
  participant R as RecurringService
  participant L as LedgerService
  participant DB as PostgreSQL
  App->>R: POST /recurring-items/{id}/settle {amount, occurredAt} (key K)
  R->>DB: BEGIN, SELECT recurring item FOR UPDATE
  R->>L: RecordExpense or RecordIncome (recurring_item_id set)
  R->>R: next_due_date = advance(anchor, cycle, n+1)
  R->>DB: UPDATE recurring item, idempotency row, COMMIT
  R-->>App: 201 journal + new next due date
```

### 7.8 State diagrams

```mermaid
stateDiagram-v2
  [*] --> Active: journal created
  Active --> Reversed: reverse or amend
  Reversed --> [*]
  note right of Reversed: REVERSAL journals are created Active and can never be reversed
```

```mermaid
stateDiagram-v2
  [*] --> Active
  Active --> Paused: pause
  Paused --> Active: resume (next due recomputed to first date >= today)
  Active --> Active: settle (next due + 1 cycle)
  Active --> Deleted
  Paused --> Deleted
  Deleted --> [*]
```

```mermaid
stateDiagram-v2
  [*] --> DemoNotOnboarded: POST auth demo
  DemoNotOnboarded --> DemoOnboarded: onboarding complete
  DemoNotOnboarded --> Purged: 24 h passed
  DemoOnboarded --> Purged: 24 h passed
  Purged --> [*]
```

```mermaid
stateDiagram-v2
  [*] --> Issued
  Issued --> Rotated: refresh used
  Rotated --> FamilyRevoked: rotated token reused
  Issued --> FamilyRevoked: logout or password reset
  Issued --> Expired: 30 days
  FamilyRevoked --> [*]
  Expired --> [*]
```

### 7.9 Use case diagram

Mermaid has no UML use case diagram, so it is drawn as a flowchart: a rectangle is an actor, a stadium shape is a use case, the big box is the system boundary, a dotted arrow is «include» or «extend». Actor generalisation: Demo user and Admin are both a User; a demo user cannot change the password or delete the account (DEMO_RESTRICTED).

```mermaid
flowchart LR
  G[Guest]
  U[User]
  DM[Demo user]
  AD[Admin]
  SC[Scheduler]
  GO[Google OAuth]
  EM[Resend email]
  FX[Frankfurter]

  DM -->|is a| U
  AD -->|is a| U

  subgraph SYS[Simpul]
    subgraph AUTH[Auth]
      UC01([UC-01 Register with email])
      UC02([UC-02 Log in with email])
      UC03([UC-03 Sign in with Google])
      UC04([UC-04 Try without an account])
      UC05([UC-05 Reset password with OTP])
      UC06([UC-06 Log out])
      UC07([UC-07 Change or set password])
      UC08([UC-08 Delete account])
    end
    subgraph SETUP[Setup]
      UC09([UC-09 Complete onboarding])
    end
    subgraph MONEY[Money]
      UC10([UC-10 Manage accounts])
      UC11([UC-11 Adjust account balance])
      UC12([UC-12 Manage envelopes])
      UC13([UC-13 Record income])
      UC14([UC-14 Record expense])
      UC15([UC-15 Allocate income])
      UC16([UC-16 Transfer between envelopes])
      UC17([UC-17 Transfer between accounts])
      UC18([UC-18 FX transfer])
      UC19([UC-19 Reverse or amend a journal])
      UC20([UC-20 Browse history])
    end
    subgraph INSIGHT[Insight]
      UC21([UC-21 View budget period])
      UC22([UC-22 View reports and calendar])
      UC23([UC-23 Manage wealth assets])
      UC24([UC-24 Switch display currency])
    end
    subgraph BILLS[Bills]
      UC25([UC-25 Manage recurring items])
      UC26([UC-26 Settle recurring item])
    end
    subgraph CARDS[Cards and device]
      UC27([UC-27 Manage member cards])
      UC28([UC-28 Show card code])
      UC29([UC-29 Set app lock])
    end
    subgraph OPS[Operations]
      UC30([UC-30 Run reconciliation])
      UC31([UC-31 Update FX rates])
      UC32([UC-32 Purge expired demo users])
    end
  end

  G --- UC01
  G --- UC02
  G --- UC03
  G --- UC04
  G --- UC05
  UC03 --- GO
  UC05 --- EM

  U --- UC06
  U --- UC07
  U --- UC08
  U --- UC09
  U --- UC10
  U --- UC11
  U --- UC12
  U --- UC13
  U --- UC14
  U --- UC15
  U --- UC16
  U --- UC17
  U --- UC19
  U --- UC20
  U --- UC21
  U --- UC22
  U --- UC23
  U --- UC24
  U --- UC25
  U --- UC26
  U --- UC27
  U --- UC28
  U --- UC29

  AD --- UC30
  SC --- UC30
  SC --- UC31
  SC --- UC32
  UC31 --- FX

  UC26 -.->|include| UC14
  UC26 -.->|include| UC13
  UC15 -.->|extend| UC13
  UC18 -.->|extend| UC17
```

| UC | Primary actor | Requirements | Flow or sequence |
| --- | --- | --- | --- |
| UC-01 | Guest | FR-AUTH-01 | F-01 |
| UC-02 | Guest | FR-AUTH-02 | F-01 |
| UC-03 | Guest | FR-AUTH-03 | F-01 |
| UC-04 | Guest | FR-AUTH-09 | F-01, 7.8 |
| UC-05 | Guest | FR-AUTH-06 | — |
| UC-06 | User | FR-AUTH-05 | 7.8 |
| UC-07 | User (not demo) | FR-AUTH-10 | — |
| UC-08 | User (not demo) | FR-AUTH-07 | — |
| UC-09 | User | FR-ONB-01 to FR-ONB-13 | F-02, 7.5 |
| UC-10 | User | FR-ACC-01 to FR-ACC-05, FR-ACC-07 | — |
| UC-11 | User | FR-ACC-06 | — |
| UC-12 | User | FR-ENV-01 to FR-ENV-07 | — |
| UC-13 | User | FR-TXN-01 | F-05 |
| UC-14 | User | FR-TXN-02, FR-TXN-03 | F-03, 7.2 |
| UC-15 | User | FR-TRF-06 to FR-TRF-08 | F-05 |
| UC-16 | User | FR-TRF-01, FR-TRF-09 | F-04 |
| UC-17 | User | FR-TRF-02, FR-TRF-04, FR-TRF-05 | F-04, 7.3 |
| UC-18 | User | FR-TRF-03 | F-04, 7.4 |
| UC-19 | User | FR-TXN-05 to FR-TXN-08 | 7.6, 7.8 |
| UC-20 | User | FR-TXN-04, FR-ACC-03 | — |
| UC-21 | User | FR-BUD-01 to FR-BUD-06 | BP-01 |
| UC-22 | User | FR-RPT-01 to FR-RPT-04 | — |
| UC-23 | User | FR-WLT-01 to FR-WLT-06 | — |
| UC-24 | User | FR-FX-02 to FR-FX-04 | — |
| UC-25 | User | FR-REC-01, FR-REC-02, FR-REC-04, FR-REC-05 | 7.8, BP-02 |
| UC-26 | User | FR-REC-03 | F-06, 7.7, BP-02 |
| UC-27 | User | FR-CRD-01, FR-CRD-03, FR-CRD-05, FR-CRD-06 | — |
| UC-28 | User | FR-CRD-02, FR-CRD-04 | — |
| UC-29 | User | FR-SEC-01 | F-01 |
| UC-30 | Admin, Scheduler | FR-SYS-06 | BP-03 |
| UC-31 | Scheduler | FR-FX-01 | BP-03 |
| UC-32 | Scheduler | FR-SYS-04 | BP-03 |
