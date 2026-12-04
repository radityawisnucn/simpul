# Design Gallery (step 4, slice 1) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use subagent-driven-development (recommended) or executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A debug-only `/dev/gallery` route that shows tokens and five core components in light/dark at 1× and 2× text, with golden tests.

**Architecture:** Shared components live in `lib/core/design/widgets/`, styled only from `simpulTheme()` and `SimpulColors`. Money formatting is one pure function. The gallery is a feature screen (`lib/features/gallery/`) registered in `buildRouter()` only when `kDebugMode`. Product screens are untouched.

**Tech Stack:** Flutter, go_router, intl, flutter_test goldens. No new dependency.

**Spec:** `docs/design/DESIGN.md` (sections 3 to 8), spec 12.2 to 12.4, owner answers 2026-12-05 (Q1 to Q5).

## Global Constraints

- Component copy in `app_id.arb` + `app_en.arb`; gallery chrome labels may be literal (dev tool, commented).
- Every interactive widget wrapped in `Semantics(identifier: SemanticsIds.x)`.
- Money: int minor units; IDR 0 decimals, USD 2; minus sign U+2212; `Rp` with no space.
- Goldens tagged `golden`; CI runs `flutter test --exclude-tags golden`.
- No styling of product screens; `SimpulApp` keeps the default theme.

## Review Focus

1. Large negative and zero amounts: `formatMoney(0)`, `formatMoney(-45000)`, 13-digit amounts wrap at 2× instead of clipping (golden at 2×).
2. Unknown currency code must throw, not print a wrong symbol (unit test).
3. Amplop overspent (`remaining < 0`) and zero budget (no divide by zero) (widget test).
4. Release builds must not expose the gallery (router test asserts route exists only under `kDebugMode`, which tests run in).
5. Goldens render Plus Jakarta Sans, not the Ahem test font (font loaded in golden setup).

---

### Task 1: `formatMoney` + `MoneyText`
- Create `lib/core/design/money.dart`: `String formatMoney(int minor, {required String currency, required String locale})`; `MoneyText(minor, currency:, style:)` reads locale from `Localizations.localeOf`, sets `semanticsLabel` to the formatted value with the currency word.
- Test `test/core/design/money_test.dart`: `Rp1.240.000`, `−Rp45.000`, `Rp0`, `US$12,50` (id), `Rp1,240,000` (en), unknown currency throws `ArgumentError`.

### Task 2: Button and component themes in `simpulTheme()`
- Filled/outlined/text button themes: min height 52, radius `SimpulRadius.md`, label `SimpulType.headline`.
- Test in `simpul_theme_test.dart`: filled button `minimumSize` height 52 and shape radius 16.

### Task 3: `AllocationRibbon`, `FreeFundsBanner`
- `lib/core/design/widgets/allocation_ribbon.dart`: `AllocationRibbon(segments: List<({Color color, int minor})>)`, 8 pt high, 2 pt gaps, flex by amount; empty list draws a `surfaceContainer` track.
- `lib/core/design/widgets/free_funds_banner.dart`: `FreeFundsBanner(amountMinor:, currency:, segments:, onAllocate:, onFix:)`; three states by sign; copy keys `freeFundsLabel`, `freeFundsAllocate`, `freeFundsAllSet`, `freeFundsNegative`, `freeFundsFix`; ids `home.allocate.button`, `home.fixFreeFunds.button`.
- Tests: each state shows its text and only its button; negative uses `overspentContainer` background.

### Task 4: `AmplopRow`, `EmptyState`
- `AmplopRow(name:, color:, spentMinor:, budgetMinor:, currency:)`: monogram (initials, 40 pt, `onAmplop`), "X dari Y", remaining right-aligned, 6 pt bar; overspent shows "Lebih X" in `overspent`; budget 0 → empty bar.
- `EmptyState(line1:, line2:, actionLabel:, onAction:, actionId:)`: two-tone text, one filled button, solid `outline` border (dashed dropped: needs a custom painter for no functional gain).
- Tests: overspent text, zero budget renders, two-tone colors.

### Task 5: Gallery screen + route
- `lib/features/gallery/presentation/gallery_screen.dart`: dark toggle, 2× text toggle, sections Warna, Tipografi, Amplop, Komponen (example data, labeled "Contoh").
- `router.dart`: `if (kDebugMode) GoRoute(path: '/dev/gallery', …)`.
- Test: `/dev/gallery` renders and the dark toggle switches `Theme.of(context).brightness`.

### Task 6: Goldens + CI
- `test/golden/gallery_golden_test.dart` (`@Tags(['golden'])`), loads Plus Jakarta Sans via `FontLoader`, renders the component column for light/dark × 1.0/2.0 at 390 pt wide.
- `dart_test.yaml` declares tag `golden`; `.github/workflows/mobile.yml` uses `flutter test --exclude-tags golden`.
- Verify: `flutter test`, `dart format`, `flutter analyze`, run the gallery in the browser pane and click through.
