# ADR-0027: PWA caching and the "new version" prompt without Flutter's service worker

Date: 2026-12-22. Status: Accepted (owner accepted the proposal in chat on 2026-12-22; built in branch `tkt-22-pwa-polish`). Relates to NFR-PERF-03, FR-CRD-02, TKT-22, spec 15.4 ("the app shows New version available, reload when the service worker updates").

## Context
Spec 15.4 and NFR-PERF-03 assume the service worker Flutter used to generate: it cached the build and told the page when a new build arrived. The Flutter in use (3.41, `flutter build web --release --no-web-resources-cdn`) no longer does that. Its `build/web/flutter_service_worker.js` is a stub that unregisters itself and reloads its clients, kept only so old installs clean up. So today the PWA has no service worker at all: nothing is cached by us, there is no offline start, and no signal that a new build exists. A user who left the tab or the home-screen app open keeps running the old `main.dart.js` until a reload.

What the browser does without one: Cloudflare Pages answers with `ETag` and revalidation, so a repeat load revalidates every file (fast but not offline, and `main.dart.js` is about 3 MB plus CanvasKit about 7 MB on a cold cache).

## Decision (proposed)
1. **Update prompt, no service worker.** `web/boot.js` fetches `version.json` (Flutter writes it with `version` and `build_number`) with `cache: 'no-store'` when the page becomes visible again and every 30 minutes, and compares it with the value read at load. On a difference it shows a small bar, "Versi baru tersedia. Muat ulang." / "New version available. Reload.", with one button that reloads. The bar is plain DOM from the external script, so the CSP needs nothing new. The deploy stamps `build_number` (`flutter build web --build-number=<commit count>`), so every deploy differs; TKT-02D's pipeline must pass it, or the prompt never fires. A tab opened in the background still reads its own build at load. The prompt text follows the browser's language, not the app's setting.
2. **Cache by headers.** `web/_headers` gives `main.dart.js`, `canvaskit/*` and `assets/*` `Cache-Control: public, max-age=0, must-revalidate` (already the Pages default) and `version.json` and `index.html` `no-store`. Repeat loads stay conditional requests, which meets "under 2 s" on 4G without a worker.
3. **No offline start for the PWA.** The offline copy of member cards (FR-CRD-02) is the card cache of ADR-0025, which needs the app shell to be loaded first; a PWA opened with no network shows the browser's offline page. Accepted until a worker is justified.

## Consequences
- About 40 lines of JS and one `_headers` stanza; no dependency and no generated worker to debug. The prompt works the same on Android Chrome, desktop and iOS Safari (a home-screen app on iOS does not reload on its own).
- The spec wording "when the service worker updates" becomes "when `version.json` changes"; spec 15.4 is corrected when this is accepted.
- No offline PWA, and the 2 s repeat-load figure rests on conditional requests rather than a cache hit; measure it on staging (TKT-02D) and revisit.

## Alternatives
- Our own service worker: a hand-written `sw.js` that precaches the build's file list and prompts on `updatefound`. Gives offline start and instant repeat loads, but needs a build step that lists the files with hashes, careful versioning (a stale worker can pin users on a broken build), and a real-browser test for each browser. About 150 lines plus a CI script. Choose it if the owner wants the PWA usable with no signal.
- Workbox: the same worker with a library and a build tool; a new dependency and a Node step in the Flutter build.
- Do nothing: users stay on old builds until they reload by hand, and the API contract can move under them.
