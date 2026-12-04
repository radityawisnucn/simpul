# ADR-0014: Resume the design system as document work

Date: 2026-12-05. Status: Accepted. Supersedes the pause in D-51 (Part 18); the font choice in D-51 stays.

## Context
D-51 paused the design system on 2026-12-03 because the first drafts (`docs/design/preview/directions.html`) looked generic. It resumes "when the owner brings visual references, before TKT-07 at the latest". On 2026-12-05 the owner asked for research first: Apple HIG, Dribbble and Behance references, Indonesian banking apps (Jago, Superbank, blu, Jenius, SeaBank, Monveo, Finku) and envelope apps (YNAB, Goodbudget, Copilot, Monarch). The report is `docs/design-research/reports/Riset design system Simpul.md`; its notes are next to it. A grilling session settled its 11 open decisions. Most were already fixed by the spec (Part 12, `docs/design/README.md`); the rest are recorded here.

## Decision
- Design work resumes now as document and gallery work on its own branch (`tkt-00-design-system`), parallel to TKT-03. Product screens stay on plain Flutter defaults until the owner approves the tokens.
- Order, as in `docs/design/SPEC.md`: references, visual direction, tokens, components, key-screen mockups. Each step is approved before the next.
- References: the owner collects 5 to 8 screenshots of real apps or shots in `docs/design/references/`, each with one line on what they like. Claude then proposes at most two accent directions; the owner picks one. Colors close to the Indonesian banks (orange, cyan, purple) are avoided once verified from screenshots.
- Tokens live in one file, `docs/design/tokens.json`, that later generates the Flutter theme. Mockups are real Flutter screens in a developer-only gallery, in light and dark, covered by golden tests and a contrast check. No more HTML previews.
- Confirmed, already in the spec: Plus Jakarta Sans; light and dark designed together; "kamu" with no brand nickname for the user; "Rp1.240.000" with no space; green for inflow, red only for overspent, amber for warnings; four tabs Home, Amplop, Kekayaan, Lainnya with a floating Add button; brightness raised on Android card detail, hint on PWA.
- New behaviour (spec 12.2 updated in the same change):
  - Home opens with the Dana Bebas banner as its single hero number, in three states with text: positive (amount and "Alokasikan"), zero ("Semua uang sudah punya Amplop"), negative (amount with minus and "Perbaiki"). Net worth becomes a compact row with a hide-balance eye toggle.
  - Saving a transaction returns to the previous screen with a "Batalkan" SnackBar for about 5 seconds; tapping it posts a reversal (BR-06). ResultView is kept for FX transfers, settling a recurring item, and failures.
- No Liquid Glass and no blur materials: Flutter's Cupertino widgets do not support Liquid Glass yet (flutter/flutter#170310, open on 2026-11-22), and blur costs frame time on the PWA.
- Android home-screen widget and app shortcut are not in v1.0; they go to the backlog (18.4).
- Spec record: D-55 to D-58 (Part 18).

## Consequences
- TKT-07 (onboarding) still needs approved tokens and components before it starts; the deadline in D-51 is unchanged.
- The undo SnackBar sends its reversal with its own `Idempotency-Key`. If the reversal is rejected (an account would go below zero, BR-06), the app shows the API error instead of hiding it.
- Golden tests become part of the widget test suite once the gallery exists; they render with the bundled font, so they do not depend on the host's fonts.
- The research marks several facts as unverified (Dribbble shots not viewed, bank colors from memory, Monveo identified with about 70% confidence). They inform directions only and are checked against screenshots before any color is chosen.

## Alternatives
Keep the pause until TKT-07 (rejected: the owner wants to decide direction now while the API work continues); mockups in Figma by the owner (rejected: a second tool to keep in sync with code); HTML mockups (rejected: the D-51 drafts were HTML and did not show real font rendering, dark mode or text scaling); five tabs including Transaksi, Tagihan and Kartu from the research (rejected: no evidence strong enough to change the spec's navigation; revisit after mockups because Cards sit two taps deep under Lainnya).
