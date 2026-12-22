# ADR-0024: QR encoder for member cards

Date: 2026-12-18. Status: Accepted 2026-12-22 (owner decision in chat: option A, the `qr` package). Relates to D-07, D-83, D-84, FR-CRD-01, FR-CRD-02.

## Context
FR-CRD-01 lists four code formats: QR, CODE128, EAN13, CODE39, and the API default for a new card is QR. The app draws the three linear codes itself (`apps/mobile/lib/features/cards/domain/barcode.dart`, about 120 lines of tables, no dependency). It has nothing that turns a number into a QR matrix. QR needs a version choice, a Reed-Solomon error-correction code over GF(256), eight mask patterns and a penalty score to pick one, and format and version information. The code reads cards at a till, so a wrong module is a card that does not scan, and nobody here can test a scan on a phone camera in CI.

CLAUDE.md forbids a new dependency without an ADR. D-07 names `qr_flutter` and `barcode_widget` as the intended libraries but no ADR accepted them and neither is in `pubspec.yaml`.

Before this decision the app showed a QR card's number as text with a notice and did not offer QR in the new-card form. Now it draws the code, offers QR in the form (default stays CODE128) and keeps the format of a QR card when it is edited. The notice remains only for a number the format cannot draw.

## Decision
Add the `qr` package (pure Dart, no platform code, the encoder `qr_flutter` itself is built on) and draw the matrix with the existing `BarcodePainter` approach: black modules on the white panel with a four-module quiet zone. Do not add `qr_flutter` (it brings a widget and image code the app does not need) or `barcode_widget` (the three linear codes already work and have tests).

Pin the version in `pubspec.yaml` (`qr: 4.0.0`). Tests encode known values and compare the module matrix with matrices from an independent encoder (Python `qrcode`), kept as fixtures; the mask is forced to the one `qr` chooses because `qr` scores masks differently from the spec, and any mask scans. OpenCV also decoded every fixture matrix back to its value. One manual check on a device is still open before TKT-21 is closed: scan the drawn code with the phone's own camera.

Then: offer QR in the form (default stays CODE128 in the form, as today), and validate QR as printable ASCII up to 64 characters (BR-40 already says so; at 64 bytes level M fits in version 5, which the app uses and `barcode_test.dart` asserts).

## Consequences
- One small, widely used dependency with no native code; PWA and Android behave the same.
- The owner must accept a package maintained outside this repository for a function that decides whether a card scans.
- Cards created on another client as QR start drawing as soon as this lands; no data change.

## Alternatives
- Write the encoder in the repository (about 300 lines plus tests). No dependency, but the app owns the Reed-Solomon and mask code, and it is only as good as the fixtures we can produce without a scanner in CI. Reasonable if the owner wants zero new packages.
- `qr_flutter`: the library D-07 named. Heavier, and it renders to its own widget, so the white panel and quiet zone would be its choice, not the card screen's.
- Drop QR from FR-CRD-01 and from the API enum. Smallest change, but QR is the format most loyalty programmes use, and the contract already carries it.
