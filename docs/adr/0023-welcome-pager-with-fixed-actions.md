# ADR-0023: Four intro slides before Welcome, shown once

Date: 2026-12-17. Status: Proposed (the owner chose the shape in chat on 2026-12-17: a separate carousel, four slides, shipped in the splash PR; slide copy and motion are for review in that PR). Adds D-76.

## Context
Welcome (SCR-M02) is one screen: knot art, Get started, Try without account, not-a-bank notice (ADR-0022). The owner compared Worthful and Monveo: both show a few animated slides before sign-in, one of them with a stack of cards. A new visitor of Simpul meets the hierarchy (Wallet, Pocket, Budget, Dana Bebas) only inside setup, after registering. The spec has no pre-login slides; the product tour (FR-ONB-15, TKT-34) runs after onboarding on the user's own data.

## Decision
- A signed-out user who opens the app for the first time sees four full-screen slides, then Welcome. Later launches go straight to Welcome. Signed-in and demo users never see them.
- Slides, each with a small animated drawing that plays once when the slide appears (no looping motion):
  1. All your money in one place: three Wallet cards fan out, two example chips float in (a bill due, a lunch).
  2. Every rupiah has a job: the Wallet balance is split into Budget bars, what is left is Dana Bebas.
  3. Log in three steps: amount, Wallet, Budget, in the order of F-03, filled in one after another.
  4. A tracker, not a bank: three facts tick in (no bank access, no money moves, delete the account any time).
- Controls: Skip (top right) and Next; the last Next leads to Welcome. Both mark the intro as seen. Page dots show the position; swiping works. Reduce motion shows every drawing in its end state.
- "Seen" is a flag in the device's secure storage (the store the language choice already uses), so it survives log out. An unreadable store counts as seen, and so does a flag that has not finished loading when the splash ends, so a broken store never traps a returning user in the slides. A failed write skips the slides for this session and shows them again on the next launch. On the web build the flag lives in browser storage and goes when the user clears it.
- Only a cold start passes through the slides: the redirect sends a signed-out user from `/` to `/intro`. A deep link while signed out goes to Welcome.
- Cards in slide 1 use the skins of ADR-0020: brand colour, name and monogram, no logo. No real bank art (none is in the repo, and the Worthful card art is not ours). No balances on the cards. The chips and the bar lengths in slide 2 are examples, not data.
- Slide 4 states only what the spec already says: not a bank, no money moves (FR-SEC-02), no bank connections (brief non-goals), delete the account with the password (FR-AUTH-07).
- Not built: voice entry (Monveo's first slide) and anything AI. They need their own ADR (HANDOFF item 5).

## Consequences
- Route `/intro`; `authRedirect` gets an `introSeen` input and sends a signed-out user on the splash to `/intro` when it is false.
- New strings in both ARB files; new Semantics ids `intro.skip.button` and `intro.next.button`.
- The splash minimum from PR #21 (1.7 s) already gives the first slide a calm start.
- A replay entry in Settings is not part of this ADR.

## Alternatives
- Pager inside Welcome with the buttons fixed below (Monveo): fewer screens, but Welcome stops being one plain screen and the slides cannot have their own Skip.
- Adding the slides after sign-up: the people who most need them (those who leave at Welcome) would never see them.
