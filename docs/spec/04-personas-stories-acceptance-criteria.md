<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 4. Personas, Stories, Acceptance Criteria

### 4.1 Personas

**P1 Dina, 24, junior employee in Jakarta, iPhone.** Monthly salary on the 25th into BCA. Uses Jago with 3 sub-pockets, GoPay and ShopeePay. Wants to know how much she can still spend on food before payday.

**P2 Raka, 28, ride-hailing driver and freelancer, Android.** Daily income into DANA and cash. Many loyalty cards. Needs a daily food limit.

**P3 Bima, 26, software engineer, iPhone.** Salary in IDR, crypto on Bybit in USD, US stocks in a broker app. Wants one net worth number in IDR and in USD.

**P4 Visitor (developer or curious friend).** Has 3 minutes. Opens the PWA link on a laptop, tries without an account, then reads the repo, API docs and test reports.

### 4.2 User stories

| ID | Story | FR | Pri |
| --- | --- | --- | --- |
| US-01 | As a visitor, I want to try the app in the browser without an account. | AUTH-09 | M |
| US-02 | As an iPhone user, I want to install the app from Safari to my home screen. | NFR-COMPAT-01 | M |
| US-03 | As an Android user, I want to install the APK from a link. | 15.7 | M |
| US-04 | As a user, I want to register with email or sign in with Google. | AUTH-01, 03 | M |
| US-05 | As a user, I want to reset a forgotten password by an emailed code. | AUTH-06 | M |
| US-06 | As a user, I want to stay signed in and log out when I choose. | AUTH-04, 05 | M |
| US-07 | As a user, I want to delete my account and all data. | AUTH-07 | M |
| US-08 | As a new user, I want to pick the banks and e-wallets I use from a list. | ONB-04 | M |
| US-09 | As a new user, I want to enter balances of each account and sub-pocket. | ONB-05 | M |
| US-10 | As a new user, I want to say what the money in each Wallet or Pocket is for during setup. | ONB-04, 06, 07 | M |
| US-11 | As a new user, I want to set a deadline for each Budget, bills included, during setup. | ONB-07 | S |
| US-12 | As Dina, I want setup to follow my payday on the 25th. | ONB-03, BUD-02 | M |
| US-13 | As a user, I want my accounts grouped by bank with subtotals. | ACC-02 | M |
| US-14 | As a user, I want to fix an account balance to match my bank app. | ACC-06 | M |
| US-15 | As a user, I want to record an expense in seconds: amount, account, envelope. | TXN-02 | M |
| US-16 | As a user, I want to record income and then split it into envelopes. | TXN-01, TRF-06 | M |
| US-17 | As Dina, I want one Food envelope whether I pay from Jago or BCA. | ENV-03 | M |
| US-18 | As a user, I want to record a spend even when the envelope is short, and see it flagged. | TXN-02, TRF-09 | M |
| US-19 | As a user, I must be stopped from spending more than an account holds. | TXN-02 | M |
| US-20 | As a user, I want to move money between envelopes and between accounts. | TRF-01, 02 | M |
| US-21 | As Bima, I want to move IDR to my USD exchange account and record the real amount received. | TRF-03 | M |
| US-22 | As a user on a bad connection, I want a double tap or retry never to record twice. | TXN-09 | M |
| US-23 | As a user, I want to fix a wrong amount with Edit and keep history. | TXN-07 | M |
| US-24 | As a user, I want to browse, filter and search my history. | TXN-04 | M |
| US-25 | As Raka, I want a daily food limit that resets at midnight my time. | ENV-02, BUD-02 | M |
| US-26 | As Dina, I want to see what I will have left until payday. | BUD-03 | S |
| US-27 | As a user, I want to know how much to set aside each period for a yearly bill. | BUD-04 | S |
| US-28 | As a user, I want a cashflow chart and spending by envelope. | RPT-02, 03 | M |
| US-29 | As a user, I want a calendar of daily spending. | RPT-04 | S |
| US-30 | As a user, I want streak badges that reward good months. | BUD-06 | S |
| US-31 | As Bima, I want my net worth in IDR or USD with a current rate. | FX-04, RPT-01 | M |
| US-32 | As Bima, I want to track crypto, stocks, funds, gold and deposits by hand. | WLT-01 | M |
| US-33 | As a user, I want to see unrealized profit or loss per asset. | WLT-03 | M |
| US-34 | As a user, I want reminders for bills and one tap to mark them paid. | REC-03, 04 | M |
| US-35 | As Raka, I want a big scannable card code at the cashier, even offline. | CRD-02, 04 | M |
| US-36 | As a user, I want favorite cards first. | CRD-05 | S |
| US-37 | As a user, I want a PIN on the app. | SEC-01 | S |
| US-38 | As a user, I want the app in Indonesian or English. | NFR-I18N-01 | M |
| US-39 | As a user, I want nobody else to see my data. | NFR-SEC-02 | M |
| US-40 | As an operator, I want health checks, API docs and reconciliation. | SYS-01, 02, 06 | M |

### 4.3 Acceptance criteria for critical stories

**US-10 Onboarding completes atomically**
- Given I selected Jago (Utama Rp3,000,000) and GoPay (Rp200,000) and allocated Jago: Food 1,000,000, Savings 1,500,000, when I confirm, then Jago has cells Food 1,000,000, Savings 1,500,000, Free Funds 500,000; GoPay has Free Funds 200,000; isOnboarded is true.
- Given the server fails mid-request, when I retry with the same Idempotency-Key, then exactly one set of data exists.
- Given onboarding is complete, when I call complete again with a new key, then I get 409 ONBOARDING_ALREADY_COMPLETED and nothing changes.

**US-17 One envelope across accounts**
- Given Food has Jago 600,000 and BCA 400,000, when I spend 50,000 from BCA on Food, then BCA·Food is 350,000, the Food total is 950,000, BCA balance drops by 50,000, and Food "spent this period" rises by 50,000.

**US-18 Overspent cell**
- Given BCA·Food is 40,000 and BCA balance is 900,000, when I spend 70,000 from BCA on Food, then the request succeeds, BCA·Food is −30,000, the response warning is CELL_OVERSPENT, and the app offers "Cover from BCA Free Funds".

**US-19 Account cannot go negative**
- Given GoPay balance is 100,000, when I spend 100,001 from GoPay, then I get 409 INSUFFICIENT_FUNDS and nothing changes.

**US-20 Account transfer keeps envelopes**
- Given Jago·Food 600,000, when I transfer 200,000 from Jago·Food to BCA·Food, then Jago·Food is 400,000, BCA·Food rises by 200,000, the Food total is unchanged, and the sum of all balances is unchanged.

**US-21 FX transfer**
- Given BCA·Free Funds 5,000,000 IDR and a reference rate of 18,412, when I transfer 1,850,000 IDR out and 100.00 USD in to Bybit, then BCA drops 1,850,000, Bybit rises 10,000 cents, the journal stores implied rate 18,500, and a warning is not shown (difference 0.48%).

**US-22 Idempotency**
- Given I sent an expense with key K, when the same request with K arrives again, then the response is identical and only one journal exists.
- Given K was used with amount 10,000, when I send K with amount 20,000, then I get 422 IDEMPOTENCY_KEY_REUSED.

**US-23 Edit by amendment**
- Given an expense of 15,000 from GoPay·Food, when I edit it to 51,000, then a REVERSAL of 15,000 and a new EXPENSE of 51,000 exist, the original shows reversed_at, GoPay balance moved by −36,000 net, and the history shows one row "51,000 (changed from 15,000)".

**US-25 Daily limit**
- Given Food has a DAILY limit of 50,000, timezone Asia/Makassar, and I spent 45,000 at 23:30 local, when I spend 20,000 at 00:10 local the next day, then today's spent is 20,000 and yesterday's 45,000.

**US-35 Card display offline**
- Given a card with format QR and number "ABC-123", when I open it with the network off, then a QR encoding exactly ABC-123 fills at least 60% of screen width; on Android brightness is raised.

### 4.4 Use case overview

```mermaid
flowchart LR
  V[Visitor] --> UC1[Try without account]
  V --> UC2[Register or sign in]
  V --> UC3[Install APK or PWA]
  U[User] --> UC4[Complete onboarding]
  U --> UC5[Manage accounts]
  U --> UC6[Manage envelopes]
  U --> UC7[Record income or expense]
  U --> UC8[Transfer and allocate]
  U --> UC9[Review budget and reports]
  U --> UC10[Track wealth]
  U --> UC11[Manage bills and recurring]
  U --> UC12[Use member cards]
  D[Demo user] --> UC4
  D --> UC5
  D --> UC7
  D --> UC8
  O[Operator] --> UC13[Health, docs, reconciliation, backups]
```
