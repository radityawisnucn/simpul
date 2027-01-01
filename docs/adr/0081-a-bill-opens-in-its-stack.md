# ADR-0081: A bill opens in its stack

Date: 2027-01-01. Status: Accepted (owner took the suggestion in FigCraft page 25, D-154; the details are the implementer's). Changes ADR-0046 as far as a tap on a card of the stack goes. Adds D-156.

## Decision
1. **In the view with cards, a tap on a bill that is due opens it where it lies**: when it is due, the amount, where it is paid from, and "Mark as paid", "Detail" and edit. The cards around it stay, so the next one is a tap away. A second tap on its head, or a tap on another bill, closes it.
2. One bill is open at a time. Paying it and another month close it.
3. **The sheet stays** behind "Detail", with everything about the bill, pause and delete. Rows of the list view, paused bills and what is paid open the sheet at once, as before.
4. The card keeps its colour and mark; it grows at the pace of everything else, at once with Reduce Motion.

## Consequences
- App only. Paying is one tap less to see and one less to reach.
- Skipping a month, changing one month and a pause with an end need the server: a separate ADR before any code.
