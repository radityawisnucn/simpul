# ADR-0078: A member card opens where it lies and turns over to its code

Date: 2027-01-01. Status: Accepted (owner picked "open in place, turn over to the code, full screen, copy; no list of merchants" in chat on 2027-01-01, after a comparison with Worthful 2.27.1; the details are the implementer's). Changes ADR-0042 (a member card opens as a sheet) and ADR-0045 (item 1). Adds D-153.

## Context
A member card opened as a sheet over the stack, with the code inside it and "Copy number" in a menu. At a till the sheet is one more layer, the code is small, and the stack stays in sight behind it.

## Decision
1. **A tap opens the card in its place.** The other cards, group names, the grouping menu and the dashed "Add" fold away; the card moves up under the title of the page. The same widget, `MemberDeck`, does it on Wallet and on `/cards`.
2. **A second tap turns the card over** to its code and number, a third back. A line under the card says what a tap does.
3. **Under the card**: "Full screen", edit, and a menu with favourite, move and delete. The arrow below it closes the card, as does the system's back.
4. **Full screen** is a white page in both themes with the code as large as it fits and nothing that can be pressed by accident but the cross.
5. **Copy is beside the number**, on the back and in full screen. It leaves the menu.
6. **The screen is bright only while a code is in sight**: the back of the card, or full screen. Leaving the tab with a card open dims it again.
7. The turn and the folding take the one pace of the app (240 ms), and no time at all with Reduce Motion.
8. `/cards/:id` still works: it opens `/cards` with that card open.

## Consequences
- App only: no migration, no contract change, no new package.
- The code is two taps away instead of one. "Full screen" is also two, and its code is larger.
- The look stays Simpul's: monogram, pattern and colour. Worthful's merchant logos, catalogue and artwork are not taken (ADR-0021).
- Moving a card by holding it, the payments at that merchant, and reading a code with the camera are left out; the first two need no decision, the camera needs an ADR.
