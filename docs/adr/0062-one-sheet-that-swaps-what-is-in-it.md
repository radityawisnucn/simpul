# ADR-0062: One sheet that swaps what is in it

Date: 2026-12-28. Status: Accepted (owner asked in chat on 2026-12-28: "not sheets that stack but one sheet that swaps, smoothly, when a button in it is pressed, so that going back takes one swipe down and not two"; the way it is built is the implementer's). Adds D-137.

## Context
A sheet opened from a sheet slid up over it: a card and its edit form, a Wallet and its Pocket, a group of assets and one of them, a category and its days. Leaving took one swipe for each.

## Decision
1. A sheet opened from a sheet takes its place. What was in it fades out, the sheet grows or shrinks to its new height, and what is new fades in, in 320 ms. There is one scrim.
2. A swipe down, or a tap outside, closes everything down to the page. The button at the top left, the system's back, and saving go back one step, with the same movement the other way. That button is an arrow and not a cross when there is a step to go back to.
3. It is done once, in the route of `core/design/sheet.dart` (`_SheetRoute`), and holds for every sheet made with `SheetPage` or `showSimpulSheet`. Addresses, results and the state of the sheet underneath stay as they were, because it is still a route of its own.
4. A sheet that fills in something for the form below it (a date, the look of a card, a new Budget for a bill) is `answers: true`: a swipe goes back to the form, because closing both would lose what was typed.
5. Dialogs, menus and pages opened from a sheet are not sheets and are unchanged.

## Consequences
- Screens need no code for it, and a new sheet gets it by itself.
- A sheet under another one stays alive, so its scroll position is there on the way back.

## Alternatives
- One sheet with a navigator of its own: every form's closing and every address would have to know about it.
- Replacing the route: no way back to the first sheet, and its scroll position is lost.
