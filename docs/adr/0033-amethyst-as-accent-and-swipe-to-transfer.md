# ADR-0033: Amethyst is an accent, and a transfer is confirmed with a swipe

Date: 2026-12-25. Status: Accepted (owner asked for both in chat on 2026-12-25, with a reference). Changes how ADR-0022's tokens are used, not the tokens. Relates to FR-TRF-*, FR-ONB-14, D-102, D-103. Changed in part by ADR-0034: the splash is drawn differently.

## Context
Full amethyst filled Home's header, every main button and the first card of each stack, so nothing stood out. A transfer took two pages: a form, then a review that repeated it.

## Decision
1. Main buttons and the confirm button of a sheet use the text colour as their fill. Amethyst marks what is picked, how far something is, focus, and small marks such as the avatar and today's flame.
2. Home's header is a light tint that ends in the page colour, with normal text on it. The streak page keeps a dark amethyst ground. The splash is drawn on the page colour, with the threads and knot of Welcome in the same colours; its 1.7 s stay.
3. The first fill of coloured stacks is a muted amethyst (`amethystTone50`).
4. The transfer sheet has two cards, From and To, with a swap button between them. The keypad gives way to what the move does and a swipe that sends it; tapping an amount brings the keypad back. Less than 85% of the way springs back, and a tap does nothing.
5. The swipe is a button for assistive technology and the keyboard, so no one has to drag.

## Consequences
- The review step is on the same sheet; its Semantics ids are kept (`transfer.review.button`, `transfer.confirm.button`).
- `heroFrom`, `heroTo` and `onHero` stay in the exported tokens but Home no longer uses them.

## Alternatives
- New token values for the header: the token files are an export of the design file and would drift from it.
- Confirm with a button: one stray tap would move money.
