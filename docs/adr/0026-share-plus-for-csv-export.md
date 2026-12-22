# ADR-0026: share_plus to hand the CSV export to the user

Date: 2026-12-22. Status: Accepted (owner chose it in chat on 2026-12-22 over a clipboard copy). Relates to FR-SYS-08, TKT-33, D-94, CLAUDE.md ("no new dependency without an ADR").

## Context
`GET /export/journals.csv` returns the file (D-94). The Settings action has to put that file in the user's hands. The app has no way to save or send a file: no file picker, no share sheet, no `path_provider`. Android keeps app files private, so a file the app writes is unreachable for the user unless another app is handed a content URI (a `FileProvider`) or the user picks a destination (Storage Access Framework).

## Decision
1. Add `share_plus ^13.3.1` (runtime dependency; it brings `cross_file`, `share_plus_platform_interface` and the `url_launcher` platform packages, seven entries in `pubspec.lock`). The app builds the file in memory (`XFile.fromData`, name `simpul-journals-YYYY-MM-DD.csv`, `text/csv`) and opens the system share sheet. On Android the user can save it to Drive or Files, mail it, or open it in a spreadsheet; the plugin owns the temporary file and the `FileProvider`.
2. The app reaches it only through `FileSharer` (`apps/mobile/lib/core/file_sharer.dart`), as `ScreenBrightness` is reached, so tests never open a share sheet and the plugin can be replaced without touching a screen.
3. The file is kept in memory and in the plugin's cache, never in a place the user did not choose. Nothing is logged about it: it holds notes, account names and amounts.
4. The PWA uses the same call with `downloadFallbackEnabled: true`: where the browser has the Web Share API for files (phones) it opens the share sheet, and elsewhere (a desktop browser) the plugin downloads the file itself. No code of our own is needed for the download.

## Consequences
- One new dependency, maintained by the Flutter community packages team, with native Android, iOS and web parts. It adds to the APK size and to the supply-chain surface, and `flutter pub outdated` must keep watching it.
- Android users get a real `.csv` file. PWA users get the share sheet on a phone and a plain download on a desktop browser. Neither the web share sheet nor the download tells the app what the user did, so the app reports nothing after it (the plugin answers `unavailable` for that case).
- The Settings action works only for a user the server holds (a demo on sample data has nothing to export, D-75).

## Alternatives
- Copy the CSV to the clipboard: no dependency, but the user pastes text instead of getting a file, and the Android clipboard limit (about 1 MB) cuts a long history. The owner declined it.
- A `MethodChannel` and a Kotlin `FileProvider` of our own, as brightness does: no dependency, but about 60 lines of native code to maintain for Android only, and nothing for the web.
- `file_picker` to save: a larger plugin than sharing needs, for a save dialog.
