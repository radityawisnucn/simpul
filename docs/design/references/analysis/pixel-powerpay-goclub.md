# design.md (antislop-pixel, Output B, screenshot mode)

Inputs: `1.png` (1344×1000, three phone screens: 2 onboarding slides + home) for layout; `2.webp` (1600×2000, paywall screen) for color. Pixels read from BMP conversions (`sips`), no OCR. Values in phone points are estimated from a ~370 px phone width in 1.png (≈1 px = 1 pt).

## Color (measured from 2.webp)

| Token | Hex | Where sampled |
| --- | --- | --- |
| ink | `#0A0B12` (pure `#000000` at the top) | screen background |
| indigo | `#3020F2` | bottom gradient, CTA label |
| indigo-deep | `#1E1789` | gradient middle |
| lavender | `#F2EAFF` | CTA fill |
| yellow | `#FAFF01` | price, feature icons |
| white | `#FFFFFF` | headline, body |
| (not used) | `#2A60FD` | "Plus" logotype blue |

Background is a vertical gradient: `#000000` top → `#1E1789` → `#3020F2` bottom with a light-blue glow `#5FADF9` behind the home indicator.

Contrast (WCAG): white/indigo 8.03, indigo/paper `#F6F6F6` 7.43, ink/yellow 18.11, yellow/indigo 7.41, indigo/lavender 6.88, lavender/ink 16.82. Yellow on white is 1.08: yellow never sits on a light surface.

## Layout (estimated from 1.png)

**Onboarding slide**
- Wordmark centered at top (~24 pt text + icon), ~60 pt below the status bar.
- Illustration block ~45% of height, centered, outline-plus-fill isometric art.
- Headline centered, 2 lines, ~28 pt semibold, tight leading.
- Body centered, 3 lines, ~13 pt, grey `#ACACAC`-ish (monospace in the source).
- Page indicator above the CTA: active = short pill (~16×8) in accent, inactive = dot.
- CTA full width, ~48 pt tall, radius ~14, accent fill, dark label; "Next" then "Get Started" on the last slide.
- Screen background `#F6F6F6` on a page `#EEEEEE`.

**Home**
- Header pill: avatar left, "Hello, {name}" centered, bell button right, white, radius full, ~52 pt tall.
- Section label ("Prepaid Meter") then an identifier chip.
- Hero card: accent fill, radius ~16, label top-left, big number (~26 pt bold) with a small unit, a white pill action top-right ("Topup unit").
- Two stat tiles in a row, accent fill, radius ~16, icon top-left, label, value + unit.
- "Recent" section: white rows radius ~12, ~66 pt tall, logo circle left, title + date, amount right, status word in green under it.
- Floating bottom nav: dark pill (~270×80 pt, radius full) at the bottom center, active item = accent pill with icon + label, other items = white circle icon buttons without labels.

## Notes for Simpul (not part of the measurement)
- Keep: one big number per card, two-up stat tiles, white list rows, full-width CTA, page dots above the CTA.
- Conflicts to decide: the black→indigo gradient (antislop R-01), unlabeled icon tabs (HIG; earlier Monveo critique), monospace body (readability), illustrations (asset, R-23).
