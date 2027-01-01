# ADR-0079: Member cards are held to move, and show what was bought there

Date: 2027-01-01. Status: Accepted (owner took every suggestion marked in FigCraft pages 20 to 27, in chat on 2027-01-01; the details are the implementer's). Adds to ADR-0078. Adds D-154.

## Decision
1. **A card held for a moment comes loose** and moves to where it is let go, in its stack. Favourites stay among favourites, and with groups on, a card stays in its group. The order is shown while it moves and saved when it is let go; if saving fails the old order returns with a message. "Move up" and "Move down" stay in the menu for a keyboard, a switch or a screen reader.
2. **Under an open card: what was bought there.** The expenses whose note has the name of the card in it, the last three, and how many there are. "See all" opens them by day. Without any, or without a connection, nothing is shown.
3. **Without a card** the view shows three made-up cards, faded, one line and one button, on Wallet and on `/cards` alike.
4. **Not now:** reading a code with the camera or from a picture (a new package and a permission: its own ADR), a list of shops (owner said no twice).

## Consequences
- App only. The purchases use `GET /journals?type=EXPENSE&q=`, which searches more than the note, so the app keeps the ones whose note matches. At most the newest 50 found are counted; more reads "50+".
- A note that does not name the shop is not found. Nothing links a journal to a card.
- Holding a card does not scroll the page; a stack taller than the screen is moved in steps, or with the menu.
