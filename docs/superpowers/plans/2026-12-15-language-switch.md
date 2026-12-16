# Language Switch Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use subagent-driven-development. Steps use checkbox (`- [ ]`) syntax.

**Work in:** `/Users/radityawisnu/Coding/simpul/.claude/worktrees/lang-toggle` (branch `tkt-14-home-ui`, local only). Copy this plan to `docs/superpowers/plans/2026-12-15-language-switch.md` there in Task 1's commit.

**Goal:** Let the user pick the app language in Settings (follow the device, Bahasa Indonesia, English) and keep the choice across launches (NFR-I18N-01).

**Architecture:** A Riverpod `AsyncNotifier` holds the chosen `Locale?` (null = follow the device) and persists it with `flutter_secure_storage`, already a dependency (Keystore on Android, `localStorage` on the PWA). `SimpulApp` feeds it to `MaterialApp.router`. Texts stay in gen-l10n ARB files. Server sync (`PATCH /me` → `users.locale`) comes with TKT-07, which owns the locale step of onboarding.

**Tech Stack:** Flutter, flutter_riverpod 3, flutter_secure_storage 11, gen-l10n (ARB), go_router.

**Spec:** `docs/spec/02-requirements.md` NFR-I18N-01 ("UI in Indonesian and English, auto-detected from the device, switchable in Settings"), FR-ONB-02 (locale id or en).

## Global Constraints

- No new dependency (CLAUDE.md: a new dependency needs an ADR).
- Every interactive widget has `Semantics(identifier: SemanticsIds.x)` named `screen.element.kind`.
- No hard-coded UI strings: keys go into both `app_id.arb` and `app_en.arb`; run `flutter gen-l10n`; never edit `lib/l10n/gen/` by hand.
- Language names are endonyms and the same in both ARB files: "Bahasa Indonesia", "English".
- Do not check `kIsWeb` in UI code; use `PlatformCapabilities` (not needed here: the same storage works on both).
- Use the house components (`RowCard`, `NavRow`, `SimpulPage`) the way `settings_screen.dart` does.
- Verify with `cd apps/mobile && flutter analyze && flutter test`.

## Review Focus

1. A stored value that is neither `id` nor `en` (old or corrupt) → treated as "follow the device", no crash.
2. Choosing "follow the device" deletes the stored value (not stores a sentinel).
3. The first frame before storage is read follows the device (no crash on `AsyncLoading`).
4. Tests that pass `SimpulApp(locale: ...)` keep pinning the language over any stored choice.
5. Every text on screen switches immediately after picking a language, without restarting the app.

---

### Task 1: Locale controller, app wiring, ARB parity

**Files:**
- Create: `apps/mobile/lib/app/locale_controller.dart`
- Modify: `apps/mobile/lib/app/app.dart`
- Test: `apps/mobile/test/settings/locale_controller_test.dart`, `apps/mobile/test/l10n_parity_test.dart`

**Interfaces:**
- Produces:
  ```dart
  /// null = follow the device.
  class LocaleController extends AsyncNotifier<Locale?> {
    Future<void> set(Locale? locale); // writes 'id' / 'en' under key 'locale', or deletes the key for null
  }
  final localeControllerProvider = AsyncNotifierProvider<LocaleController, Locale?>(LocaleController.new);
  final localeStorageProvider = Provider<FlutterSecureStorage>((ref) => const FlutterSecureStorage());
  ```
- `SimpulApp`: `locale: locale ?? ref.watch(localeControllerProvider).value`.

- [ ] **Step 1: Failing tests** (`FlutterSecureStorage.setMockInitialValues({...})` in `setUp`):
  - `stored id is loaded`: mock `{'locale': 'id'}` → `await container.read(localeControllerProvider.future)` is `Locale('id')`.
  - `unknown value follows the device`: mock `{'locale': 'fr'}` → `null`.
  - `set(en) persists and set(null) deletes`: after `set(Locale('en'))` a fresh container reads `Locale('en')`; after `set(null)` a fresh container reads `null` and storage has no `locale` key.
  - `SimpulApp follows the stored choice`: pump `ProviderScope(child: SimpulApp())` with mock `{'locale': 'en'}`, settle → `AppLocalizations` of a descendant has `localeName == 'en'`; with `SimpulApp(locale: Locale('id'))` the pinned `id` wins.
  - `l10n_parity_test.dart`: decode `lib/l10n/app_id.arb` and `app_en.arb`, compare the sets of keys that do not start with `@` → equal (print the difference on failure).
- [ ] **Step 2: Run** `cd apps/mobile && flutter test test/settings/locale_controller_test.dart test/l10n_parity_test.dart` → FAIL.
- [ ] **Step 3: Implement** the controller and the one-line `app.dart` change.
- [ ] **Step 4: Run** `flutter analyze && flutter test` → PASS.
- [ ] **Step 5: Commit** `feat(mobile): keep the chosen language across launches (NFR-I18N-01)` (include this plan file).

### Task 2: Language row in Settings

**Files:**
- Modify: `apps/mobile/lib/features/settings/presentation/settings_screen.dart`, `apps/mobile/lib/core/semantics_ids.dart`, `apps/mobile/lib/l10n/app_id.arb`, `apps/mobile/lib/l10n/app_en.arb` (+ regenerated `lib/l10n/gen/`)
- Test: `apps/mobile/test/settings/language_setting_test.dart`

**Interfaces:**
- Consumes: `localeControllerProvider`, `LocaleController.set`.
- Semantics ids: `settings.language.button`, `settingsLanguage.system.option`, `settingsLanguage.id.option`, `settingsLanguage.en.option`.
- ARB keys: `settingsLanguage` (id "Bahasa", en "Language"), `languageSystem` (id "Ikuti perangkat", en "Follow device"), `languageIndonesian` ("Bahasa Indonesia" in both), `languageEnglish` ("English" in both).

- [ ] **Step 1: Failing widget test** `language_setting_test.dart` (pump the Settings screen inside `ProviderScope` + `MaterialApp` wired to `localeControllerProvider`, storage empty, device locale `id`): the row shows `Bahasa` with value `Ikuti perangkat`; tap `settings.language.button`, tap `settingsLanguage.en.option` → the row label reads `Language` without a restart, its value reads `English`, and storage holds `en`; open again and pick `settingsLanguage.system.option` → back to Indonesian, storage has no `locale` key.
- [ ] **Step 2: Run** the test → FAIL.
- [ ] **Step 3: Implement**: a `NavRow` in the "You" section (`label: l10n.settingsLanguage`, `value`: the current choice's name), opening a modal bottom sheet with three radio rows (current one selected), each wrapped in `Semantics(identifier: ...)`; picking one calls `set` and closes the sheet. Add the four ARB keys to both files and run `flutter gen-l10n`.
- [ ] **Step 4: Run** `flutter analyze && flutter test` → PASS.
- [ ] **Step 5: Commit** `feat(mobile): language choice in Settings (NFR-I18N-01)`.
