# ADR-0070: A tab bar that fills the phone, and a menu on Add

Date: 2026-12-29. Status: Accepted (owner's request in chat on 2026-12-29, after trying the app on an iPhone with a 440 pt screen; the menu is screen S120 of the FigCraft file, the measures are the implementer's). Changes ADR-0049 (item 1), ADR-0065 (item 1) and ADR-0034 (item 10). Adds D-145. Items 6 and 8 changed by ADR-0071.

## Context
ADR-0049 froze the bar at 328 x 60, because it had grown with a desktop window. On a 390 pt phone the design has it 366 wide and 67 high; on 440 pt it looked lost. The app also stopped at 430 pt, which left a grey line at both sides of the largest iPhones. ADR-0065 let Add open the form at once; the owner wants the choice first again.

## Decision
1. **The app is a column of 440 pt at most**, as wide as the widest phone.
2. **The bar fills the column less 12 pt at each side** and keeps its proportions: 67 high on 390 pt, 76 on 440. In a wider window it stays at that.
3. **Every place in it is a target of 56 x 60 of the drawing**, so at least 50 x 54 pt on a 320 pt phone.
4. **It stays icon-only** (ADR-0019), with names for a screen reader.
5. **It floats closer to the edge**: 4 pt into the room the system keeps for the home indicator, which it still clears; above it where there are system buttons; 12 pt from the edge where there is nothing.
6. **Add opens a card first**, above the button: quick line, by hand, asset, bill, and voice where there is a recogniser. The card grows out of the button and fades, 240 ms in and 200 ms out; with Reduce Motion it is just there. A tap beside it, or back, closes it.
7. The pill in the form that switches the kind, and the buttons beside the note, stay.
8. **On Home the period is small text again**, not a pill (changes ADR-0067, item 4); its menu stays. Of the last seven days Home shows the eight newest rows and a way to all of them; the totals per day count every row.

## Consequences
- Recording by hand takes one tap more than since ADR-0065.

## Alternatives
- Names under the icons: not in the design, and the bar would have to be drawn again.
