# Entry Screens UI Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: executing-plans for tasks 1, 2 and 5; subagent-driven-development for tasks 3 and 4. No commits: the owner has not asked for one.

**Goal:** The splash, welcome, register, login and password-reset screens match the FigCraft mockups in light and dark, still wired to the existing API.

**Architecture:** Tokens to `ThemeData` to a few shared widgets to screens. Controllers and repositories stay as they are (they are the ViewModel and data layers).

**Tech Stack:** Flutter, Riverpod, go_router. No new packages.

**Spec:** `docs/adr/0022-ui-follows-figcraft-mockups.md`, `docs/spec/05-user-flows-and-screen-inventory.md` (SCR-M01 to M04), `docs/spec/12-ux-ui-design-specification.md`.

## Global Constraints

- Every existing test keeps passing. Semantics identifiers are never renamed; new interactive widgets get `screen.element.kind` ids in `lib/core/semantics_ids.dart`.
- No hard-coded UI strings: `app_id.arb` and `app_en.arb`, then `flutter gen-l10n`.
- Never check `kIsWeb` in UI code.
- No new pubspec dependency. Fonts are assets.
- Touch targets at least 44 x 44; text scales to 200% without clipping (screens scroll).
- Mockup numbers: page padding 20 (bottom action column 16); header row 52 with a 44 white circle back button; title 28/36 bold; subtitle 16/24 `textSub`; input 52 high, radius 14, `surface`, label left, value right; primary button 52 high radius 16; Google button radius 26 on `surfaceAlt`; OTP box 50 x 60 radius 14, border `primary` when empty.

## Review Focus

- Long email or English labels in a label-left field: nothing may clip or overflow.
- Keyboard open on a 375 x 667 screen: the bottom button stays reachable.
- Dark mode: every text and icon stays readable.
- Text scale 200%: no overflow stripes.
- Server field errors and form errors still appear under the right field.

---

### Task 1: Tokens, theme, font

**Files:** Create `lib/core/design/tokens.dart`, `lib/core/design/simpul_theme.dart`, `assets/fonts/*`; modify `pubspec.yaml`, `lib/app/app.dart`; test `test/design/theme_test.dart`.

**Produces:** `ThemeData simpulTheme(Brightness)`; token classes `Palet`, `Warna`, `WarnaDark`.

- [ ] Test: tokens file equals the exported file; light `colorScheme.primary` is `0xFF4A20D8`, dark is `0xFF6E4DE0`; font family is `PlusJakartaSans`. Run, watch it fail.
- [ ] Implement, run `flutter test`.

### Task 2: Shared widgets and the login screen

**Files:** Create `lib/core/design/simpul_page.dart`, `lib/core/design/simpul_field.dart`; modify `login_screen.dart`; test `test/design/simpul_field_test.dart`, `test/login_screen_test.dart`.

**Produces:** `SimpulPage({required String title, String? subtitle, Widget? back, required List<Widget> children, List<Widget> actions})`; `SimpulField({required String label, TextEditingController? controller, String? error, String? hint, bool password, TextInputType? keyboardType, Iterable<String>? autofillHints, TextCapitalization textCapitalization, ValueChanged<String>? onChanged, ValueChanged<String>? onSubmitted})`.

- [ ] Test: a password field starts obscured and the eye button shows it. Run, watch it fail.
- [ ] Implement widgets; restyle login (title "Masuk", subtitle "Selamat datang lagi.", keep the reset notice and the link to register).
- [ ] `flutter test`.

### Task 3: Register and password reset (subagent)

**Files:** modify `register_screen.dart`, `forgot_password_screen.dart`; create `lib/core/design/otp_field.dart`; arb files; tests.

**Consumes:** `SimpulPage`, `SimpulField`.

- [ ] Tests: the code field shows six boxes filled from typed digits and ignores letters; a resend button appears after 60 s and calls `requestReset` again. Watch them fail.
- [ ] Register: title "Buat akun", subtitle "Supaya datamu bisa dibuka di perangkat lain.", helper "Minimal 10 karakter.".
- [ ] Forgot: "Lupa kata sandi" / "Kami kirim kode 6 angka ke emailmu." / "Kirim kode". Code step: "Cek emailmu" / "Masukkan kode dan kata sandi baru." / six boxes / "Kirim ulang dalam 0:SS" then "Kirim ulang" / "Sandi baru" / "Simpan kata sandi". Keep the neutral "code sent if registered" notice.
- [ ] `flutter test`.

### Task 4: Splash and welcome (subagent)

**Files:** create `lib/features/welcome/presentation/knot_art.dart`, `lib/features/welcome/presentation/splash_screen.dart`; modify `welcome_screen.dart`, `router.dart`; arb files; tests.

- [ ] Test: welcome shows the headline and the notice, and its three actions keep their ids and routes. Watch it fail.
- [ ] Welcome: "Masuk" top right (`welcomeLoginButton`), knot art with labels Wallet, Pocket, Budget, Aset, headline "Uangmu, diikat jadi satu simpul.", body from the mockup, "Mulai" (`welcomeRegisterButton`), "Coba tanpa akun" (`welcomeTryDemoButton`), notice (FR-SEC-02). The mockup says "Lihat dengan data contoh"; demo has no sample data until TKT-31, so the label stays.
- [ ] Splash: `primary` background, "Simpul" wordmark, no logo until the owner supplies one.
- [ ] `flutter test`.

### Task 5: Compare and verify

**Files:** create `test/design/screenshot_test.dart` (skipped unless `--dart-define=SHOTS=true`); modify `docs/spec/05`, `docs/spec/18` (D-74), `docs/adr/README.md`, `CLAUDE.md`.

- [ ] Render each screen light and dark, compare with the mockup, fix differences.
- [ ] `dart format`, `flutter analyze`, `flutter test`, `flutter build web --release`, check in the iOS Simulator.
- [ ] One fresh reviewer over the whole diff.
