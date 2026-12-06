---
version: alpha
name: Keffi-x-Wondr-design-synthesis
description: A mobile finance interface that takes Studio Keffi's editorial chassis (warm cream canvas, near-black ink, Inter Display headlines at weight 500 with tight tracking, pill-for-actions and soft-slab-for-containers, hairline rings instead of shadows, two loud accents used only as whole-surface fills) and fills it with wondr by BNI's mobile banking component set (masked balance card carousel, quick-action tile grid, segmented control in place of a bottom tab bar, floating dialogs, big amount entry with custom keypad, outlined fields and option cards, one reusable empty state). Ink means "do it", lime means "you are here", violet means "this is your money".

colors:
  ink: "#111213"
  cream: "#f5f5f2"
  white: "#ffffff"
  mist: "#f9f9f9"
  bone: "#e9e9e4"
  lime: "#c4e22e"
  lime-tint: "#eef5c4"
  violet: "#5b31c8"
  violet-tint: "#e4dcf6"
  mute: "#1112138c"
  mute-strong: "#111213b3"
  mute-on-dark: "#f5f5f299"
  placeholder: "#11121366"
  line: "#1112131f"
  line-strong: "#11121333"
  line-input: "#11121340"
  line-on-dark: "#f5f5f229"
  disabled-fill: "#e3e3e0"
  disabled-text: "#11121359"
  keypad-tray: "#dcdcd7"
  scrim: "#111213a3"
  success: "#10b880"
  success-bg: "#e1fef7"
  success-border: "#30aa87"
  positive: "#2f9e44"
  error: "#d65858"
  error-bg: "#fdecec"
  warning: "#f2a33a"
  on-ink: "#f5f5f2"
  on-lime: "#111213"
  on-violet: "#ffffff"

typography:
  display-xl:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: 40px
    fontWeight: 500
    lineHeight: 0.98
    letterSpacing: -0.045em
  display-lg:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: 30px
    fontWeight: 500
    lineHeight: 1.05
    letterSpacing: -0.04em
  amount-xl:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: 36px
    fontWeight: 500
    lineHeight: 1.0
    letterSpacing: -0.04em
    fontVariantNumeric: tabular-nums
  balance:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: 28px
    fontWeight: 500
    lineHeight: 1.0
    letterSpacing: -0.035em
    fontVariantNumeric: tabular-nums
  title-lg:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: 20px
    fontWeight: 500
    lineHeight: 1.2
    letterSpacing: -0.025em
  title-md:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: 17px
    fontWeight: 500
    lineHeight: 1.25
    letterSpacing: -0.02em
  keypad-digit:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: 24px
    fontWeight: 500
    lineHeight: 1.0
    letterSpacing: -0.02em
  body-lg:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: 0
  body:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: 0
  body-strong:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 15px
    fontWeight: 600
    lineHeight: 1.4
    letterSpacing: 0
  button:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 15px
    fontWeight: 500
    lineHeight: 1.2
    letterSpacing: 0
  caption:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 13px
    fontWeight: 400
    lineHeight: 1.45
    letterSpacing: 0
  field-label:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 1.3
    letterSpacing: 0
  tile-label:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 1.25
    letterSpacing: 0
  eyebrow:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 11px
    fontWeight: 500
    lineHeight: 1.4
    letterSpacing: 0.08em
    textTransform: uppercase
  micro:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 11px
    fontWeight: 400
    lineHeight: 1.4
    letterSpacing: 0

rounded:
  none: 0px
  xs: 4px
  sm: 10px
  tile: 16px
  md: 18px
  lg: 22px
  xl: 26px
  pill: 999px
  full: 50%

spacing:
  xxs: 4px
  xs: 8px
  sm: 12px
  md: 16px
  lg: 24px
  xl: 32px
  xxl: 48px
  screen: 24px
  screen-dense: 16px
  section: 40px

components:
  app-bar:
    backgroundColor: "{colors.cream}"
    textColor: "{colors.ink}"
    typography: "{typography.title-lg}"
    height: 56px
    padding: 0 16px
  home-header:
    backgroundColor: "{colors.cream}"
    textColor: "{colors.ink}"
    typography: "{typography.title-md}"
    padding: 16px
  segmented-control:
    backgroundColor: "{colors.white}"
    textColor: "{colors.ink}"
    border: "inset 1px {colors.line}"
    typography: "{typography.button}"
    rounded: "{rounded.pill}"
    padding: 4px
    height: 48px
  segmented-control-active:
    backgroundColor: "{colors.lime}"
    textColor: "{colors.on-lime}"
    rounded: "{rounded.pill}"
    height: 40px
  balance-card:
    backgroundColor: "{colors.violet}"
    textColor: "{colors.on-violet}"
    typography: "{typography.balance}"
    rounded: "{rounded.lg}"
    padding: 20px
  balance-card-add:
    backgroundColor: transparent
    textColor: "{colors.mute}"
    border: "dashed 1.5px {colors.line-strong}"
    rounded: "{rounded.lg}"
  quick-action-tile:
    backgroundColor: "{colors.bone}"
    textColor: "{colors.ink}"
    typography: "{typography.tile-label}"
    rounded: "{rounded.tile}"
    size: 56px
  quick-action-tile-accent:
    backgroundColor: "{colors.lime}"
    textColor: "{colors.on-lime}"
    rounded: "{rounded.tile}"
    size: 56px
  section-header:
    textColor: "{colors.ink}"
    typography: "{typography.title-md}"
    padding: 0 0 12px
  button-primary:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.on-ink}"
    typography: "{typography.button}"
    rounded: "{rounded.pill}"
    padding: 14px 24px
    height: 52px
  button-primary-disabled:
    backgroundColor: "{colors.disabled-fill}"
    textColor: "{colors.disabled-text}"
    rounded: "{rounded.pill}"
    height: 52px
  button-secondary:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    border: "inset 1px {colors.line-strong}"
    typography: "{typography.button}"
    rounded: "{rounded.pill}"
    padding: 14px 24px
    height: 52px
  button-on-accent:
    backgroundColor: "{colors.white}"
    textColor: "{colors.ink}"
    typography: "{typography.button}"
    rounded: "{rounded.pill}"
    padding: 10px 18px
    height: 44px
  button-small:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.on-ink}"
    typography: "{typography.caption}"
    rounded: "{rounded.pill}"
    padding: 6px 14px
    height: 32px
  text-link:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    typography: "{typography.body-strong}"
    textDecoration: underline
  floating-action-pill:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.on-ink}"
    typography: "{typography.button}"
    rounded: "{rounded.pill}"
    padding: 12px 22px
    height: 48px
  bottom-action-bar:
    backgroundColor: "{colors.cream}"
    border: "top 1px {colors.line}"
    padding: 12px 24px 32px
  text-field:
    backgroundColor: "{colors.white}"
    textColor: "{colors.ink}"
    border: "inset 1px {colors.line-input}"
    typography: "{typography.body}"
    rounded: "{rounded.sm}"
    padding: 8px 16px
    height: 56px
  text-field-focus:
    backgroundColor: "{colors.white}"
    border: "inset 1.5px {colors.ink}"
    rounded: "{rounded.sm}"
  text-field-error:
    backgroundColor: "{colors.white}"
    border: "inset 1.5px {colors.error}"
    rounded: "{rounded.sm}"
  text-field-readonly:
    backgroundColor: "{colors.bone}"
    textColor: "{colors.ink}"
    rounded: "{rounded.sm}"
  amount-field:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    border: "bottom 1px {colors.line-strong}"
    typography: "{typography.amount-xl}"
    padding: 8px 0
  numeric-keypad:
    backgroundColor: "{colors.keypad-tray}"
    padding: 6px
  numeric-keypad-key:
    backgroundColor: "{colors.white}"
    textColor: "{colors.ink}"
    typography: "{typography.keypad-digit}"
    rounded: "{rounded.xs}"
    height: 48px
  option-card:
    backgroundColor: "{colors.white}"
    textColor: "{colors.ink}"
    border: "inset 1px {colors.line}"
    typography: "{typography.body-strong}"
    rounded: "{rounded.sm}"
    padding: 16px
  option-card-selected:
    backgroundColor: "{colors.success-bg}"
    textColor: "{colors.ink}"
    border: "inset 1.5px {colors.success-border}"
    rounded: "{rounded.sm}"
  option-card-disabled:
    backgroundColor: "{colors.white}"
    textColor: "{colors.disabled-text}"
    border: "inset 1px {colors.line}"
    rounded: "{rounded.sm}"
  card:
    backgroundColor: "{colors.white}"
    textColor: "{colors.ink}"
    border: "inset 1px {colors.line}"
    typography: "{typography.body}"
    rounded: "{rounded.md}"
    padding: 16px
  settings-group:
    backgroundColor: "{colors.white}"
    textColor: "{colors.ink}"
    typography: "{typography.body-strong}"
    rounded: "{rounded.md}"
  list-row:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    border: "bottom 1px {colors.line}"
    typography: "{typography.body-strong}"
    height: 56px
    padding: 0 16px
  key-value-card:
    backgroundColor: "{colors.white}"
    textColor: "{colors.ink}"
    border: "inset 1px {colors.line}"
    typography: "{typography.body}"
    rounded: "{rounded.md}"
    padding: 16px
  info-box:
    backgroundColor: "{colors.mist}"
    textColor: "{colors.ink}"
    border: "inset 1px {colors.line-strong}"
    typography: "{typography.caption}"
    rounded: "{rounded.sm}"
    padding: 12px 16px
  feature-panel-lime:
    backgroundColor: "{colors.lime}"
    textColor: "{colors.on-lime}"
    typography: "{typography.display-lg}"
    rounded: "{rounded.xl}"
    padding: 24px
  feature-panel-violet:
    backgroundColor: "{colors.violet}"
    textColor: "{colors.on-violet}"
    typography: "{typography.display-lg}"
    rounded: "{rounded.xl}"
    padding: 24px
  feature-panel-bone:
    backgroundColor: "{colors.bone}"
    textColor: "{colors.ink}"
    rounded: "{rounded.xl}"
    padding: 24px
  chip-filter:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    border: "inset 1px {colors.line-strong}"
    typography: "{typography.caption}"
    rounded: "{rounded.pill}"
    padding: 6px 14px
    height: 32px
  chip-filter-active:
    backgroundColor: "{colors.lime}"
    textColor: "{colors.on-lime}"
    rounded: "{rounded.pill}"
  chip-status:
    backgroundColor: "{colors.white}"
    textColor: "{colors.ink}"
    typography: "{typography.micro}"
    rounded: "{rounded.pill}"
    padding: 3px 10px
  floating-dialog:
    backgroundColor: "{colors.white}"
    textColor: "{colors.ink}"
    typography: "{typography.title-lg}"
    rounded: "{rounded.lg}"
    padding: 20px
  selection-sheet:
    backgroundColor: "{colors.cream}"
    textColor: "{colors.ink}"
    typography: "{typography.title-lg}"
    rounded: "{rounded.lg}"
    padding: 16px
  toast:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.on-ink}"
    typography: "{typography.caption}"
    rounded: "{rounded.md}"
    padding: 14px 16px
  empty-state:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    typography: "{typography.title-lg}"
    padding: 40px 24px
  progress-steps:
    backgroundColor: "{colors.line}"
    textColor: "{colors.ink}"
    rounded: "{rounded.pill}"
    height: 4px
  toggle:
    backgroundColor: "{colors.line-strong}"
    rounded: "{rounded.pill}"
    size: 48px x 28px
  toggle-on:
    backgroundColor: "{colors.ink}"
    rounded: "{rounded.pill}"
  avatar-monogram:
    backgroundColor: "{colors.bone}"
    textColor: "{colors.ink}"
    typography: "{typography.eyebrow}"
    rounded: "{rounded.full}"
    size: 40px
---

## Overview

This is a synthesis, not a capture. Two sources were measured and merged:

- **Studio Keffi** (studiokeffi.com, see `DESIGN-studiokeffi.md`) gives the **visual chassis**: cream canvas, ink text, Inter Display at weight 500 with tight tracking, a two-part shape grammar (pill for anything pressable, 18–26 slab for anything that holds content), hairline rings instead of shadows, and two accents that only ever fill whole surfaces.
- **wondr by BNI** (187 screens, see `analysis/wondr-bni.md`) gives the **mobile banking skeleton**: how a finance home is organized without a bottom tab bar, how balances are masked, how money is entered, how choices are made in sheets, and how empty lists read.

The result reads like a calm printed statement that happens to be interactive. Most of a screen is cream and ink. Color appears as objects: the violet balance card, a lime active pill, a lime feature panel. Numbers carry the hierarchy: balances and amounts are the largest type on any screen, set in Inter Display with tabular figures.

Wondr's own color system (orange, teal CTA, turquoise tiles) is **not** carried over. Its useful lesson is the discipline behind it, "three accents, three jobs", which is re-cast here in Keffi's palette:

| Job | wondr | This system |
|---|---|---|
| Do it (primary action) | teal #71DBD3 pill, black label | `{colors.ink}` pill, cream label |
| You are here (selected, active) | lime #DDEF59 | `{colors.lime}` |
| This is your money / brand object | orange #FF7F06 account card | `{colors.violet}` balance card |

**Key Characteristics:**
- Cream (#f5f5f2) canvas, ink (#111213) text, white for cards that sit on cream, bone (#e9e9e4) for quiet fills and read-only fields.
- Ink pill is the only primary button. Lime marks selection. Violet marks the user's money. Neither accent is ever used for text.
- Inter Display 500 for every title and every amount, negative tracking, tabular numerals. Inter 400 at 15px for body.
- Pill for pressables, 10px for things you type into or pick from, 16px tiles, 18px cards, 22px balance cards and dialogs, 26px feature panels.
- No bottom tab bar on home: a three-way segmented control swaps the home body, and a floating ink pill holds the single most frequent action.
- Balances masked by default with an eye toggle.
- Flat surfaces with 1px translucent-ink rings. Shadows only on things that float (bottom action bar edge, floating pill, toast).

## Colors

> **Sources:** Keffi tokens are the site's own CSS custom properties. wondr values are pixel samples from 590 px wide screenshots (±4 per channel). New values introduced by this synthesis are marked *(new)*.

### Brand & Accent
- **Ink** (`{colors.ink}`, #111213): the action color. Primary buttons, floating action pill, active toggle, focused field border, text links (underlined). From Keffi, where every primary pill is ink.
- **Lime** (`{colors.lime}`, #c4e22e): "you are here". Active segment, active filter chip, active month chip, "New" badges on tiles, and the occasional lime feature panel. Ink text on lime only. Both sources independently use lime for this job (Keffi #c4e22e, wondr #DDEF59); Keffi's hex wins.
- **Violet** (`{colors.violet}`, #5b31c8): "your money". Balance card fill and the occasional violet feature panel. White text on violet.
- **Lime Tint** (`{colors.lime-tint}`, #eef5c4) *(new)* and **Violet Tint** (`{colors.violet-tint}`, #e4dcf6) *(new)*: soft header bands for context screens, in the way wondr tints headers per feature (teal for portfolio, purple for points).

### Surface
- **Cream** (`{colors.cream}`, #f5f5f2): page background, app bar, bottom action bar, selection sheets.
- **White** (`{colors.white}`, #ffffff): cards, fields, dialogs, settings groups, keypad keys. White on cream gives separation without a shadow.
- **Mist** (`{colors.mist}`, #f9f9f9): info boxes and a second light band where two white areas meet.
- **Bone** (`{colors.bone}`, #e9e9e4): neutral quick-action tiles, read-only fields, illustration and image placeholders, avatar fill.
- **Keypad Tray** (`{colors.keypad-tray}`, #dcdcd7): behind the custom amount keypad (wondr uses #DADADA; warmed to match cream).
- **Scrim** (`{colors.scrim}`, ink at 64%): behind dialogs and sheets. wondr measured about 76% black; softened because the canvas is warmer.

### Text
- **Ink** (`{colors.ink}`): every title, body line and amount.
- **Mute** (`{colors.mute}`, ink 55%): secondary lines, captions, meta. Alpha, not a separate gray (Keffi rule).
- **Mute Strong** (`{colors.mute-strong}`, ink 70%): secondary text on lime, where 55% loses contrast.
- **Placeholder** (`{colors.placeholder}`, ink 40%): field placeholders and the "0" in an empty amount.
- **Disabled Text** (`{colors.disabled-text}`, ink 35%): label on disabled buttons and disabled options.
- **On Ink** (`{colors.on-ink}`, cream): text on ink. Never pure white on ink.

### Status
Status is quiet, as in wondr: an icon plus ink text, rarely colored text.
- **Success** (`{colors.success}`, #10b880), **Success BG** (`{colors.success-bg}`, #e1fef7), **Success Border** (`{colors.success-border}`, #30aa87): the selected option card and success icons. From wondr.
- **Positive** (`{colors.positive}`, #2f9e44): income and positive returns, the one place status color is text.
- **Error** (`{colors.error}`, #d65858): error icon disc, error field border, negative amounts. Message text stays ink.
- **Error BG** (`{colors.error-bg}`, #fdecec) *(new)* and **Warning** (`{colors.warning}`, #f2a33a) *(new)*: neither source had a warning state; added for over-budget and due-soon states.

### Hairlines & Borders
- **Line** (`{colors.line}`, ink 12%): card rings, list dividers, segmented track ring, bottom bar top edge.
- **Line Strong** (`{colors.line-strong}`, ink 20%): secondary button ring, filter chip ring, dashed add-card, amount underline.
- **Line Input** (`{colors.line-input}`, ink 25%): text field ring, slightly stronger than a card so fields read as fields (wondr uses #BFBFBF for this reason).
- All borders are drawn as `inset 0 0 0 1px` rings so they tint correctly on any surface.

### Brand Gradient
**No gradients.** Neither source uses gradients in UI chrome. Atmosphere comes from flat color slabs and illustrations.

## Typography

### Font Family
- **Display**: `Inter Display, Inter, system-ui, sans-serif`, weight 500, with `font-feature-settings: "cv05" 1, "cv12" 1, "cv13" 1`. Used for titles, balances, amounts and keypad digits.
- **Body / UI**: `Inter, system-ui, sans-serif`. Body, buttons, labels, captions.
- **Numerals**: `font-variant-numeric: tabular-nums` on every amount, balance and table of figures so columns align and numbers don't jump while typing.

### Hierarchy

Sizes are dp on a 393 dp phone. Keffi's viewport-scaled display sizes are scaled down to wondr's measured mobile hierarchy, keeping Keffi's weight and tracking.

| Token | Size | Weight | Line Height | Letter Spacing | Use |
|---|---|---|---|---|---|
| `{typography.display-xl}` | 40 | 500 | 0.98 | -0.045em | Onboarding hero, celebration screens |
| `{typography.display-lg}` | 30 | 500 | 1.05 | -0.04em | One-question-per-screen titles (signup, setup), feature panel titles |
| `{typography.amount-xl}` | 36 | 500 | 1.0 | -0.04em | Amount entry "Rp 0", limit editor amount |
| `{typography.balance}` | 28 | 500 | 1.0 | -0.035em | Balance on the balance card, totals |
| `{typography.title-lg}` | 20 | 500 | 1.2 | -0.025em | App bar title, dialog and sheet titles, empty-state title |
| `{typography.title-md}` | 17 | 500 | 1.25 | -0.02em | Section headers, card titles, greeting |
| `{typography.keypad-digit}` | 24 | 500 | 1.0 | -0.02em | Custom keypad keys |
| `{typography.body-lg}` | 16 | 400 | 1.5 | 0 | Onboarding and empty-state body |
| `{typography.body}` | 15 | 400 | 1.5 | 0 | Default body, field values |
| `{typography.body-strong}` | 15 | 600 | 1.4 | 0 | List row titles, option titles, key-value values, text links |
| `{typography.button}` | 15 | 500 | 1.2 | 0 | All buttons, segmented labels |
| `{typography.caption}` | 13 | 400 | 1.45 | 0 | Secondary lines, helper text, chips, toast |
| `{typography.field-label}` | 12 | 400 | 1.3 | 0 | Floating field labels |
| `{typography.tile-label}` | 12 | 500 | 1.25 | 0 | Quick-action captions (two lines allowed) |
| `{typography.eyebrow}` | 11 | 500 | 1.4 | +0.08em, uppercase | Section eyebrows, monograms |
| `{typography.micro}` | 11 | 400 | 1.4 | 0 | Status chips, timestamps |

### Principles
- **Weight 500 for display, 600 only for emphasis inside body.** wondr uses 700 for titles and amounts; this system replaces that with Keffi's 500 plus tight tracking, which reads calmer at the same size. 700 is not used.
- **Tracking tightens with size:** -0.02em at 17, -0.025em at 20, -0.035em at 28, -0.04 to -0.045em at 30–40. Body text is untracked.
- **Amounts are the loudest type on the screen.** "Rp" is set in the same size and weight as the digits (wondr pattern). Use the Indonesian dot separator consistently (`Rp150.000`); wondr mixes dots and commas, don't.
- **Body is 15, not 16.** Both sources agree (Keffi 15/1.55, wondr 14–15).
- **Uppercase only at 11px with +0.08em tracking.** Everything else sentence case.
- **Muted text is ink at an alpha**, so it stays warm on cream, white and lime.

### Note on Font Substitutes
Inter and Inter Display are open source. If only variable Inter is available, use `font-optical-sizing: auto` with weight 500 for display. wondr's own face is unconfirmed (closest by eye: Plus Jakarta Sans, Manrope, Satoshi); it is not used here.

## Layout

### Spacing System
- **Base unit:** 4. Structural steps 8 / 12 / 16 / 24 / 32 / 48.
- **Screen margin:** `{spacing.screen}` 24 on task screens (forms, transfer, review). `{spacing.screen-dense}` 16 on home and settings, where cards run closer to the edge (both measured in wondr).
- **Section gap:** `{spacing.section}` 40 between home sections.
- **Stacked fields:** 56 tall with 16 gap (wondr 53 + 24; tightened because labels sit inside the field).
- **Option cards in a sheet:** 12 gap. Sheet and dialog padding 16–20.
- **List rows:** 56 tall. Settings rows inside a group: 56.
- **Quick-action grid:** 4 columns of 56 tiles; caption 8 below; row gap 20.
- **Bottom action bar:** 12 top, 24 sides, 32 bottom (home indicator).

### Grid & Container
- **Phone:** single column, full-width cards and fields. Horizontal carousels for balance cards (next card peeks 24 at the right edge) and promo panels, with 8 dp dots (active ink, inactive line-strong).
- **PWA / desktop:** content locks at 560 wide for task flows; home may use a 2-column grid at ≥ 860 (see Responsive).

### Whitespace Philosophy
Keffi's "few elements per viewport" applied to a bank: one question per screen in setup flows (wondr's KYC pattern), one big number per screen in money flows. The home screen is the only dense surface, and even there each section has a title and room.

## Elevation & Depth

| Level | Treatment | Use |
|---|---|---|
| Flat | No shadow, no ring | Page, sections, feature panels, balance card, tiles |
| Hairline ring | `inset 0 0 0 1px {colors.line}` | Cards, option cards, segmented track, chips |
| Surface step | White on cream | Cards and settings groups on the page |
| Overlap | White sheet with 22 top corners over a tinted header | Profile, portfolio, context screens (wondr pattern) |
| Float | `0 -8px 24px -12px rgba(17,18,19,.18)` | Bottom action bar edge |
| Float pill | `0 12px 32px -18px rgba(17,18,19,.5)` | Floating action pill (Keffi's compact-header shadow) |
| Toast | `0 18px 50px rgba(17,18,19,.25)` | Toast (Keffi's consent toast shadow) |
| Scrim | `{colors.scrim}` | Behind dialogs and sheets |

**Shadow philosophy.** Both sources are flat; both reserve shadow for chrome that floats over content. Cards, buttons and text never get a shadow.

## Shapes

### Border Radius Scale

| Token | Value | Use |
|---|---|---|
| `{rounded.none}` | 0 | Full-bleed bands and headers |
| `{rounded.xs}` | 4 | Keypad keys, count badges |
| `{rounded.sm}` | 10 | Text fields, option cards, info boxes: anything you type into or pick from |
| `{rounded.tile}` | 16 | Quick-action tiles (56 square) |
| `{rounded.md}` | 18 | Cards, settings groups, key-value cards, toast |
| `{rounded.lg}` | 22 | Balance card, floating dialogs, selection sheets |
| `{rounded.xl}` | 26 | Feature panels |
| `{rounded.pill}` | 999 | Every button, segmented control, chip, toggle, floating pill |
| `{rounded.full}` | 50% | Avatars, icon discs |

The split follows wondr's "radius by role" and Keffi's "pill vs slab". wondr's very small radii (5–8) are raised to Keffi's softer 10–22 range. On iOS and in Flutter, use continuous (squircle) corners where available; wondr's corners are continuous.

### Illustration Geometry
- Flat illustrations sit inside a rounded colored panel (`{rounded.lg}`) or are clipped into a card corner, as in wondr, using lime, violet and bone instead of wondr's orange/turquoise.
- One reusable empty-state illustration across all empty lists.
- Institution marks are colored monograms in circles, never official logos.

## Components

### Navigation

**`home-header`**: cream band. Wordmark left; on the right an icon button for notifications (lime dot when unread) and the avatar. Greeting row in `{typography.title-md}`. No bottom tab bar.

**`segmented-control`** with **`segmented-control-active`**: the home switcher (e.g. three segments) and the two-option switcher on sub-screens. White pill track 48 tall with an ink-12% ring and 4 inset; the active segment is a lime pill 40 tall with ink text. Sub-screen variant can use a bone track. The active pill slides between segments.

**`app-bar`**: cream, 56 tall, back arrow at 16, left-aligned title in `{typography.title-lg}` next to the arrow (wondr: no large-title collapse). Optional trailing icon buttons (filter, info).

**`floating-action-pill`**: ink pill 48 tall, centered, floating 24 above the safe area, with the single most frequent action ("+ Catat" style). Float pill shadow. It replaces wondr's black QRIS pill.

### Buttons

**`button-primary`**: ink pill, cream label, `{typography.button}`, 52 tall, full width minus screen margins when pinned. Press: `scale(0.97)` with Keffi's ease. Trailing `→` allowed on forward steps.

**`button-primary-disabled`**: stays visible and greyed until the form is valid (wondr): `{colors.disabled-fill}` with `{colors.disabled-text}`.

**`button-secondary`**: transparent with a `{colors.line-strong}` ring, ink label. Stacked under a primary in dialogs.

**`button-on-accent`**: white pill on violet or lime surfaces, where ink would be heavy.

**`button-small`**: 32 tall ink pill for inline actions inside cards and coach marks.

**`text-link`**: ink, 600, underlined. Section header actions ("Lihat semua", "Ubah"). Not colored.

### Cards & Containers

**`balance-card`**: violet slab, 22 radius, 20 padding. Top: account or envelope name (`{typography.title-md}`, white) and a white status chip ("Utama"). Middle: label in `{typography.caption}` at white 70%, masked balance "Rp••••••" in `{typography.balance}` with an eye toggle. Masked by default. Sits in a carousel; the last item is **`balance-card-add`** (dashed `{colors.line-strong}` ring, "+" and label). A thin decorative arc in white 12% may bleed off the right edge (wondr's concentric arcs).

**`quick-action-tile`**: 56 square, 16 radius, bone fill, 24 ink line icon (2 stroke, round caps); caption below in `{typography.tile-label}`. One or two tiles may use **`quick-action-tile-accent`** (lime). A "Semua" tile uses a white fill with a line ring and a 2×2 grid icon. "New" badge: small lime pill overlapping the top-right corner.

**`section-header`**: title left in `{typography.title-md}`, `{component.text-link}` right.

**`card`**: white, 18 radius, line ring, 16 padding. Stat-split variant: lower half split into two columns by a vertical line, label in caption mute, value in body-strong (positive values in `{colors.positive}`).

**`key-value-card`**: label left in body, value right in body-strong, a divider before the bold total row. Used in review and detail screens.

**`settings-group`**: white 18-radius cards on cream; rows 56 tall with a 24 ink line icon, label in body-strong, chevron or toggle trailing, inset dividers between rows.

**`list-row`**: full-width row with a `{colors.line}` bottom divider; leading monogram or icon, title, optional caption, trailing amount (tabular) or chevron.

**`info-box`**: mist fill, line-strong ring, info icon, caption text.

**`feature-panel-lime` / `-violet` / `-bone`**: Keffi's service panel at phone scale: 26 radius, 24 padding, title in `{typography.display-lg}`, one line of body, one `{component.button-on-accent}` or `{component.button-primary}`. Used for onboarding slides, promos and insight highlights. At most one accent panel per screen.

**`chip-filter`** / **`chip-filter-active`**: outline pill, 32 tall; active is lime. Month chips in history use the same component in a horizontal scroll.

**`chip-status`**: small white or bone pill with 11px text ("Utama", "Baru").

**`avatar-monogram`**: 40 circle, bone fill, two-letter initials in `{typography.eyebrow}`. Also used for institutions.

### Inputs & Forms

**`text-field`**: white, 10 radius, line-input ring, 56 tall. Floating label in `{typography.field-label}` mute above the value inside the box. Trailing affordance: chevron (picker), clear "×", contact icon. Helper or counter right-aligned below in caption.
- **`text-field-focus`**: 1.5 ink ring.
- **`text-field-error`**: 1.5 error ring, and below it a red disc "!" icon followed by ink caption text (wondr: the message is not red).
- **`text-field-readonly`**: bone fill, no ring.

**`amount-field`**: borderless, "Rp 0" in `{typography.amount-xl}` over a single line-strong underline; "0" in `{colors.placeholder}` until typed. Label above in field-label. Quick-amount chips (2 columns, 44 tall, `{rounded.sm}` option cards) may sit below.

**`numeric-keypad`**: custom in-app keypad for amounts. Tray `{colors.keypad-tray}`, white keys 48 tall at 4 radius in a 3×4 grid with "000" and backspace, digits in `{typography.keypad-digit}`, then a full-width `{component.button-primary}` "Selesai".

**`option-card`**: for single choice in sheets and one-question screens. White, 10 radius, line ring, 16 padding, title in body-strong plus caption details. **Selected**: success-bg fill, success-border ring, check icon. **Disabled**: disabled text plus an inline reason line with the error disc icon.

**`toggle`**: 48×28 pill; off line-strong track, on ink track, white knob.

**Radio / checkbox**: ink 2 stroke outline; checked fills ink with a cream tick (wondr).

### Overlays

**`floating-dialog`**: white, 22 radius, 20 padding, inset 24 from screen edges and above the home indicator, over the scrim. Close "×" top right, title in title-lg, body, stacked buttons (primary above secondary). Illustration variant: a rounded colored panel at the top.

**`selection-sheet`**: cream, 22 radius on all corners, floating with 16 inset (wondr builds most sheets as floating cards, not edge-to-edge). Title, then a list of `{component.option-card}`s. A grabber (36×5, line-strong) only when the sheet is draggable.

**`toast`**: ink, cream text, 18 radius, 14×16 padding, toast shadow, bottom-centered above the action bar. Enters with fade + translateY 16. Neither source captured a mobile toast; this is Keffi's consent toast at phone scale.

**Coach mark**: scrim over the screen with the target cut out in a rounded rect, plus a white tooltip card with "Lewati" (secondary) and "Lihat" (`{component.button-small}`) (wondr pattern).

### Feedback & Progress

**`empty-state`**: one reusable spot illustration on a bone or lime-tint rounded panel (about 140×88), title in title-lg, one or two lines of body-lg mute explaining how to fill the list. No CTA inside; the screen's own button remains (wondr).

**`progress-steps`**: segmented 4-tall bars, one per step, ink fill on a line track (onboarding and multi-step setup). "Langkah 1 dari 3" caption optional.

**Masking**: balances and account numbers masked by default with an eye toggle; the toggle state persists for the session.

### Footer
Mobile has no footer. On PWA desktop, a minimal ink band with mute-on-dark legal text in `{typography.micro}` may close long pages.

## Do's and Don'ts

### Do
- Keep screens cream and ink. Bring color in as objects: one violet balance card, lime for whatever is selected.
- Use the ink pill for every primary action and nothing else.
- Set every title and every amount in Inter Display 500 with negative tracking and tabular numerals.
- Mask balances by default with an eye toggle.
- Ask one question per screen in setup flows; show one big number per screen in money flows.
- Keep the primary button visible and greyed until the form is valid.
- Show errors as an icon plus ink text under the control.
- Draw borders as inset 1px translucent-ink rings.
- Use one ease, `cubic-bezier(.25, 1, .3, 1)`: 200–300ms for UI (segment slide, sheet in), 500ms for larger transitions.
- Respect `prefers-reduced-motion`: replace slides and scales with fades.

### Don't
- Don't use lime or violet for text, links or icons.
- Don't use pure white text on ink; use cream.
- Don't use weight 700, and don't use 600 for titles.
- Don't add shadows to cards, buttons or text.
- Don't add a bottom tab bar to home; use the segmented control and the floating action pill.
- Don't color links; links are ink and underlined.
- Don't put more than one accent panel (lime or violet) on one screen besides the balance card.
- Don't use gradients.
- Don't use official bank or e-wallet logos; use monograms.
- Don't mix number formats; always the Indonesian dot separator.

## Responsive Behavior

### Breakpoints

| Name | Width | Key Changes |
|---|---|---|
| Small phone | < 360 | Quick-action grid stays 4 columns with 52 tiles; display-xl drops to 34, amount-xl to 32 |
| Phone | 360–559 | Base layout described in this document |
| Large phone / small tablet | 560–859 | Content locks at 560 centered on cream; dialogs stay 400 max; carousels show 1.5 cards |
| Tablet / desktop (PWA) | ≥ 860 | Home becomes 2 columns (balance + quick actions left, insights right); task flows stay 560 centered; floating action pill moves to bottom-right; segmented control may become a left rail |

560 and 860 are Keffi's own two breakpoints; everything between scales fluidly.

### Touch Targets
- Minimum 44×44. Buttons 52, segmented control 48, list rows 56, keypad keys 48, quick-action tiles 56.
- Filter chips are 32 visually; pad their hit area to 44.

### Collapsing Strategy
- **Home**: 2 columns (≥ 860) → 1 column.
- **Balance carousel**: shows 2 cards (≥ 860) → 1.5 → 1 with a peek.
- **Dialogs**: centered card max 400 (≥ 560) → floating card inset 24.
- **Selection sheets**: centered dialog (≥ 860) → floating bottom card.

### Image Behavior
- Illustrations are vector and scale; spot illustrations keep their panel ratio.
- No photography in the product UI.

## Iteration Guide

1. Work on one component at a time and reference its YAML key (`{component.balance-card}`, `{component.option-card-selected}`).
2. Variants (`-active`, `-selected`, `-disabled`, `-focus`, `-lime`) are separate entries in `components:`.
3. Use `{token.refs}`; never inline hex.
4. Display = Inter Display 500, negative tracking. Body = Inter 400, 15/1.5. Keep the boundary.
5. Before adding chrome for emphasis, change the surface (cream → white card → lime panel).
6. When choosing a flow pattern, look up the matching wondr label folder in `wondr-bni/` (checkout, payment_method, transaction_history, empty_state, kyc…) and the screen numbers cited in `analysis/wondr-bni.md`.
7. New motion uses `cubic-bezier(.25, 1, .3, 1)`.

## Known Gaps

- This is a synthesis. Values marked *(new)*, the scaled mobile type sizes, and the radius mapping are design decisions, not measurements.
- Not reconciled with the project's current palette (D-60) or the bundled Plus Jakarta Sans; the owner decides whether this direction replaces or informs them.
- wondr captures come from a new zero-balance account: no PIN pad, OTP entry, transfer review, success receipt or filled transaction rows were seen. Those components are undocumented here.
- No dark mode in either source. A dark variant (ink canvas, cream text, the same accents) is plausible but not specified.
- Keffi's motion (magnetic buttons, pinned scroll, sticky stacking) is web-scroll motion and is not carried into the app beyond the ease curve.
- Contrast of white text on violet (#5b31c8) and ink on lime (#c4e22e) passes AA by calculation; mute (ink 55%) on lime and on violet-tint was not checked.
- Budget-specific components (envelope progress bars, over-budget states, journal entry rows) have no direct source and need their own design pass.
