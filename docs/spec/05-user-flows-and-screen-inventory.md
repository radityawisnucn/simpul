<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 5. User Flows and Screen Inventory

### 5.1 F-01 Entry and route guard

```mermaid
flowchart TD
  A[Open app] --> B{Stored session}
  B -->|valid| F[GET auth me]
  B -->|none| W[Welcome, five slides and the way in]
  W -->|Get started| O
  W -->|Try without account| D[POST auth demo]
  D --> C{Sample data or empty}
  C -->|sample| SD[POST onboarding sample] --> H
  C -->|empty| F
  W -->|Log in| L[Login or Google]
  L --> F
  F --> G{isOnboarded}
  G -->|false| O[Onboarding step 1, no session needed]
  G -->|true| H[Home]
  F -->|401| W
```

### 5.2 F-02 Onboarding

```mermaid
flowchart TD
  S1[1 Language, currency, timezone] --> S2[2 Income frequency and payday]
  S2 --> S3[3 Add Wallets]
  S3 --> S4[4 Pockets, optional]
  S4 --> S5[5 Budgets per Pocket, with deadlines]
  S5 -->|Add another Wallet| S3
  S5 --> RV[Review: Total aset, Wallet, Pocket, Budget]
  RV -->|signed in| API[POST onboarding complete]
  RV -->|signed out| K[Keep: create account, log in, or go on without one]
  K -->|new account or demo| API
  K -->|account already set up| H
  API -->|200| D[Done] --> H[Home]
  API -->|network or 5xx| E[Error, draft kept, Retry with same key]
  E --> API
```

Every step has Back. Steps 5 and 7 have Skip. Step 6 can be finished with money left in Free Funds.

The app UI follows the mockup and the ADR-0020 order in five screens (currency and payday, Wallets, Pockets, Budgets, summary), without the optional assets and bills steps. It keeps the draft in memory and sends nothing yet; this section, FR-ONB and the API contract are brought in line in TKT-07.

### 5.3 F-03 Record expense

```mermaid
flowchart TD
  A[Tap Add] --> B[Type Expense]
  B --> C[Amount on numpad]
  C --> D[Account]
  D --> E[Envelope, default Free Funds]
  E --> F{Account balance enough}
  F -->|no| X[Inline error, Save disabled]
  F -->|yes| G{Cell enough}
  G -->|no| Y[Yellow warning, Save allowed]
  G -->|yes| S[Save]
  Y --> S
  S -->|201| R[Result, balances updated]
  S -->|409 or 5xx| Z[Error, form kept]
```

### 5.4 F-04 Transfer

```mermaid
flowchart TD
  A[Tap Transfer] --> M{Mode}
  M -->|Between envelopes| E1[Account, from envelope, to envelope, amount]
  M -->|Between accounts| A1[From account and envelope, to account and envelope]
  A1 --> C{Same currency}
  C -->|yes| AM[Amount]
  C -->|no| FX[Out amount, in amount prefilled from reference rate]
  E1 --> RV[Review sheet]
  AM --> RV
  FX --> RV
  RV -->|Confirm| API[POST transfer with Idempotency-Key]
  API --> RES[Result]
```

### 5.5 F-05 Income and allocation

```mermaid
flowchart TD
  A[Record income or Mark as received] --> B[Money in account Free Funds]
  B --> C[Allocate income sheet]
  C --> D{Helper}
  D -->|Repeat last| E[Prefill from last allocation]
  D -->|Fill shortfalls| F[Prefill missing amounts]
  D -->|Manual| G[Type per envelope]
  E --> H[Save, one journal]
  F --> H
  G --> H
  C -->|Later| I[Home shows Free Funds card]
```

### 5.6 F-06 Settle a recurring item

Home or Bills list → item due → "Mark as paid" sheet (amount editable, date default today) → POST settle → journal created, next due date advanced → Result. For INCOME items the sheet ends in Allocate income.

Activity diagram (lanes = User, App, API; server side in 7.7):

```mermaid
flowchart TD
  subgraph USER[User]
    S((Start)) --> A[Open Home or Bills]
    A --> B[Pick a due or overdue item]
    B --> C[Tap Mark as paid or Mark as received]
    D[Check amount and date, default today]
    D --> E[Confirm]
  end
  subgraph APP[App]
    F[Open settle sheet prefilled from the item]
    G[POST /recurring-items/id/settle with Idempotency-Key]
    X[Show error, sheet kept]
    R[Show result and new next due date]
    K{Item kind}
    AL[Open Allocate income, F-05]
  end
  subgraph API[API]
    V{Valid, and account balance stays at or above 0}
    J[Ledger creates the journal, next due date advances one cycle, idempotency row, commit]
  end
  C --> F --> D
  E --> G --> V
  V -->|"no: 400 or 409"| X --> D
  G -.->|network or 5xx: retry with same key| G
  V -->|yes: 201| J --> R --> K
  K -->|EXPENSE| END(((End)))
  K -->|INCOME| AL --> END
```

### 5.7 Screen inventory (Flutter, shared by Android and PWA)

Bottom navigation: a dark bead-chain pill of five icon-only buttons, **Home · Wallet (accounts as cards) · Add · Activity (Aktivitas) · Target**, with Add always in the center. No text labels; every button carries an accessible label. The active tab is an Amethyst circle with a white icon. The Home avatar opens a menu with the Spaces, Overview, Bills, Member cards and Settings. The + opens the entry form at once; a typed line and voice are in it, and its kind menu leads to a new bill or asset (ADR-0065). Assets are also reached from Wallet; Bills from Home, Overview and the avatar menu.

| ID | Screen | Notes |
| --- | --- | --- |
| SCR-M01 | Splash | cards go round, become one card and tie into the knot, then the wordmark; 2 s in the app, 1.5 s on the web page before Flutter; played on every cold start, a tap skips it once the session is known; reduce motion only fades the logo in (ADR-0068) |
| SCR-M02 | Welcome | a pager of five slides (the app with cards tying into the logo, cards, Budgets and Dana Bebas, three-step recording, not a bank), each a picture in a rounded card over a headline with one word in the brand colour, above a fixed panel: page dots, Get started (setup, no account needed; ADR-0034), Try without an account (Home on sample data) and a line to log in (ADR-0072); since ADR-0074 the knot of the splash lands in the first picture, the others show accounts, Dana Bebas, quick entry, and goals with assets and bills; Google and Start are buttons, the sample and login text |
| SCR-M03 | Login and Register | email, password, name; Continue with Google |
| SCR-M04 | Forgot password | email, then OTP (six boxes, resend after 60 s, within FR-AUTH-06) and new password |
| SCR-M05 | Setup 1 Language and currency | language, base currency, timezone; from the device; the base currency follows the Wallets and is asked on the Wallets step only when there are two (ADR-0061) |
| SCR-M06 | Setup: what to set up, and Payday | first a card per choice, two to a row (FR-ONB-19); payday comes before Budgets: four large pills, the picked one opens its days, weekdays or date inside |
| SCR-M07 | Setup 3 Add Wallets | four common Wallets at once, institution grid with card art, type, name, balance, preview card, added Wallets as a card stack, Add another |
| SCR-M08 | Setup 4 Pockets (optional) | each Wallet with its own Pocket switch, balance split, Skip; the first Pocket holds what is left by itself (ADR-0073) |
| SCR-M09 | Setup 5 Budgets | presets, custom, Limit, Bill or Saving with deadline, amount per Pocket, Free Funds counter; the presets are the categories as tiles, with parts and 90 icons (ADR-0073) |
| SCR-M09b | Setup Goals, Bills, Assets, Member cards | suggestions, then what was added with the other suggestions as pills; amount and name on top, a tick saves, the due day is picked from a grid; Skip; assets and member cards use the forms of the app (ADR-0069); goals have the form and the tickets of the app (ADR-0073); the goals step shows a ticket from the start (ADR-0074) |
| SCR-M10 | Setup Review, and how to keep it | tree Total aset > Wallet > Pocket > Budget, then goals, bills, assets and member cards; adding a Wallet from here leads back here; without a session a picture with the user's own Wallets, a headline and Google, create an account, or go on without one, then Home (ADR-0072) |
| SCR-M11 | Setup Done | the end of a setup in a session that was there, such as a new Space: the same picture and headline, what was set up, what is not saved yet with a retry, then Home; without an account the choices of SCR-M10 again (ADR-0072) |
| SCR-M12 | Home | avatar (drops the Space menu down), streak, the IDR/USD switch, the total with the eye that hides amounts (a tap on it in USD tells the rate), net worth with the Overview button, envelope strip with progress, due bills, recent transactions |
| SCR-M13 | Envelopes | list grouped by kind, total, spent and limit bars, overspent flags, ratio card |
| SCR-M14 | Envelope detail | total, cells per account, period spending, target and required contribution, history, cover-overspent action |
| SCR-M15 | Create / edit envelope | name, icon, color, kind, limit and period, target and date, default category |
| SCR-M16 | Accounts | grouped by institution with subtotals, tracking section, archived toggle |
| SCR-M17 | Account detail | balance, cells, history with running balance, Adjust balance, Archive |
| SCR-M18 | Create / edit account | institution, type, name, currency, budgeted, color, opening balance |
| SCR-M19 | Add transaction | Add opens a card first: by hand, quick line, voice, and under a line bill and asset (ADR-0070, ADR-0071); the form has a pill for the kind (also Transfer, Bill, Asset), the amount, the note with quick line and voice, pills for Wallet, Budget and date, categories and a keypad; the tick at the top right saves, with quick line and voice under it; it can be pulled up to the whole screen (ADR-0072) |
| SCR-M20 | Transfer | Between envelopes or Between accounts, FX fields, review bottom sheet |
| SCR-M21 | Result | success or failure, new balances, warnings |
| SCR-M22 | Transaction detail | one sheet: amount, note, Wallet, Budget, category, date; the pencil opens the form of SCR-M19 filled with it; Void at the bottom, asked in the sheet (ADR-0050, ADR-0067) |
| SCR-M23 | Allocate income | account, Free Funds available, rows per envelope, Repeat last, Fill shortfalls |
| SCR-M24 | Assets (under Wallet) | net worth, accounts, investments, debts, total PnL, display toggle |
| SCR-M25 | Assets list | grouped by class, PnL per asset, price updated date |
| SCR-M26 | Add / edit asset | class, name, symbol, quantity (lots for stocks), avg price, current price, currency, deposit fields; suggestions while the name is typed, a switch to follow the market price, gain or loss (ADR-0073); the recognised type stands alone (ADR-0074) |
| SCR-M27 | Bills & recurring | a month or a year: what is left, a calendar with a mark per bill, and a list or cards of the month or of the days picked (ADR-0046, ADR-0051); bills found in the history can be added or waved away (ADR-0073); opens on the cards, the calendar is a button (ADR-0074) |
| SCR-M28 | Add / edit recurring | kind, name, amount, account, cycle, envelope, anchor date; a sheet at full height (ADR-0053); the name fills in category, cycle, kind and Budget (ADR-0073); wallet, cycle and day as pills, category and note (ADR-0074) |
| SCR-M29 | Activity (tab) | donut per category, spent, income and daily average, history by day that loads on while scrolling, one row of filters; opens on the period picked on Home (ADR-0067) |
| SCR-M30 | Cards wallet | stacked cards, favorites first |
| SCR-M31 | Card detail | large code, brightness behaviour |
| SCR-M32 | Add / edit card | number, format, color, live preview |
| SCR-M33 | Avatar menu | opened from the Home avatar: the Spaces, then Overview, Bills, Member cards, Settings (with CSV export) (ADR-0065) |
| SCR-M34 | Settings | profile, language, sounds, income frequency and payday, timezone, ratio, reference rate info, export CSV, password, logout, delete account, notice |
| SCR-M35 | ~~PIN lock~~ | cut from v1.0 (D-66) |
| SCR-M37 | Targets (tab) | colour bands, one open at a time, slide to save |
| SCR-M38 | Streak | a sheet in two sizes (ADR-0060): the knot that catches fire, a level going up once, count, longest run and the week; pulled up, also the month calendar and the milestones |
| SCR-M39 | Overview | tiles, each opening its page |
| SCR-M36 | System states | offline banner, server unreachable, generic error with request id |

#### Routes built so far (UI only)

The money screens read the server for an onboarded user, including a demo user who took the sample data (`POST /onboarding/sample`, D-93); a user mid-setup sees the in-memory setup draft. Nothing is saved: a reload asks for setup again. Not built yet: date and category pickers, quick text entry, undo, transfer between currencies, Activity summary, search and filters, Budget cover-shortfall. "Budget baru" (`/envelopes/new`, TKT-51) creates a spending Budget: name, Needs or Wants, and an optional limit with its period; money goes in through Alokasikan, savings through "Target baru".

| Route | Screen | Note |
| --- | --- | --- |
| `/setup/start` | sample data or empty start | demo users only |
| `/home`, `/wallet`, `/activity`, `/goals` | the four tabs | `/wealth` redirects to `/wallet` |
| `/streak`, `/overview` | Streak, Overview | from Home; Overview also from the avatar menu |
| `/wallet/:id` | one Wallet with its Pockets and Budgets | unknown id goes to `/wallet` |
| `/add` | record spending or income | opens above the tabs |
| `/transfer` | move money between Budgets or Wallets, review, confirm | reached from `/add` |
| `/budgets`, `/budgets/:name` | every Budget, then one | from Home, "Lihat semua" |
| `/more` | old links; goes to `/home` (ADR-0065) | |
| `/bills` | Bills of a month or a year; `/bills/new` and `/bills/:id/edit` are sheets | from Home, Overview and the avatar menu |
| `/cards` | member cards | from the avatar menu |
| `/settings` | Settings: log out, delete account | demo users cannot delete (BR-42) |
| `/settings/password` | change or set a password | demo users are redirected to `/settings` |

### 5.8 State matrix (every data screen)

| State | Behaviour |
| --- | --- |
| Loading | skeleton matching the final layout; no spinner-only screens |
| Empty | illustration, one sentence, primary action |
| Error | inline message with Retry; request id in small text |
| Offline | banner; Cards and last-loaded Home stay readable; a transaction can be kept as a draft (FR-TXN-13); other writes disabled with explanation |
| Server unreachable | after 3 s: SCR-M36 state with Retry |
| Populated | normal |

### 5.9 Business processes (BPMN)

Mermaid has no BPMN renderer, so these use flowchart shapes with BPMN meaning: a subgraph is a lane, `((…))` is a start or timer event, `(((…)))` is an end event, a rectangle is a task, a diamond is an exclusive gateway, a dotted arrow is a message flow to an outside participant. The bank is outside Simpul: no money moves and no bank data is read (FR-SEC-02).

**BP-01 Income period cycle** (the core money loop: earn, allocate, spend, correct). Period boundaries are computed, not stored, so nothing happens at period end except that the next window starts (FR-BUD-02).

```mermaid
flowchart TD
  subgraph BANK[Bank or e-wallet, outside Simpul]
    PAY((Payday))
    BAL[Real balance in the bank app]
  end
  subgraph USER[User]
    U1[Record income or Mark as received]
    U2{Allocate now}
    U3[Allocate income to envelopes]
    U4[Record expenses during the period]
    U5{Cell overspent}
    U6[Cover from Free Funds or another cell]
    U7{App balance matches bank}
    U8[Adjust balance]
    U9{Period ended}
  end
  subgraph API[Simpul API]
    S1[Post INCOME to account Free Funds]
    S2[Post ALLOCATION journal]
    S3{Account balance stays at or above 0}
    S4[Post EXPENSE, cell may go negative, warning flag]
    S5[Reject 409 INSUFFICIENT_FUNDS]
    S6[Post envelope TRANSFER]
    S7[Post ADJUSTMENT to Free Funds]
    S8[Next period window starts, cells carry over]
    END(((Cycle repeats)))
  end
  PAY --> U1 --> S1 --> U2
  U2 -->|yes| U3 --> S2 --> U4
  U2 -->|later: Home shows Free Funds card| U4
  U4 --> S3
  S3 -->|no| S5 --> U4
  S3 -->|yes| S4 --> U5
  U5 -->|yes| U6 --> S6 --> U7
  U5 -->|no| U7
  BAL -.->|user compares| U7
  U7 -->|no| U8 --> S7 --> U9
  U7 -->|yes| U9
  U9 -->|no| U4
  U9 -->|yes| S8 --> END
```

**BP-02 Bill settlement** (FR-REC-01 to FR-REC-05; screen-level detail in 5.6).

```mermaid
flowchart TD
  subgraph DEV[Android device]
    T((User opens the app))
    N[Due items on Home]
  end
  subgraph USER[User]
    H[See item on Home, due within 7 days or overdue]
    G{Paid or received}
    P[Mark as paid or received, edit amount and date]
    W[Leave it, item stays overdue]
  end
  subgraph API[Simpul API]
    J[Create EXPENSE or INCOME journal]
    A[Advance next due date one cycle, BR-36]
    K{Kind}
    AL[Allocate income, BP-01]
    END(((Done)))
  end
  T --> N --> H
  H --> G
  G -->|yes| P --> J --> A --> K
  G -->|not yet| W --> H
  K -->|EXPENSE| END
  K -->|INCOME| AL --> END
```

**BP-03 Scheduled system operations** (FR-FX-01, FR-SYS-04, FR-SYS-06, 6.2 backup job, 8.6 retention). Each job runs under a PostgreSQL advisory lock (6.5).

```mermaid
flowchart TD
  subgraph SCHED[Go API scheduler]
    T1((Daily 00:30 Asia/Jakarta))
    F1[Fetch USD/IDR from Frankfurter]
    F2{Fetch ok}
    F3[Store rate row for the rate date]
    F4{Fewer than 6 retries}
    F5[Wait 1 hour]
    F6[Log FX job failure, keep last rate]
    F7{Latest rate older than 4 days}
    F8[Responses carry stale = true]
    E1(((Done)))

    T2((Hourly))
    D1[Delete expired demo users and all their data]
    E2(((Done)))

    T3((Daily))
    R1[Run INV-1 and INV-2 checks]
    R2{Drift found}
    R3[Log at error level, runbook: reconciliation drift]
    R4[Log result]
    E3(((Done)))
  end
  subgraph BK[Backup job]
    T4((Nightly))
    B1[pg_dump, encrypt with age]
    B2[Upload to Cloudflare R2]
    B3[Prune to 14 daily and 8 weekly]
    E4(((Done)))
  end
  T1 --> F1 --> F2
  F2 -->|yes| F3 --> E1
  F2 -->|no| F4
  F4 -->|yes| F5 --> F1
  F4 -->|no| F6 --> F7
  F7 -->|yes| F8 --> E1
  F7 -->|no| E1
  T2 --> D1 --> E2
  T3 --> R1 --> R2
  R2 -->|yes| R3 --> E3
  R2 -->|no| R4 --> E3
  T4 --> B1 --> B2 --> B3 --> E4
```

Idempotency-key cleanup and OTP cleanup also run hourly (8.6); they only delete expired rows and have no branches. The weekly staging reset (15.1) runs on staging only.
