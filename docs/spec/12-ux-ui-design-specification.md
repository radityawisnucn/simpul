<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 12. UX/UI Design Specification

### 12.1 Direction

- **iOS-first:** follow Apple Human Interface Guidelines even on Android: large-title navigation bars, grouped inset lists, bottom sheets for entry, swipe-back, haptics on success and error (Android equivalents). Font: Plus Jakarta Sans bundled with the app (Flutter web cannot use San Francisco on iPhone PWAs, so a bundled font keeps Android and iOS identical); decided in TKT-00 step 1, see `docs/design/SPEC.md`.
- **Calm money UI:** one primary number per card, generous spacing, color only to reinforce meaning (green inflow, red overspent, amber warnings), never as the only signal.
- **Amethyst is a fill, not a text colour** (ADR-0028): links, text buttons and figures use the normal text colour. Before Home, from Welcome to the last setup step, the main button is a dark pill (ADR-0032).
- **Not a bank:** no official bank logos; institutions shown as colored monograms with initials (a bill may carry the mark of the service it is for, ADR-0052); a visible notice on Welcome and Settings.
- **Phone frame on wide screens:** above 430 px width the app renders centered as a 430 px column (ADR-0049) on a neutral background.
- **One page header** (ADR-0054): back, the title beside it, the actions at the right, on one row. A sheet with a cross keeps a small title in the middle.
- **Amounts change smoothly** (ADR-0056): what follows the IDR/USD switch moves within its own line, moves nothing else, and never shows digits that are being hidden.
- **Loading** (ADR-0057): a first load shows a skeleton of what is coming, after 7 seconds a message with a retry; a reload over data shows the data. Never for something that writes.
- **Choices open in place** (ADR-0050): a list, a calendar or a question appears in the page or sheet it belongs to, not in a dialog. A Wallet is picked from a panel with its card, name and balance, grouped by kind; Home keeps its card picker (ADR-0059). A sheet never gets shorter while it is open, and its main button stays on the screen.
- The design system (tokens, components, dark mode) is produced in M0 by the design skills and stored in `docs/design/`; this part fixes behaviour, not visuals.

### 12.2 Key screen specifications

**Home (SCR-M12), top to bottom:** avatar (opens a menu: Spaces, Overview, Bills, Member cards, Settings); Free Funds total with "Allocate" when above zero and "Safe to spend per day" (BR-46); envelope strip (horizontal cards: name, total, limit bar with elapsed-time tick, overspent badge); bills due in 7 days with Mark as paid; the transactions of the last seven days, a card per day, with "See all" to Activity.

**Add transaction (SCR-M19):** the same form records and changes (ADR-0071). The tick that saves is at the top right with a quick line and voice under it. Amount on top, what is there to spend under it, the note, pills for Wallet, Budget and date, a few categories, the keypad on the same sheet (no system keyboard). The sheet can be pulled up to the whole screen (ADR-0072). Every other form about money starts the same way: the amount typed right in the figure, the name under it, the tick at the top right, and `000` on top of the number pad. A choice opens in the keypad's place. Wallet and Budget are preset to the last used, the category from the Budget, the date is today. The quick line takes the place of the keypad and fills the form with every letter or word (BR-47, ADR-0075). The tick is off, with the reason under the amount, when the account balance is insufficient; the same line warns when the cell will be overspent. Amounts in every form are typed on the app's own pad (ADR-0073): `000` and `+ − × ÷` among the digits, the sum above them, Done beside it.

**Transfer (SCR-M20):** segmented "Between envelopes" / "Between accounts"; FX section appears automatically when currencies differ, showing reference rate, editable "you receive" amount, implied rate and deviation; review bottom sheet before confirm.

**Allocate income (SCR-M23):** account header with Free Funds available; one row per envelope with amount field and the envelope's current period need; sticky footer "Left in Free Funds: Rp X"; buttons Repeat last and Fill shortfalls.

**Envelope detail (SCR-M14):** total; per-account cells list (negative cells in red with "Cover"); period bar with elapsed-time tick; savings target ring and "Needed per period"; history filtered to this envelope.

**Card detail (SCR-M31):** full-width code, card name, last 4; brightness raised on Android; hint on PWA.

### 12.3 Component inventory

MoneyText (formats minor units by currency and locale), AmountNumpad, InstitutionMonogram, AccountPickerSheet, EnvelopePickerSheet, ProgressBar (limit), TargetRing, OverspentBadge, CurrencyToggle, StaleRateCaption, ReviewSheet, ResultView, EmptyState, ErrorState with request id, OfflineBanner, Loading with Bone and SkeletonRows, StreakBadge, CalendarMonthGrid, DonutChart, CashflowChart, CodeView (QR, CODE128, EAN13, CODE39), PinPad.

### 12.4 Accessibility

Touch targets ≥ 44 pt; Dynamic Type up to 200% with no clipped amounts (amounts wrap to a second line, never ellipsize); contrast WCAG AA; every icon button has a label; screen reader reads money as words ("lima puluh ribu rupiah"); charts have a text summary; focus order follows visual order on web.

### 12.5 Content and localization

- ARB files `app_id.arb` and `app_en.arb`; no hard-coded strings; every API error `code` has a translation.
- Tone: short, friendly, second person ("kamu" in Indonesian). No jargon: "Dana Bebas", not "Unallocated funds"; "Batalkan", not "Reverse".
- Terms are fixed by the glossary (Part 3) and match code names one to one: account = Wallet (child account = Pocket), envelope = Budget (ADR-0020).

### 12.6 Semantics identifiers (testability)

Every interactive or asserted widget is wrapped with `Semantics(identifier: ...)`. Convention: `<screen>.<element>.<kind>`, lower camel inside segments, for example `addTxn.amount.display`, `addTxn.save.button`, `accountPicker.item.bca-tahapan`, `home.netWorth.text`. Kinds: button, input, text, item, toggle, tab, sheet. The list lives in `apps/mobile/lib/core/semantics_ids.dart` as constants and is reused by Playwright and Maestro. The PWA builds the semantics tree when a screen reader asks for it, or when the address has `?semantics` (`http://localhost:5050/?semantics`), which Playwright uses (ADR-0034).

### 12.7 Platform capability matrix

| Capability | Android APK | PWA (iOS, desktop) | iPhone build (owner only, ADR-0066) |
| --- | --- | --- | --- |
| Screen brightness while a member code shows | yes | no, show hint | no, show hint |
| Offline cards | yes (Keystore-backed secure storage) | yes, while the app is open (IndexedDB, AES-GCM, non-extractable key; ADR-0025) | yes (Keychain-backed secure storage) |
| Secure token storage | flutter_secure_storage | refresh cookie + memory | flutter_secure_storage |
| Install | APK from GitHub Releases | Add to Home Screen / browser install | cable from the Mac, 7 days with a free Apple ID |

All checks go through one `PlatformCapabilities` provider; UI code never checks `kIsWeb` directly.
