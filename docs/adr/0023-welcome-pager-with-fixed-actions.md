# ADR-0023: Welcome is a pager of five slides with the way in fixed below

Date: 2026-12-17. Status: Proposed (owner chose four slides on 2026-12-17; after trying a separate carousel the owner found the flow odd, so the slides moved into Welcome the same day). Adds D-77. Changed in part by ADR-0034: Get started opens setup, the notice line is gone and the splash is drawn differently.

## Context
The first cut put four slides on their own route before Welcome (a screen SCR-M01A, since removed). A signed-out user then went splash, four slides, and a second screen with the same kind of pitch, a knot and a different set of buttons, with Log in alone in the top corner. The owner found the hand-off odd. Two apps in `docs/design/references/` solve the same problem:
- Monveo: splash, then one screen with an animated pager (5 dots) and a fixed card of ways in (Google, Apple, continue without an account); setup comes after.
- Worthful: splash, then sign-in first (Apple, Google, email, continue without an account, "Already have an account? Log in" at the bottom), then a slide with animated cards and Set up my wallet or Look around with demo data, then a five-step setup with a progress bar.

## Decision
Follow Monveo before sign-in and Worthful's wording and setup afterwards.
- Welcome is one screen: a pager of five slides above, a fixed panel below. The panel is the same on every slide: page dots, Get started, Try without an account, "Already have an account? Log in", and the not-a-bank notice (FR-SEC-02).
- Slides: (1) the knot of the old Welcome, the same shape the splash draws; (2) all your money in one place, three Wallet cards fan out with two example chips; (3) every rupiah has a job, Budget bars and Dana Bebas; (4) log in three steps, amount, Wallet, Budget (F-03 order); (5) a tracker, not a bank, three facts.
- Each drawing plays once when its slide appears; nothing loops. Reduce motion shows the end states. The dots are buttons (48 px high), slides also swipe (and drag with a mouse on the web), and the drawing trails the swipe by a few pixels.
- Log in is a link in the panel, below the main actions, not a button in the corner.
- There is no "seen" flag and no separate route: Welcome shows the same way on every launch of a signed-out user, as in both reference apps. Skip and Next are gone because the way in is always visible.
- Cards use the skins of ADR-0020 (brand colour, name, monogram, no logo), no balances, no real bank art. The chips and bar lengths are examples, not data.
- Slide 5 states only what the spec says: not a bank, no money moves (FR-SEC-02), no bank connections (brief non-goals), delete the account with the password (FR-AUTH-07).
- Not built: voice entry (Monveo's hero) and anything AI. They need their own ADR (HANDOFF item 5).

## Consequences
- `/intro`, the seen flag, `introSeen` in `authRedirect` and the Skip and Next ids are removed; Semantics ids `welcome.dot.button.<index>` are added.
- The splash tells the router when its intro is over (`splashDoneProvider`) instead of the router timing it. A 10 s timeout stays as a safety net, so a stall longer than that still skips the intro. A frame that takes long on a slow phone moves the intro by at most 250 ms, so it plays through (found on the iPhone simulator: the first frame came seconds late and the intro was skipped).
- `web/index.html` paints the page in the splash colour (since ADR-0033 the page colour, `bg` in `tokens.dart`; before, Amethyst), so nothing flashes while Flutter starts; on the iPhone simulator that took about nine seconds.
- At large text sizes the panel scrolls (it takes at most 60% of the height), so the not-a-bank notice may need a scroll to reach.
- Setup after sign-in keeps ADR-0018 and the existing wizard; Worthful's progress bar and "all set" screen are noted for TKT-07 but not changed here.

## Alternatives
- Separate carousel before Welcome (the first cut): rejected by the owner after use; two pitches and two sets of buttons in a row.
- Worthful's order (sign-in first, pitch after): a person who leaves at the first screen never sees the product, and the animated cards would sit behind an account wall.
- Slides inside Welcome with Skip and Next: the actions are always visible, so neither is needed.
