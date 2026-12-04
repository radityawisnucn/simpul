# Design Gallery Slice 2 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use subagent-driven-development (recommended) or executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Entry and feedback components in the gallery: monograms, amount numpad, picker sheet, undo SnackBar, and the four data states.

**Architecture:** Same as slice 1: widgets in `lib/core/design/widgets/`, styled from `simpulTheme()`, copy in ARB, shown in `GalleryScreen`, covered by widget tests and goldens. Review sheet, result view and charts are slice 3.

**Spec:** `docs/design/DESIGN.md` 5 and 7, spec 12.2 (Add transaction, pickers), 12.3 inventory, D-57 (undo).

## Global Constraints
- Same as `2026-12-05-design-gallery.md`. Touch targets ≥ 44 (keys 64). No new dependency.

## Review Focus
1. Numpad overflow: more than 15 digits is ignored, not wrapped into a negative int (unit test).
2. Backspace on 0 stays 0; "000" on 0 stays 0 (unit test).
3. USD entry: typing 1,2,5,0 gives 1250 minor = US$12,50 (unit test).
4. Picker sheet returns null on Batal, the value on tap (widget test).
5. Undo SnackBar calls `onUndo` once and lasts 5 s (widget test).

### Task 1: `Monogram`
`Monogram(label:, color:, shape: MonogramShape.circle|square)`: initials of up to two words, 40 pt, `onAmplop` text, not text-scaled, hidden from semantics. `AmplopRow` switches to it (square). Institutions use circle.

### Task 2: Numpad
`int numpadPress(int minor, String key)` keys `'0'`–`'9'`, `'000'`, `'del'`; cap 15 digits. `AmountNumpad(minor:, currency:, onChanged:, availableMinor:)`: `moneyLarge` display (`addTxn.amount.display`), optional "Saldo tersedia {amount}" footnote, 4×3 keys 64 pt, ids `numpad.key<k>.button` via `SemanticsIds.numpadKey(k)`.

### Task 3: Picker sheet
`Future<T?> showPickerSheet<T>(context, {title, groups: List<PickerGroup<T>>})`; `PickerGroup(label, items: List<PickerItem<T>>)`; `PickerItem(value, title, subtitle, color)`. Drag handle, radius 28 top, "Batal" (`picker.cancel.button`), rows with circle monogram and balance, ids `picker.item.<index>`.

### Task 4: Feedback and states
- `showUndoSnackBar(context, {message, onUndo})`: 5 s, action "Batalkan" (`snackbar.undo.button`).
- `SkeletonList(rows)`, `ErrorState(message, requestId, onRetry)` ("Kode: …", "Coba lagi"), `OfflineBanner()`, `StaleRateCaption(date)` ("Kurs per 2 Des").
- Theme: `bottomSheetTheme` (radius 28, drag handle), `snackBarTheme` (floating).

### Task 5: Gallery + goldens
Add a "Entri dan status" section to `GalleryScreen` (all controls show the "Contoh" SnackBar or open the real sheet). Golden `entry_<mode>_<scale>x.png` for monograms, numpad, states.
