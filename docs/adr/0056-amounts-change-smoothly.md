# ADR-0056: Amounts change smoothly

Date: 2026-12-26. Status: Accepted (owner asked for it in chat on 2026-12-26; how it moves is the implementer's). Builds on ADR-0050 item 6 and ADR-0047. Adds D-131.

## Context
Switching IDR and USD replaced every figure on Home, Wallet and Assets in one frame. On Wallet a progress bar also came and went, and on Assets the whole card was replaced by a spinner, so the page moved twice.

## Decision
1. **The old amount leaves upwards while the new one comes from below**, both fading, in 320 ms inside the line it stands on. Nothing around it moves: the line has a fixed height and the figure shrinks to fit.
2. **No counting.** A figure that runs from one amount to another shows amounts that are not true, and between two currencies they mean nothing.
3. **The last figures stay until the new ones are here**, on Wallet and Assets as on the net worth card of Home. The first load and a failure look as before. Figures of another user or Space are never kept.
4. **Where**: what follows the switch on Home, Wallet and Assets. Not where the user types, and not in lists that show each transaction in its own currency.
5. **At once** with reduced motion, and whenever one of the two is hidden: otherwise the real digits would still be seen fading out after a tap on the eye.

## Consequences
- One widget, `SmoothChange`; a screen reader reads the new amount only.
- `RollingText` stays with the save slider, where one number moves digit by digit under a finger.

## Alternatives
- Rolling digits, as in `RollingText`: "Rp 7.540.000" and "$464.00" share neither length nor separators, so columns appear and vanish.
