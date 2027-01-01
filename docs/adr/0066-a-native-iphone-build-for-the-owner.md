# ADR-0066: A native iPhone build for the owner

Date: 2026-12-28. Status: Accepted (owner asked for it in chat on 2026-12-28, after installing the app on their own iPhone; the choices below are the implementer's). Adds to ADR-0008, which stands: friends and visitors on an iPhone still use the PWA. Adds D-141.

## Context
ADR-0008 allows a native build on the owner's own iPhone, but the repository had no `ios/` folder, so each attempt started from the Flutter template: its icon, a minimum iOS version that Xcode 27 no longer accepts, and an Apple team id written into a project file. Without the Local Network permission the app opens and cannot reach the API on the Mac, with nothing to say why.

## Decision
1. **`apps/mobile/ios/` is in the repository**, bundle id `id.simpul.simpul`, iOS 15 and above. It is for the owner's own phone, installed over a cable. No App Store, no TestFlight, no CI job.
2. **The signing team stays out of git.** `ios/Flutter/Signing.xcconfig` (ignored) holds `DEVELOPMENT_TEAM`; the build settings include it when it is there.
3. **The app says why it needs the local network**, in Indonesian and English. A build that talks to a public API does not need the permission and is never asked.
4. **`IosCapabilities`**: no brightness control, biometrics or notifications, since nothing native backs them yet. The card shows the hint to raise the brightness instead of claiming that it did. Voice input and the streak sound are absent in the same way: their channels answer "not available".
5. **The API sees `X-Client: android`.** That value means "the refresh token travels in the body and is kept by the app", which is what an iPhone needs too (Keychain, through `flutter_secure_storage`).
6. **The icon is the knot**, white on Amethyst 500, drawn from `KnotPaths` by `tool/app_icon.dart`. One 1024 px file; Xcode makes the other sizes.

## Consequences
- With a free Apple ID an install lasts 7 days, then it is built and installed again.
- Nothing in CI builds iOS, so a plugin that breaks it is noticed on the next install.
- Android and the web still show the Flutter icon.

## Alternatives
- An `ios` value for `X-Client`: a contract change on both sides for no difference in behaviour. Worth it once the API has to tell them apart.
- A macOS job in CI: minutes on every pull request for a build that one person uses.
