# ADR-0038: The demo is a lived-in account

Date: 2026-12-26. Status: Accepted (owner asked in chat on 2026-12-26 for a demo as complete as possible, with history; the data is the implementer's, and the ledger change waits for the owner's line-by-line review). Replaces items 4 and 6 of D-93. Adds D-110.

## Context
"Use sample data" gave one income, four expenses and four investments. Reports, history, the streak, bills and member cards were empty, so the demo did not show what the app is for.

## Decision
1. The sample covers this month and the four before it: pay, side income, interest, transfers to Pockets and e-wallet, a monthly top-up of every Budget, and about 35 purchases a month with categories. It also holds eight Budgets with icons, three targets, five bills, nine investments of all six classes and three member cards.
2. `sampleEvents` works the whole plan out from the date alone. Nothing lies in the future, no account or Budget goes below zero, and the months differ a little without being random, so tests can walk it for any date.
3. Everything still goes through the ledger in one transaction. `ledger.AccountTransferTx` is `AccountTransfer` inside the caller's transaction, as `EntryTx` is for entries.
4. `EnteredAt` on an entry or a transfer sets `journal_entries.created_at`. Only the sample uses it, because the streak counts the day of entry (BR-50) and all of it is entered at once. It is not in the API.
5. Budgets, accounts and assets take `clock_timestamp()` as their creation time, so what one transaction makes stays in the order it was given, for real setups too.
6. The sample uses about 200 of the 500 journals a demo may hold (BR-41).

## Consequences
- A new demo starts with a streak of two weeks or more, which the next entry continues.
- Prices, names and card numbers are made up. The app has no price history, so investments have none either.

## Alternatives
- Copying a prepared user in SQL: quicker, but it would write postings outside the ledger.
