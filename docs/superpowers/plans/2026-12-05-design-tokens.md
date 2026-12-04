# Design Tokens Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use subagent-driven-development (recommended) or executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** One token file (`docs/design/tokens.json`) that generates Dart constants and a light/dark `ThemeData`, guarded by a contrast test and a drift test.

**Architecture:** `tokens.json` is the source. `apps/mobile/tool/gen_tokens.dart` renders `lib/core/design/tokens.g.dart` (typed constants) and runs `dart format` on it. Hand-written `lib/core/design/simpul_theme.dart` maps the constants to `ColorScheme`, `TextTheme` and one `ThemeExtension` (`SimpulColors`). The theme is not wired into `MaterialApp` yet: product screens stay plain until the owner approves the tokens (ADR-0014).

**Tech Stack:** Flutter 3 / Dart 3.11, `dart:convert`, `dart:io`, flutter_test. No new dependency.

**Spec:** `docs/design/DESIGN.md` (sections 3 to 6, 10), ADR-0014, D-59.

## Global Constraints

- Values copied exactly from DESIGN.md 3.2, 3.3, 3.4, 4, 5, 6.
- Every text pair ≥ 4.5:1, outline and Amplop fills vs surface ≥ 3:1, in light and dark.
- Generated code is never edited by hand; `make generate` regenerates it.
- `dart format --set-exit-if-changed lib test` and `flutter analyze` stay clean.
- Font family `Plus Jakarta Sans`; the font asset is not bundled yet (needs owner OK to download), so the family falls back until then.

## Review Focus

1. tokens.json edited without regenerating → drift test fails (Task 1).
2. A dark-mode value copied from light → contrast test catches pairs below 4.5 (Task 1).
3. Text scaling: TextStyles use `height` ratios, no fixed line boxes (Task 1, checked by the type test).
4. Money styles must use tabular figures (Task 1 test).
5. Theme brightness mismatch (dark tokens in light theme) → theme test asserts both (Task 2).

---

### Task 1: tokens.json, generator, contrast and drift tests

**Files:**
- Create: `docs/design/tokens.json`
- Create: `apps/mobile/tool/gen_tokens.dart`
- Create: `apps/mobile/lib/core/design/tokens.g.dart` (generated)
- Create: `apps/mobile/test/core/design/tokens_test.dart`
- Modify: `Makefile` (`generate` target)

**Interfaces:**
- Produces: `class SimpulColorTokens` (const, one `Color` field per role in DESIGN.md 3.2 and 3.3 plus `onOverspentContainer`, `onWarningContainer`, `onAmplop`); `const simpulLight`, `const simpulDark`; `const simpulAmplopLight`, `simpulAmplopDark` (`List<Color>`, 8 each, DESIGN.md 3.4 order); `abstract final class SimpulSpace` (`s0 … s48`), `SimpulRadius` (`xs 8, sm 12, md 16, lg 20, sheet 28`), `SimpulType` (TextStyles per DESIGN.md 4), `SimpulMotion` (`fast`, `base`, `slow` Durations); `String renderTokens(Map<String, dynamic>)` in the tool.

- [ ] Step 1: write `tokens_test.dart`: contrast pairs ≥ 4.5 (text) / ≥ 3 (outline, Amplop fill vs surface) for both modes; `simpulLight.primary == Color(0xFF181A8A)`; money styles contain `FontFeature.tabularFigures()`; drift: `renderTokens(json)` formatted equals the committed `tokens.g.dart`.
- [ ] Step 2: run `flutter test test/core/design/tokens_test.dart`, expect compile failure (no tokens).
- [ ] Step 3: write tokens.json and the generator; run `dart run tool/gen_tokens.dart`.
- [ ] Step 4: run the test, expect PASS.

### Task 2: ThemeData builder

**Files:**
- Create: `apps/mobile/lib/core/design/simpul_theme.dart`
- Create: `apps/mobile/test/core/design/simpul_theme_test.dart`

**Interfaces:**
- Consumes: Task 1 constants.
- Produces: `ThemeData simpulTheme(Brightness brightness)`; `class SimpulColors extends ThemeExtension<SimpulColors>` with `final SimpulColorTokens tokens; final List<Color> amplop;`.

- [ ] Step 1: test: `simpulTheme(Brightness.dark).colorScheme.primary == Color(0xFFB8BAFF)`, `scaffoldBackgroundColor == Color(0xFF0D0E14)`, `extension<SimpulColors>()!.amplop.length == 8`, `textTheme.bodyLarge!.fontSize == 17`, light equivalents.
- [ ] Step 2: run, expect FAIL.
- [ ] Step 3: implement.
- [ ] Step 4: `flutter test` (whole suite), `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`: all clean.
