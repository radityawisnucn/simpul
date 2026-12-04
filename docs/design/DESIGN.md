# DESIGN.md: Simpul design direction

Status: **direction approved** (2026-12-05, five-color palette D-60, floating nav D-61). Token values below feed step 3 (`tokens.json`).
Sources: owner references in `references/` (analysis in `references/analysis/`), brand color from bijakmemantau.id (measured in a browser: `#3030A1`, `#131378`, Manrope, radius 16 to 20), research report `docs/design-research/reports/Riset design system Simpul.md`, spec Part 12, ADR-0014, and the ui-ux-pro-max and antislop rule sets.

This file is direction data. Code reads tokens from `tokens.json` (next step), never hex values from this page.

---

## 1. Design Read

> Reading this as: a personal finance tracker for Indonesian adults (20 to 35) who split money across several bank and e-wallet accounts, in a calm iOS-first language with an ink-indigo identity, dial **ENERGY 2 / RHYTHM 2 / MOTION 1**.

- **ENERGY 2**: one confident color (ink indigo) and big honest numbers; no decoration on top.
- **RHYTHM 2**: screens share one grid and list style; onboarding and Home break it on purpose with a large data hero.
- **MOTION 1**: motion only explains a change (sheet opens, amount moves between Amplop, banner state changes). No scroll reveals, no floating, no confetti.

## 2. Brand character

Calm, honest, friendly (spec 12.1). In practice:

| Simpul is | Simpul is not |
| --- | --- |
| A notebook for money you already have | A bank (no official logos, "not a bank" notice stays) |
| Plain Indonesian, "kamu", no nickname for the user | Hype copy ("Raih kebebasan finansial!", "AI", "Revolusioner") |
| Real numbers as the visual | 3D coins, piggy banks, mascots, stock photos |
| Optional help when asked | Streaks-as-pressure, coins, countdown paywalls, confetti |

**Identity motif: Pita Alokasi (allocation ribbon).** A thin horizontal bar split into segments, one per Amplop, in its curated color, with 2 pt gaps. It shows where every rupiah of Dana Bebas went. It appears in exactly three places: the Dana Bebas banner on Home, the Allocate income screen, and onboarding slide 2. It is the one shape that says "Simpul" without a logo. Reason: Simpul's core idea (every rupiah gets an Amplop) is drawn as data, not as an illustration.

## 3. Color

### 3.1 Direction: five colors (D-60, supersedes D-59's Tinta Indigo)

Owner reference (2026-12-05): layout after a PowerPay-style onboarding/home set, color after a GO Club paywall, "keep it simple, max 4 to 5 colors". Colors measured from the reference with antislop-pixel (notes: `references/analysis/`, design.md in the session scratch).

| Color | Hex | Role |
| --- | --- | --- |
| Tinta | `#0A0B12` | text (light), background (dark), nav pill (light) |
| Kertas / Putih | `#F6F6F6` / `#FFFFFF` | background / cards (light), text (dark) |
| Indigo | `#3020F2` | primary actions, the hero card in both modes |
| Kuning | `#FAFF01` | one accent: the Dana Bebas amount, the active tab, the warning chip |
| Lavender | `#F2EAFF` | stat tiles, the pill action on the hero card |

Rules:
- Yellow only on indigo or ink (on white it is 1.08:1). Ink on yellow is 18:1.
- Dark mode uses a light indigo `#A9A3FF` for primary text/actions on dark surfaces (8.0:1); the hero card stays `#3020F2`.
- Red and green are deferred by the owner: tokens stay (`overspent`, `amountIn`) but appear as little as possible. Red shows only for overspent; inflow is a "+" sign in ink, not green; warnings are a yellow chip with ink text.
- No gradient for now (antislop R-01); the owner will bring a reference before any gradient is used.
- Neutrals (`#6B6B76` secondary text, `#8A8A94` outlines, `#EEEEF2` inputs) do not count as palette colors.

### 3.2 Core tokens

`docs/design/tokens.json` is the source; `apps/mobile/test/core/design/tokens_test.dart` checks every text pair ≥ 4.5:1 and outlines ≥ 3:1 in both modes. Measured highlights: white on indigo 8.03, yellow on indigo 7.41, indigo on kertas 7.43, ink on lavender 16.82, indigo on lavender 6.88, light indigo on dark surface 8.00.

### 3.4 Amplop and institution colors (curated, 8)

Users pick from this set only, so a user choice never fails contrast. The same set colors institution monograms (no official logos) and Pita Alokasi segments.

| Name | Light fill (white initials) | Dark fill (`#0D0E14` initials) |
| --- | --- | --- |
| Indigo | `#3B3EC4` (7.86) | `#8F92F0` (6.92) |
| Teal | `#0F766E` (5.47) | `#2DD4BF` (10.35) |
| Hijau | `#2F7D32` (5.12) | `#6CC070` (8.63) |
| Kunyit | `#9A5B00` (5.43) | `#E0A33A` (8.69) |
| Mawar | `#B4235A` (6.31) | `#F17BA6` (7.45) |
| Plum | `#7A3E9D` (6.99) | `#C08AE6` (7.36) |
| Batu | `#475569` (7.58) | `#94A3B8` (7.51) |
| Langit | `#0369A1` (5.93) | `#4FB3F0` (8.29) |

Dark fills against `surface` are all above 6:1, so ribbon segments stay visible as non-text graphics.

## 4. Typography

**Plus Jakarta Sans**, bundled (decided in D-51). Reason: designed in Jakarta by Tokotype, has tabular figures for money columns, and keeps Android and the iOS PWA identical where SF is unavailable. Weights used: 400, 500, 600, 700. No Light or Thin (HIG legibility).

| Token | Size / line | Weight | HIG role | Use |
| --- | --- | --- | --- | --- |
| `largeTitle` | 32 / 40 | 700 | Large Title | Screen titles (scrolls into nav bar) |
| `title1` | 26 / 32 | 700 | Title 1 | Onboarding headline |
| `title2` | 22 / 28 | 600 | Title 2 | Section headers |
| `headline` | 17 / 22 | 600 | Headline | Row titles, button labels |
| `body` | 17 / 24 | 400 | Body | Default text |
| `callout` | 16 / 22 | 500 | Callout | Banner text |
| `subhead` | 15 / 20 | 400 | Subheadline | Secondary row text |
| `footnote` | 13 / 18 | 400 | Footnote | Helper text, captions |
| `caption` | 12 / 16 | 500 | Caption 1 | Tab labels, badges (12 is the floor) |
| `moneyHero` | 40 / 44 | 700, tabular | none | One per screen: Dana Bebas on Home |
| `moneyLarge` | 28 / 34 | 700, tabular | none | Detail headers, keypad display |
| `moneyRow` | 17 / 22 | 600, tabular | none | Amounts in lists, right-aligned |

Rules:
- Letter spacing: −0.5 on `largeTitle` and `moneyHero`, −0.2 on `title1` and `title2`, 0 elsewhere. No uppercase labels with wide tracking.
- **Two-tone headline** (from references): first line `textSecondary`, second line `textPrimary`, same size and weight. Used only in onboarding and empty states, not in normal screens.
  Example: "Gajian masuk ke banyak rekening." / "Simpul kasih tiap rupiah satu Amplop."
- Text scales with the system up to 200% (NFR-A11Y-01). Amounts wrap only after a thousands separator (`breakableMoney`), never inside a digit group and never ellipsize. Above 1.5× text the Amplop row stacks the amount under the name. Use `MediaQuery.textScalerOf`, never a global clamp.
- Money format: `Rp1.240.000` (no space, dot thousands, zero decimals for IDR), `US$12,50` with 2 decimals (Indonesian separators; `US$12.50` in English). `−Rp45.000` uses the true minus sign U+2212. Compact `Rp1,2 jt` only on chart axes. Screen readers get the full words.

## 5. Space, shape, elevation, icons

**Spacing (4 pt base):** 0, 2, 4, 8, 12, 16, 20, 24, 32, 40, 48.
- Screen side margin 20. Gap between cards 12. Between sections 32. Row height 56 minimum (64 with a second line).
- Reason: references cluster at 20 to 24 side margins and 12 card gaps; 20 fits a 375 pt phone with long rupiah amounts.

**Radius:** 8 (badges, small tiles), 12 (inputs, icon tiles), 16 (buttons), 20 (cards and grouped lists), 28 (bottom sheet top corners), full (chips, monograms, toggles).
- Buttons are rounded rectangles, not pills. Reason: pill CTAs are what every reference onboarding uses, and the radius-16 rectangle (bijakmemantau.id, minto) reads steadier for money. Chips stay pill so they read as filters, not actions.

**Elevation:** by surface tone (`background` → `surface` → `surfaceContainer`), not shadows. One shadow only: bottom sheets and the floating Add button get `0 8 24 rgba(17,18,46,0.12)` in light and none in dark (dark uses the lighter surface tone instead). Reason: the button and sheet are the only things that sit above content.

**Icons:** Material Symbols Outlined from Flutter's built-in `Icons` (no new dependency), weight 400, sizes 20 / 24 / 28. Filled variant only for the selected tab. Every icon button has a 44 × 44 hit area and a label. No emoji as icons, no sparkle icons.

## 6. Motion

| Token | Duration | Curve | Use |
| --- | --- | --- | --- |
| `fast` | 120 ms | easeOut | Press feedback, toggle |
| `base` | 220 ms | easeInOutCubic | Sheet, banner state change, ribbon segment resize |
| `slow` | 320 ms | easeOutCubic | Page push (platform default on iOS PWA) |

Exits are faster than entries (×0.8). Under reduce motion: no movement, cross-fade only. The "Batalkan" SnackBar stays 5 s and pauses while focused.

## 7. Key components

**Primary button.** Height 52, radius 16, `primary` fill, `onPrimary` label in `headline`. Full width at the bottom of flows, 20 above the safe area. Pressed: 88% opacity. Disabled: `surfaceContainer` fill, `textSecondary` label, plus the inline reason under it (spec 12.2 Save rule). Secondary: `surface` fill with 1 pt `outline`. Text button: `primary` label, no fill.

**Dana Bebas banner (`FreeFundsBanner`).** The only `moneyHero` on Home. Indigo `hero` card, radius 20, padding 20: white label, yellow amount, Pita Alokasi on a lavender track, lavender pill "Alokasikan". Below it, two lavender `StatTile`s (for example "Rata-rata per hari", "Sampai gajian").
- Above zero: label "Dana Bebas", amount, Pita Alokasi of this period under it, button "Alokasikan".
- Zero: amount `Rp0` in `textSecondary`, text "Semua uang sudah punya Amplop", full ribbon.
- Below zero: `overspentContainer` background, warning icon, `−Rp…` in `overspent`, text "Ada Amplop yang lebih dari uangnya", button "Perbaiki".

**Amplop row.** Monogram tile (curated color, 40 pt), name (`headline`), "Rp X dari Rp Y" (`subhead`, `textSecondary`), remaining amount right-aligned (`moneyRow`), progress bar 6 pt high under the text in the Amplop color. Overspent: bar full in `overspent`, right text "Lebih Rp…", badge. Savings target: ring (spec TargetRing) on the detail screen only.

**Amount entry (`AmountNumpad`).** Display `moneyLarge` updates as typed (`Rp1.250.000`), available cell balance under it in `footnote`. Keys 64 pt high, `surfaceContainer` fill, radius 12, digits in `title2`; "000" key and backspace. No system keyboard (spec 12.2).

**Bottom navigation (`NavPill`, D-61).** A floating pill in `navBar` (ink in light, `#221F2E` in dark), 20 pt from the screen edges. Four tabs, every one labeled (Home, Amplop, Kekayaan, Lainnya; Monveo's unlabeled icons were hard to read). The active tab is a yellow pill with ink icon and label. The Add button is a 68 pt indigo circle to the right of the pill on Home and Amplop.

**Sheets.** Radius 28 top, grabber, title + "Batal" left / "Selesai" right (HIG). Pickers show balances.

**States (every data screen).** Loading: skeleton rows in `surfaceContainer`, no shimmer sweep. Empty: one line of two-tone text + one action ("Belum ada Amplop." / "Buat Amplop pertamamu", button "Buat Amplop"), solid 1 pt `outline` border (dashed dropped: it needs a custom painter for no functional gain). Error: what failed + request id + "Coba lagi". Offline: calm banner in `primaryContainer`.

## 8. Onboarding (from the references)

What the references agree on, and what Simpul takes:

| Pattern seen | Simpul decision |
| --- | --- |
| 2 to 3 welcome slides, one full-width CTA, page dots above it | Keep: 3 slides (SCR-M02). Dots: active pill 20 × 6, others 6 × 6, `primary` / `outline` |
| Skip in the top-right corner | Drop. No reference finance app did it; every slide already has the exit actions below |
| "Sudah punya akun? Masuk" under the CTA on every slide | Keep, plus "Coba tanpa akun" (spec) |
| 3D objects, mascots, stock photos as hero | Drop. The hero is real Simpul UI drawn with example data, labeled "Contoh" |
| Two-tone headline | Keep, onboarding only |
| Setup steps with "Langkah 2 dari 5" and a segmented bar | Keep for SCR-M05 to M09. "Lewati dulu" only on the optional Assets step |
| Permission primer with a manual fallback | Keep for notifications (bills): preview of one real reminder, "Izinkan notifikasi" / "Nanti saja" |
| "Finish setup 1 of 3" checklist card on home | Keep: Home shows "Lanjutkan setup" until accounts and first allocation exist |
| 13 to 20 step quiz funnel, paywall, confetti, "Hi Name 👋" | Drop. Simpul has no paywall; setup asks only what the ledger needs |

**Welcome slides** (copy draft, owner to edit):

| # | Hero (real UI, example data) | Headline (two-tone) | Body |
| --- | --- | --- | --- |
| 1 | Three monogram account rows (BC, GP, JG) with balances | "Uangmu ada di banyak rekening." / "Simpul lihat semuanya sekaligus." | Catat saldo tiap rekening, bank atau e-wallet, di satu tempat. |
| 2 | Dana Bebas banner with Pita Alokasi filling into four Amplop | "Gajian masuk, lalu ke mana?" / "Beri tiap rupiah satu Amplop." | Dana Bebas adalah uang yang belum punya tujuan. Bagi ke Amplop sampai habis. |
| 3 | Bill row "Listrik, jatuh tempo 3 hari lagi" + member card tile | "Tagihan dan kartu member." / "Ingat tanpa harus ingat." | Simpul mengingatkan tagihan dan menyimpan kartu member, bisa dibuka tanpa internet. |

CTA on every slide: "Buat akun", secondary "Coba tanpa akun", link "Sudah punya akun? Masuk". Not-a-bank notice as a `footnote` on slide 1: "Simpul bukan bank dan tidak memindahkan uangmu."

**Splash (SCR-M01):** `primary` background, wordmark `[LOGO]` placeholder in `onPrimary` (logo not designed yet, R-23). No animation beyond the platform transition.

## 9. From Monveo: borrow and avoid

Borrow: hide-balance eye toggle; period header with previous/next; "today / pick a date / recurring" switch inside the add form; honest "belum cukup data" empty states; starter Amplop chips in setup; "allocate this income now" right after recording income.

Avoid: real brand logos for banks and subscriptions; mixed money formats (`Rp 4,091,000` next to `Rp249.000`); unlabeled icon tabs; 3D emoji as income/expense signal; low-contrast placeholder text; stacked sheets more than one level deep; a health score shown before there is data; coins, streak pressure, countdown paywall.

## 10. Flutter mapping (for step 3)

- `ColorScheme` from section 3.2 (`ColorScheme(brightness: …)` built by hand, not `fromSeed`, so values stay exact).
- One `ThemeExtension`, `SimpulColors` (3.3 and 3.4, which `ColorScheme` has no slots for). Spacing, radius, type and motion do not change with brightness, so they are plain constants: `SimpulSpace`, `SimpulRadius`, `SimpulType`, `SimpulMotion` in `lib/core/design/tokens.g.dart`, generated from `tokens.json` by `make generate`.
- `MaterialApp(theme: light, darkTheme: dark)` following the system; high-contrast variant via `MediaQuery.highContrastOf` later.
- Widgets read `Theme.of(context)` and the extensions only, no hex in widgets.
- Golden tests per component in light and dark at text scale 1.0 and 2.0.

## 11. Open for the owner

1. Logo and wordmark: not designed. Keep `[LOGO]` until you give a brief (shape, concept), or ask for options.
2. Welcome slide copy in section 8: edit freely.
3. Icons: built-in Material Symbols Outlined (no dependency) is the default; another set needs an ADR.

## 12. Rule checks done on this document

- Contrast: every text pair above measured, all ≥ 4.5:1; outlines ≥ 3:1. Dark mode measured separately.
- Touch targets: buttons 52, keypad 64, icon buttons 44 hit area, rows 56.
- Color is never the only signal (sign, icon or word on every money state).
- No gradients, glass, glow, 3D, mascots, fake numbers or testimonials. Example data in onboarding is labeled "Contoh".
- Not verified yet: nothing here has been rendered. Real-device checks (375 pt width, 200% text, reduce motion, PWA safe areas) happen in the Flutter gallery in step 4.
