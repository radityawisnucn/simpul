# ADR-0080: Add follows the page, and a streak can be shared

Date: 2027-01-01. Status: Accepted (owner took the suggestions in FigCraft pages 22 and 27, D-154; the details are the implementer's). Adds to ADR-0060 and ADR-0071 (item 3). Adds D-155.

## Decision
1. **The card of Add starts with what the page is about**, over a line: a member card on the view "Member cards", a Wallet on the rest of Wallet, a goal on Goals. Home and Activity have nothing of their own: recording is first there already. The other rows stay where they are.
2. **A milestone that is reached says when**, under its number. The day is worked out from the run that is going on, so a run that ended takes its dates with it, as it takes the milestones.
3. **A streak can be shared as a picture**: the flame of its level, the count, since when, and the name Simpul, tall for a story or square for a post. The button is in the head of the streak sheet, and only there with a streak. No amount, Wallet or name of the user is on it.
4. Sharing goes through the same function as the picture of a goal (`sharePicture`).

## Consequences
- App only, no new package. Saving the picture is a choice in the phone's own share sheet, so there is no second button for it.
- Worthful's mascot, metal cards and video are not taken.
