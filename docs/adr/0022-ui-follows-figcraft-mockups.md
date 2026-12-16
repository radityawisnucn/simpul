# ADR-0022: The Flutter UI follows the FigCraft mockups; design pause lifted

Date: 2026-12-14. Status: Accepted (owner asked for the screens to match FigCraft). Lifts D-51. Replaces the "screens stay plain" note of ADR-0014 for screens that have a mockup.

## Context
The mockups in `docs/design/figcraft/` (local file, not in git) cover the app in light and dark. The Flutter app still showed default Material widgets, so the owner could not judge the product by looking at it. The owner works screen first: see the screen, check it against the mockup and `docs/spec`, then build the backend.

## Decision
- The mockup is the visual reference. `docs/spec` stays the source of truth for behaviour; where the two disagree, the difference is listed in the ticket, not silently resolved.
- Screens are converted by hand from a small base, not by a code generator:
  1. Colours come from the FigCraft export `docs/design/colors/amethyst_colors.dart`, copied verbatim to `lib/core/design/tokens.dart`. A test fails when the two differ.
  2. `lib/core/design/simpul_theme.dart` turns tokens into light and dark `ThemeData` (Plus Jakarta Sans, bundled; 4 px type scale).
  3. Shared widgets in `lib/core/design/` cover what the theme cannot.
  4. Vector art is drawn by `CustomPainter` from the exported SVG path data. No SVG package.
  5. `tool/` style screenshot test renders screens at 390 x 844 for side-by-side comparison with the mockup. It is opt-in and not a CI golden, because font rendering differs between macOS and Linux.
- Backend behaviour does not change in a UI slice. Semantics identifiers are never renamed.
- Features drawn in the mockups but absent from the spec are not built until an ADR adds them: Space, voice entry, streak and badges, spending calendar, per-budget summary, PIN and biometric lock.

## Consequences
- Screens without a backend render with sample data behind the same controllers, and switch to the API when the ticket that owns the endpoint lands.
- ADR-0019 (palette, navigation) is what the mockups use; this ADR applies it to code.
- A generator (absolute-positioned output without semantics or localisation) was rejected.
