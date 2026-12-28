# ADR-0064: Undo after saving, and covering an overspent Budget

Date: 2026-12-28. Status: Accepted (owner asked in chat on 2026-12-28 to fix numbers 5 to 7 of UX audit 002; the rules below are the implementer's). Adds D-139.

## Context
After saving, the app only said so; taking a slip back meant finding the entry and voiding it. An overspent Budget showed a figure below zero and nothing to do about it. Report and the list of a Wallet group ran off a small phone with large text.

## Decision
1. The message after an expense, income, transfer, saving to a goal, or covering a Budget has "Undo" for seven seconds. It is the reversal that exists (BR-06): the entry and its void stay in the history. A lost connection offers it again under the same `Idempotency-Key`; a refusal (money already used, entry changed, archived) is said once, with no button.
2. The page of a Budget says which Wallet or Pocket is short and by how much, with one button that takes it from Free Funds there: a Budget transfer (`POST /transfers/envelope`), never more than Free Funds hold. With none there, the button leads to a transfer.
3. After an entry that overspends a Budget the message also leads to that page.
4. "Spent" on that page is what the server counts (BR-24), and no longer the limit less what is left, which fell when a Budget was covered.
5. Amounts in Report and in a Wallet group go under their label when they do not fit beside it.

## Consequences
- Undoing leaves two rows in the history, as voiding always did.
- The rings and the percentage on Home still show how much of the limit is left, so covering a Budget lowers them.

## Alternatives
- Holding the entry back until the message is gone: it would be lost when the app closes in those seconds.
- Covering by itself: money would leave Free Funds without the user deciding it.
