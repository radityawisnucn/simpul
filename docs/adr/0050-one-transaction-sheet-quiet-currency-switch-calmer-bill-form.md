# ADR-0050: One sheet for a transaction, a currency switch that moves nothing, a calmer bill form

Date: 2026-12-26. Status: Accepted (owner's feedback in chat on 2026-12-26; what was left open is the implementer's). Changes ADR-0044 (item 8), ADR-0049 (items 2 and 4), ADR-0046 (item 5) and ADR-0042 (the sheet that picks the tiles). Adds D-125.

## Context
Changing a note opened a dialog, changing the rest a second page, and both looked unlike the form that recorded the transaction. The IDR/USD switch flashed a white box when pressed and pushed the cards of Home up and down, because the rate came and went under the total. The bill form had walls of pills, "Rp" at the far side of its field, and a date dialog.

## Decision
1. **A transaction is one sheet.** It opens locked: amount, note, then one row each for category, Wallet, Budget and date. One button at the top right unlocks the same rows in place and, as a tick, saves and locks them. A tick without changes only locks. Closing the sheet drops what was not saved. `/journal/:id/edit` leads to `/journal/:id`.
2. **What a row offers appears in the sheet**, where the entry form has its keypad: keypad, list, or calendar. Every Budget the server accepts is offered (BR-03).
3. **The rules stay.** Only the note or category changed: `PATCH /journals/{id}`. Anything else changed: one amend that carries the note and category too, with an `Idempotency-Key`. A voided or system journal has no unlock button. Where the app cannot rebuild the journal (its Wallet is gone), only note and category unlock. A category can be changed, not removed: the generated client cannot send null.
4. **Voiding is at the bottom**, within reach of a thumb, and asks in the same place; no dialog.
5. **The IDR/USD switch shows no ink.** The finger still has 48; only the pill changes. Keyboard focus draws a ring on the pill. On Home it stands in the top row beside the streak. Overview moves to the corner of the net worth card, where the switch was; without that card (a demo on sample data) it stays in the top row, which then has no switch.
6. **Switching moves nothing on Home.** Lines that depend on the currency have their room reserved, figures scale inside a fixed height, and the net worth card keeps its last figure while the next one loads.
7. **The rate is asked for.** With USD on, a tap on the total writes it in the reserved line; with the base currency on, a tap does nothing. A rate older than four days still says so there without a tap (FR-FX-03).
8. **The total of Home is 36**, the only figure above the scale of ADR-0049.
9. **The sheet that picks Home tiles** has one row per tile: icon, name, switch and handle. A row keeps its place when switched, so nothing jumps, and any row can be moved. Four at most, as before.
10. **Bill form**: the symbol stands beside the digits, in every money field; Wallet and cycle are one row each that drop their choices down; the due date opens a calendar under its row; the line "charged every" goes; Budgets show five, "All" for the rest, and a dashed "+ Budget" that adds one in a sheet and picks it. The date of a payment opens the same calendar.

## Consequences
- App only: no contract change and no migration.
- `showDatePicker` remains only in the asset form.
- The note, once a dialog, is typed in the sheet, so the keyboard covers its lower half while typing.

## Alternatives
- A page: the owner prefers sheets to more pages.
- Saving every field as it changes: each change of amount would be another pair of journals in the history.
- Floating the rate over the card: it would cover the Wallet under the total.
