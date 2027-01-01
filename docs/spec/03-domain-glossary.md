<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 3. Domain Glossary

| Term (code) | UI (ID / EN) | Meaning |
| --- | --- | --- |
| User | Pengguna / User | A registered person or a demo visitor. Owns everything below. |
| Base currency | Mata uang dasar / Base currency | IDR or USD, chosen at onboarding, locked. Budget and net worth are expressed in it. |
| Account (`account`) | Wallet (Rekening) / Wallet | A place where money physically sits: a bank account, a bank's internal sub-pocket, an e-wallet, cash, an exchange or broker cash balance. Has one currency. |
| Institution | Institusi / Institution | The bank, e-wallet or platform an account belongs to. Display grouping only. |
| Budgeted account | Rekening ikut budget / Budgeted account | An account in base currency with is_budgeted = true. Its money is split into envelope cells. |
| Tracking account | Rekening tracking / Tracking account | An account in another currency, or with is_budgeted = false. No envelopes; counts in net worth only. |
| Pocket (`account` with a parent) | Pocket / Pocket | ADR-0020, D-69: part of a Wallet, one level deep, same currency, type, institution and budgeted flag as its Wallet. Holds the cells; a Wallet with pockets holds no postings itself. |
| Envelope (`envelope`) | Budget / Budget | A user-level purpose for money (Food, Rent). Kind NEEDS, WANTS or SAVINGS. May have a limit per period and a savings target. |
| Free Funds | Dana Bebas / Free Funds | The system envelope. Money in a budgeted account that has no purpose yet. |
| Cell | (Budget di pocket atau wallet) | The pair (budgeted account, envelope). Holds a balance that may be negative. An account's balance equals the sum of its cells. |
| Overspent | Overspent / Overspent | A cell or envelope total below zero. |
| Journal entry | Transaksi / Transaction | One business event (an expense, a transfer). Immutable. |
| Posting | (detail) | One line of a journal hitting one account and at most one envelope with a signed amount. |
| Reversal | Batalkan / Void | A journal that mirrors another journal's postings to cancel it. |
| Amend | Ubah / Edit | Reversal plus a corrected journal in one transaction. |
| Adjustment | Sesuaikan saldo / Adjust balance | A journal that aligns an account with its real-world balance through its Free Funds cell. |
| Allocation | Bagikan pemasukan / Allocate income | A journal moving money from Free Funds into several envelopes of the same account. |
| Income frequency | Frekuensi pemasukan / Income frequency | DAILY, WEEKLY, BIWEEKLY or MONTHLY; with the income anchor it defines income periods. |
| Income anchor | Tanggal gajian / Payday | A date of a payday. Its weekday (WEEKLY), its date (BIWEEKLY) or its day of month (MONTHLY) defines period starts. |
| Income period | Periode / Period | The current cycle from one payday to the day before the next. |
| Reference rate | Kurs referensi / Reference rate | Daily ECB USD/IDR rate from Frankfurter, used for display and net worth. |
| Implied rate | Kurs transaksi / Transaction rate | Rate derived from the two amounts of an FX transfer. |
| Asset | Aset / Asset | A manually valued holding (stock, crypto, mutual fund, gold, deposit) or a debt. Outside the ledger. |
| Net worth | Kekayaan bersih / Net worth | Accounts + assets − debts, in a display currency. |
| Recurring item | Tagihan & Rutin / Bills & recurring | A scheduled expense (bill, subscription) or income (salary) with a cycle and next due date. |
| Settle | Tandai lunas / diterima | Record a recurring item's occurrence as a journal and advance its due date. |
| Target | Target / Goal | A SAVINGS Budget with a target amount and, optionally, a date. |
| Space | Space / Space | ADR-0030: a separate set of Wallets, Budgets and history under the same login. |
| Streak | Hari beruntun / Day streak | Consecutive days on which the user entered something (BR-50). |
| Member card | Kartu / Card | A loyalty number and its code format, rendered offline. |
| Demo workspace | Coba tanpa akun / Try without account | A temporary user deleted after 24 h. |
| Idempotency key | — | Client-generated UUID that makes a write safe to retry. |
| Reconciliation | — | Check that cached balances equal the sum of postings. |
