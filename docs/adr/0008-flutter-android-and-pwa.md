# ADR-0008: Flutter for Android APK and PWA instead of App Store

Date: 2026-12-03. Status: Accepted.

## Context
Most of the owner's friends use iPhones. TestFlight and Sign in with Apple need the paid Apple Developer Program (US$99/year), which is not affordable. A free Apple ID only installs on the owner's own phone for 7 days. Visitors need a zero-install demo.

## Decision
One Flutter codebase with an iOS-first design (Apple HIG):
- Android: signed APK on GitHub Releases.
- iOS and desktop: the Flutter web build as a PWA on Cloudflare Pages, installed with Safari "Add to Home Screen". The same link is the public demo.
- Platform differences (brightness, biometrics, local notifications, token storage) go through one `PlatformCapabilities` provider (spec 12.7). Above 600 px the app renders centered at 430 px.
- The owner can still run a native iOS build on their own iPhone through Xcode for checks.

## Consequences
No store fees or reviews. The PWA lacks brightness control, biometrics and notifications; the first load is heavier (2–3 MB). Flutter web draws on a canvas, so semantics identifiers are required for Playwright.

## Alternatives
SwiftUI (rejected: no Android, no browser demo); TestFlight (rejected: cost); AltStore (rejected: too technical for friends).
