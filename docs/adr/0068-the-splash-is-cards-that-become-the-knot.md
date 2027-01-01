# ADR-0068: The splash is cards that become the knot

Date: 2026-12-29. Status: Accepted (owner's request in chat on 2026-12-29, with a clip as reference for the movement; the drawing is the implementer's). Replaces the drawing of ADR-0034 and the rule that the intro is never cut short (PR #21). Adds D-143.

## Decision
1. Six cards (debit, e-wallet, member card, asset, goal, cash) go round on a ring, come together as one card in the brand colour, and that card ties itself into the knot. Then the name.
2. Two seconds in the app (`cards_art.dart`), 1.5 s in the page that Flutter replaces on the web (`web/index.html`).
3. A tap skips the rest as soon as the app knows where to go. Without a tap it plays to the end on every cold start.
4. With Reduce Motion the finished logo fades in, in 250 ms.
5. The app draws fills and strokes only, without layers, blur or shadows. The page moves only transforms and opacity.

## Consequences
- On the web Flutter starts 0.3 s later than before, because Safari blanks a moving drawing once Flutter starts. The downloads still begin at once.
- The two drawings are kept alike by hand.

## Alternatives
- A video or Lottie file: a dependency and a download before the first frame.
