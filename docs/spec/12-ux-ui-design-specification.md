<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 12. UX/UI Design Specification

### 12.1 Direction

- **iOS-first:** follow Apple Human Interface Guidelines even on Android: large-title navigation bars, grouped inset lists, bottom sheets for entry, swipe-back, haptics on success and error (Android equivalents). Font: Plus Jakarta Sans bundled with the app (Flutter web cannot use San Francisco on iPhone PWAs, so a bundled font keeps Android and iOS identical); decided in TKT-00 step 1, see `docs/design/SPEC.md`.
- **Calm money UI:** one primary number per card, generous spacing, color only to reinforce meaning (D-60: five colors; red only for overspent, inflow marked by "+", warnings as a yellow chip), never as the only signal.
- **No Liquid Glass or blur materials** (D-58): solid surfaces only, until Flutter supports Liquid Glass and the PWA cost is measured.
- **Not a bank:** no official bank logos; institutions shown as colored monograms with initials; a visible notice on Welcome and Settings.
- **Phone frame on wide screens:** above 600 px width the app renders centered at 430 px max width on a neutral background.
- The design system (tokens, components, dark mode) is produced in M0 by the design skills and stored in `docs/design/`; this part fixes behaviour, not visuals.

### 12.2 Key screen specifications

**Home (SCR-M12), top to bottom (D-56):** Free Funds banner, the only hero number on Home, in three states that each carry text: above zero (amount and "Alokasikan"), zero ("Semua uang sudah punya Amplop"), below zero (amount with minus, warning icon and "Perbaiki"); net worth as a compact row with IDR/USD toggle, "rate as of" caption and an eye toggle that hides balances on Home; projection line "Expected left until payday (24 Dec): Rp1.240.000"; envelope strip (horizontal cards: name, total, period bar, overspent badge); accounts summary (top 3 institutions + "See all"); bills due in 7 days with Mark as paid; streak badges.

**Add transaction (SCR-M19):** segmented Income / Expense; large amount display with custom numpad (no system keyboard); account picker (bottom sheet grouped by institution with balances); envelope picker (shows cell balance and envelope total, default Free Funds); category chip prefilled; date chip (Today default, past dates allowed); note field; Save button disabled with inline reason when the account balance is insufficient; amber inline warning when the cell will be overspent. Save returns to the previous screen without a confirmation dialog and shows a "Batalkan" SnackBar for about 5 seconds; tapping it posts a reversal of the new journal (BR-06) with its own `Idempotency-Key`, and a rejected reversal shows the API error (D-57). ResultView is used only for FX transfers, settling a recurring item, and failures.

**Transfer (SCR-M20):** segmented "Between envelopes" / "Between accounts"; FX section appears automatically when currencies differ, showing reference rate, editable "you receive" amount, implied rate and deviation; review bottom sheet before confirm.

**Allocate income (SCR-M23):** account header with Free Funds available; one row per envelope with amount field and the envelope's current period need; sticky footer "Left in Free Funds: Rp X"; buttons Repeat last and Fill shortfalls.

**Envelope detail (SCR-M14):** total; per-account cells list (negative cells in red with "Cover"); period bar; savings target ring and "Needed per period"; history filtered to this envelope.

**Card detail (SCR-M31):** full-width code, card name, last 4; brightness raised on Android; hint on PWA.

### 12.3 Component inventory

MoneyText (formats minor units by currency and locale), FreeFundsBanner, UndoSnackBar, AmountNumpad, InstitutionMonogram, AccountPickerSheet, EnvelopePickerSheet, ProgressBar (limit), TargetRing, OverspentBadge, CurrencyToggle, StaleRateCaption, ReviewSheet, ResultView, EmptyState, ErrorState with request id, OfflineBanner, SkeletonList, StreakBadge, CalendarMonthGrid, DonutChart, CashflowChart, CodeView (QR, CODE128, EAN13, CODE39), PinPad.

### 12.4 Accessibility

Touch targets ≥ 44 pt; Dynamic Type up to 200% with no clipped amounts (amounts wrap to a second line, never ellipsize); contrast WCAG AA; every icon button has a label; screen reader reads money as words ("lima puluh ribu rupiah"); charts have a text summary; focus order follows visual order on web.

### 12.5 Content and localization

- ARB files `app_id.arb` and `app_en.arb`; no hard-coded strings; every API error `code` has a translation.
- Tone: short, friendly, second person ("kamu" in Indonesian). No jargon: "Dana Bebas", not "Unallocated funds"; "Batalkan", not "Reverse".
- Terms are fixed by the glossary (Part 3) and match code names one to one: account = Rekening, envelope = Amplop.

### 12.6 Semantics identifiers (testability)

Every interactive or asserted widget is wrapped with `Semantics(identifier: ...)`. Convention: `<screen>.<element>.<kind>`, lower camel inside segments, for example `addTxn.amount.display`, `addTxn.save.button`, `accountPicker.item.bca-tahapan`, `home.netWorth.text`. Kinds: button, input, text, item, toggle, tab, sheet. The list lives in `apps/mobile/lib/core/semantics_ids.dart` as constants and is reused by Playwright and Maestro. The PWA enables the semantics tree on start (`SemanticsBinding.instance.ensureSemantics()`).

### 12.7 Platform capability matrix

| Capability | Android APK | PWA (iOS, desktop) |
| --- | --- | --- |
| Screen brightness on card detail | yes | no, show hint |
| Biometric unlock | yes (local_auth) | no, PIN only |
| Local notifications for bills | yes | no, Home reminders only |
| Offline cards | yes (drift) | yes (service worker + IndexedDB via drift web) |
| Secure token storage | flutter_secure_storage | refresh cookie + memory |
| Install | APK from GitHub Releases | Add to Home Screen / browser install |

All checks go through one `PlatformCapabilities` provider; UI code never checks `kIsWeb` directly.
