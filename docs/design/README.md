# Design system: RESUMED (document work only)

Paused on 2026-12-03 (D-51) because the first drafts read as generic AI output. Resumed on 2026-12-05 (D-55, [ADR-0014](../adr/0014-resume-design-system.md)) after research: [`docs/design-research/reports/Riset design system Simpul.md`](../design-research/reports/Riset%20design%20system%20Simpul.md).

Product screens still use plain unstyled Flutter defaults until the owner approves the tokens.

## Steps (each approved before the next)
1. **References**: the owner fills [`references/`](references/README.md). Done 2026-12-05 (58 screenshots, analysis in `references/analysis/`).
2. **Direction**: five-color palette, approved 2026-12-05 (D-60, replaced D-59's Tinta Indigo). Rules in [`DESIGN.md`](DESIGN.md).
3. **Tokens**: approved 2026-12-05. [`tokens.json`](tokens.json) generates `apps/mobile/lib/core/design/tokens.g.dart`; `simpulTheme()` builds light and dark `ThemeData`. Contrast and drift are unit-tested.
4. **Components** ← current step. Slice 1 done: gallery at `/#/dev/gallery`. Easiest: `make gallery`, then open http://localhost:5050/#/dev/gallery (or tap "Buka galeri desain (debug)" on Welcome). Debug run: `cd apps/mobile && flutter run -d chrome --web-port 5050` (port 5050 is the API's allowed origin; the demo button also needs `make dev-db` and `cd apps/api && make run`), `MoneyText`, `FreeFundsBanner`, `AmplopRow`, buttons, `EmptyState`; goldens in `apps/mobile/test/golden/` (macOS only, `flutter test --tags golden`, refresh with `--update-goldens`). Slice 2 done: `Monogram`, `AmountNumpad`, `showPickerSheet`, `showUndoSnackBar`, `SkeletonList`, `ErrorState`, `OfflineBanner`, `StaleRateCaption`. Next slice: review sheet, result view, target ring, overspent badge, currency toggle, charts.
5. **Mockups**: the key screens listed in `SPEC.md`, in the gallery.

## Already decided
Plus Jakarta Sans; light and dark designed together; "kamu", no brand nickname; "Rp1.240.000"; five colors (D-60: ink, paper, indigo `#3020F2`, yellow accent, lavender; red only for overspent, no gradient yet); floating labeled nav pill (D-61); four tabs (Home, Amplop, Kekayaan, Lainnya) plus a floating Add button; Free Funds banner as Home's single hero number (D-56); "Batalkan" SnackBar after save (D-57); no Liquid Glass or blur (D-58); contrast check and golden tests as the two test seams.

## Files
- `DESIGN.md`: approved direction, token values and component rules.
- `SPEC.md`: the TKT-00 design spec draft (user stories still valid).
- `references/`: owner's visual references.
- `preview/directions.html`: the rejected 2026-12-03 drafts. Do not reuse their colors or layout.
