# ADR-0063: One figure for what is left in Budgets, and a fuller entry form

Date: 2026-12-28. Status: Accepted (owner asked in chat on 2026-12-28 to fix numbers 1 to 3 of UX audit 002; the rules below are the implementer's). Adds D-138.

## Context
Audit 002 found three figures for "left in Budgets" after one was overspent, no date in the form that records an expense or income, and a category that left the expense on Free Funds although a Budget for it exists.

## Decision
1. Left in Budgets is the sum of what every spending Budget holds, less what is overspent (`leftInBudgets`). The Budget page and Overview both use it. Home shows the Wallet picked above it, and says "Only Jago" on the tile and "Budgets in Jago" on its sheet.
2. The form for spending and income has a date, today at first and up to five years back (BR-05). The time of day stays that of saving, as with "yesterday" in a quick line (BR-47).
3. Picking a category also picks the Budget that has it as its default category, if the chosen Wallet or Pocket holds that Budget; with several, the one that holds most. Without one the expense goes to Free Funds. Once the user picks a Budget, Free Funds included, a category changes nothing until another Wallet is picked. The same goes for a category named in a quick line.

## Consequences
- An overspent Budget lowers the total on Overview, which was higher before.
- Transfers still have no date in their form; the date can be changed afterwards.

## Alternatives
- Counting an overspent Budget as zero everywhere: it hides that the money is gone from the Wallet.
- Offering a Budget with no money in that Wallet for a category: the expense would start it below zero.
