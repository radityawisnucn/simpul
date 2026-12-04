# DESIGN.md: Simpul design direction

Status: **direction approved** (2026-12-05, Tinta Indigo, D-59). Token values below feed step 3 (`tokens.json`).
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

### 3.1 Direction: Tinta Indigo (decided 2026-12-05, D-59)

Primary `#181A8A`, the owner's reference color, close to bijakmemantau.id's `#131378` to `#3030A1`.
- Reason: dark enough to act as the "ink" button the references use (black CTA on off-white), so the primary action carries identity instead of plain black. White text on it is 13.5:1.
- Distinct from the Indonesian banks researched (Jago orange, blu cyan, Jenius and Superbank purple-leaning, BCA mid blue). BCA's blue is unverified against screenshots; check before the app icon is made.
- Rejected: an OVO-like purple (`#4E2A9A`). Next to an OVO monogram it would read as an official OVO app (R-30), and purple-on-dark is an AI-default look (R-01).

### 3.2 Core tokens

Active palette: ink indigo + neutrals + one functional set for money states. No gradients, no glow, no glass (D-58).

| Role | Light | Dark | Use |
| --- | --- | --- | --- |
| `background` | `#F6F6F9` | `#0D0E14` | App background. Cool off-white with a trace of indigo; dark is indigo-black, never `#000` |
| `surface` | `#FFFFFF` | `#171922` | Cards, sheets, list groups |
| `surfaceContainer` | `#EEEFF5` | `#20222D` | Inputs, segmented controls, pressed rows |
| `primary` | `#181A8A` | `#B8BAFF` | Primary button fill, selected tab, links, focus ring |
| `onPrimary` | `#FFFFFF` | `#0D0E50` | Text and icons on `primary` |
| `primaryContainer` | `#E6E7F7` | `#262A6B` | Selected chip, info banner background |
| `onPrimaryContainer` | `#181A8A` | `#DADBFF` | Text on `primaryContainer` |
| `textPrimary` | `#11122E` | `#EDEEF3` | Body and numbers |
| `textSecondary` | `#5B5E6B` | `#A2A5B3` | Labels, captions, first line of two-tone headlines |
| `outline` | `#7C7F8E` | `#7D8094` | Input borders, control boundaries (3:1 non-text) |
| `divider` | `#E2E3EA` | `#2A2D3A` | Hairlines between rows (decorative, not a boundary) |

Measured contrast (WCAG, script in session notes):

| Pair | Ratio |
| --- | --- |
| `onPrimary` on `primary` (light) | 13.52 |
| `primary` on `background` (light) | 12.53 |
| `textPrimary` on `background` (light) | 16.93 |
| `textSecondary` on `background` / `surface` (light) | 5.98 / 6.45 |
| `primary` on `background` / `surface` (dark) | 10.56 / 9.60 |
| `onPrimary` on `primary` (dark) | 9.62 |
| `textPrimary` on `background` (dark) | 16.63 |
| `textSecondary` on `background` / `surface` (dark) | 7.86 / 7.15 |
| `outline` on `surface` / `background` (light) | 3.97 / 3.68 |
| `outline` on `surface` (dark) | 4.49 |

### 3.3 Money and state colors

Spending is **not** red. Red means one thing: overspent (spec 12.1). Every state also carries a sign, icon or word.

| Role | Light | Dark | Paired with |
| --- | --- | --- | --- |
| `amountIn` | `#1A7F4B` (5.02 on white) | `#4CC38A` (8.70) | "+" and arrow-down-left icon |
| `amountOut` | `textPrimary` | `textPrimary` | "−" sign only |
| `overspent` | `#C2362F` (5.44) | `#FF8A80` (8.44) | word "Lebih Rp…" + warning icon |
| `overspentContainer` | `#FDECEA` (text 4.75) | `#3A1512` (text `#FFB4AB`, 9.54) | Overspent badge, negative Dana Bebas banner |
| `warning` | `#8A5A00` (5.93) | `#F2B84B` (10.76) | Soft-limit warning, due soon |
| `warningContainer` | `#FFF4DB` (text 5.42) | `#3A2A08` | Warning banner |
| `stale` | `textSecondary` | `textSecondary` | "Kurs per 2 Des" caption, no color |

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

**Dana Bebas banner (`FreeFundsBanner`).** The only `moneyHero` on Home. `surface` card, radius 20, padding 20.
- Above zero: label "Dana Bebas", amount, Pita Alokasi of this period under it, button "Alokasikan".
- Zero: amount `Rp0` in `textSecondary`, text "Semua uang sudah punya Amplop", full ribbon.
- Below zero: `overspentContainer` background, warning icon, `−Rp…` in `overspent`, text "Ada Amplop yang lebih dari uangnya", button "Perbaiki".

**Amplop row.** Monogram tile (curated color, 40 pt), name (`headline`), "Rp X dari Rp Y" (`subhead`, `textSecondary`), remaining amount right-aligned (`moneyRow`), progress bar 6 pt high under the text in the Amplop color. Overspent: bar full in `overspent`, right text "Lebih Rp…", badge. Savings target: ring (spec TargetRing) on the detail screen only.

**Amount entry (`AmountNumpad`).** Display `moneyLarge` updates as typed (`Rp1.250.000`), available cell balance under it in `footnote`. Keys 64 pt high, `surfaceContainer` fill, radius 12, digits in `title2`; "000" key and backspace. No system keyboard (spec 12.2).

**Tab bar.** Four tabs with labels always visible: Home, Amplop, Kekayaan, Lainnya. Flat, attached to the bottom, `surface` with a top `divider`, not floating (Monveo's unlabeled floating pill was hard to read). Selected: filled icon + `primary` label. Add button floats above it on Home and Amplop.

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
