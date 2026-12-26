# ADR-0054: Titles beside the back button, rounded boxes, an eye that stays put

Date: 2026-12-26. Status: Accepted (owner's feedback in chat on 2026-12-26; sizes are the implementer's). Changes ADR-0022 (the page header of the mockups), ADR-0032 (the title of a setup step) and ADR-0049 (item 4, where the eye is on Wallet). Adds D-129.

## Context
Some pages had their title under the back button with an empty row above it, others a small one in the middle. The boxes of "Pick your own" were Material's square ones in a list of round shapes. On Wallet the eye followed the figure, so it moved each time the currency or the total changed.

## Decision
1. **One header for every page with a back button**: back, the title right beside it at 20, the actions at the right, all on one row. A long title takes two lines and never pushes the actions out.
2. **A sheet that closes with a cross** keeps its small title in the middle, like every other sheet.
3. **The steps of setup** put their question on the row of the back button too, still in the middle, with the text under it.
4. **Boxes are rounded and filled with the accent** wherever the app has one, set once in the theme.
5. **On Wallet the eye is at the far right of the row of the total**, whatever the figure's width. On Home too: the figure is centred there, and the eye moved with it for the same reason.

## Consequences
- `SimpulPage.compact` goes: there is nothing left to choose.
- Pages without a back button (the tabs) keep their large title.

## Alternatives
- A title that shrinks as the page scrolls: more moving parts for the same row.
