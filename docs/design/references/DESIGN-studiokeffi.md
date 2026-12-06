---
version: alpha
name: StudioKeffi-design-analysis
description: An editorial studio site built on a warm off-white "cream" canvas and a near-black ink, punctuated by exactly two loud accents — an acid lime (#c4e22e) and a deep violet (#5b31c8) — used as whole-surface fills, never as text. Inter Display at weight 500 with aggressive negative tracking (-0.05em) carries every headline at viewport-scaled sizes; Inter 15px carries the body. Everything interactive is a 999px pill; every container is a soft 18–26px slab. Depth comes from 1px inset hairline rings and color-block section changes, not drop shadows. Motion is scroll-driven (Lenis smooth scroll, pinned showreel, sticky stacking service cards, masked line reveals) on one custom ease.

colors:
  ink: "#111213"
  cream: "#f5f5f2"
  white: "#ffffff"
  bone: "#e9e9e4"
  mist: "#f9f9f9"
  lime: "#c4e22e"
  lime-soft: "#dbe64c"
  violet: "#5b31c8"
  mute: "#1112138c"
  mute-strong: "#111213b3"
  mute-on-dark: "#f5f5f299"
  line: "#1112131f"
  line-strong: "#11121333"
  line-on-dark: "#f5f5f229"
  ring-on-dark-strong: "#f5f5f24d"
  nav-glass: "#f5f5f2b8"
  nav-glass-dark: "#111213e6"
  overlay-chip: "#ffffff29"
  footer-mark: "#2c2925"
  reel-canvas: "#1d1b18"
  sticky-note: "#fdef75"
  on-ink: "#f5f5f2"
  on-lime: "#111213"
  on-violet: "#ffffff"

typography:
  display-xxl:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: clamp(60px, 9vw, 168px)
    fontWeight: 500
    lineHeight: 0.9
    letterSpacing: -0.055em
  hero-display:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: clamp(44px, 6.3vw, 150px)
    fontWeight: 500
    lineHeight: 0.94
    letterSpacing: -0.05em
  display-xl:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: clamp(44px, 6vw, 120px)
    fontWeight: 500
    lineHeight: 1.0
    letterSpacing: -0.05em
  display-lg:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: clamp(48px, 5.2vw, 88px)
    fontWeight: 500
    lineHeight: 0.95
    letterSpacing: -0.05em
  display-md:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: clamp(40px, 4.6vw, 80px)
    fontWeight: 500
    lineHeight: 0.98
    letterSpacing: -0.045em
  stat-number:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: clamp(48px, 4.6vw, 92px)
    fontWeight: 500
    lineHeight: 0.9
    letterSpacing: -0.055em
  statement:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: 48.96px
    fontWeight: 400
    lineHeight: 1.04
    letterSpacing: -0.03em
  footer-nav:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: 46.08px
    fontWeight: 500
    lineHeight: 1.05
    letterSpacing: -0.04em
  title-lg:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: 31.68px
    fontWeight: 500
    lineHeight: 1.05
    letterSpacing: -0.035em
  title-md:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: 25.2px
    fontWeight: 500
    lineHeight: 1.18
    letterSpacing: -0.03em
  tagline:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: 24.48px
    fontWeight: 400
    lineHeight: 1.2
    letterSpacing: -0.02em
  quote:
    fontFamily: "Inter Display, Inter, system-ui, sans-serif"
    fontSize: clamp(20px, 1.6vw, 26px)
    fontWeight: 400
    lineHeight: 1.22
    letterSpacing: -0.02em
  lead:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 18px
    fontWeight: 400
    lineHeight: 1.45
    letterSpacing: 0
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
    lineHeight: 1.55
    letterSpacing: 0
  button:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 1.55
    letterSpacing: 0
  button-large:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 16px
    fontWeight: 500
    lineHeight: 1.55
    letterSpacing: 0
  caption:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: 0
  nav-link:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 13px
    fontWeight: 400
    lineHeight: 1.55
    letterSpacing: 0
  label:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 1.55
    letterSpacing: 0.08em
    textTransform: uppercase
  micro-label:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 11px
    fontWeight: 400
    lineHeight: 1.55
    letterSpacing: 0.08em
    textTransform: uppercase
  legal:
    fontFamily: "Inter, system-ui, sans-serif"
    fontSize: 11px
    fontWeight: 400
    lineHeight: 1.55
    letterSpacing: 0.12em
    textTransform: uppercase

rounded:
  none: 0px
  xs: 3px
  sm: 10px
  md: 16px
  lg: 18px
  xl: 22px
  xxl: 26px
  pill: 999px
  full: 50%

spacing:
  xxs: 4px
  xs: 8px
  sm: 12px
  md: 16px
  lg: 20px
  xl: 26px
  xxl: 37.44px
  page-pad: clamp(16px, 2.6vw, 40px)
  section: 14vh
  section-lg: 18vh

components:
  button-ink:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.on-ink}"
    typography: "{typography.button}"
    rounded: "{rounded.pill}"
    padding: 13px 20px
    height: 48px
  button-ink-big:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.on-ink}"
    typography: "{typography.button-large}"
    rounded: "{rounded.pill}"
    padding: 18px 28px
    height: 61px
  button-light:
    backgroundColor: "{colors.white}"
    textColor: "{colors.ink}"
    typography: "{typography.button}"
    rounded: "{rounded.pill}"
    padding: 13px 20px
  button-line:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    border: "inset 1px {colors.line}"
    typography: "{typography.button}"
    rounded: "{rounded.pill}"
    padding: 13px 20px
  button-line-active:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.on-ink}"
    rounded: "{rounded.pill}"
  button-cream:
    backgroundColor: "{colors.cream}"
    textColor: "{colors.ink}"
    typography: "{typography.button}"
    rounded: "{rounded.pill}"
    padding: 11px 16px
  intro-call-pill:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.on-ink}"
    typography: "{typography.button}"
    rounded: "{rounded.pill}"
    padding: 7px 20px 7px 7px
    height: 46px
  pill-link-on-dark:
    backgroundColor: transparent
    textColor: "{colors.on-ink}"
    border: "inset 1px {colors.line-on-dark}"
    typography: "{typography.nav-link}"
    rounded: "{rounded.pill}"
    padding: 9px 15px
  tag-chip:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    border: "inset 1px {colors.line}"
    typography: "{typography.label}"
    rounded: "{rounded.pill}"
    padding: 5px 11px
  overlay-chip:
    backgroundColor: "{colors.overlay-chip}"
    textColor: "{colors.white}"
    typography: "{typography.nav-link}"
    rounded: "{rounded.pill}"
    padding: 6px 12px
  header-nav-pill:
    backgroundColor: "{colors.nav-glass}"
    textColor: "{colors.ink}"
    border: "inset 1px {colors.line}"
    typography: "{typography.nav-link}"
    rounded: "{rounded.pill}"
    padding: 4px
    height: 42px
  header-nav-link:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    typography: "{typography.nav-link}"
    rounded: "{rounded.pill}"
    padding: 7px 14px
  header-compact-bar:
    backgroundColor: "{colors.nav-glass-dark}"
    textColor: "{colors.on-ink}"
    border: "inset 1px {colors.line-on-dark}"
    rounded: "{rounded.pill}"
    padding: 4px 4px 4px 16px
    height: 40px
  header-cta:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.on-ink}"
    typography: "{typography.nav-link}"
    rounded: "{rounded.pill}"
    padding: 11px 18px
    height: 42px
  showreel:
    backgroundColor: "{colors.reel-canvas}"
    rounded: "{rounded.xl}"
  work-card-large:
    backgroundColor: "{colors.bone}"
    textColor: "{colors.ink}"
    typography: "{typography.title-lg}"
    rounded: "{rounded.lg}"
    aspectRatio: 16/11
  work-card-small:
    backgroundColor: "{colors.bone}"
    textColor: "{colors.ink}"
    typography: "{typography.title-lg}"
    rounded: "{rounded.lg}"
    aspectRatio: 4/5
  service-panel-lime:
    backgroundColor: "{colors.lime}"
    textColor: "{colors.on-lime}"
    typography: "{typography.display-lg}"
    rounded: "{rounded.xxl}"
    padding: 37.44px
  service-panel-bone:
    backgroundColor: "{colors.bone}"
    textColor: "{colors.ink}"
    rounded: "{rounded.xxl}"
    padding: 37.44px
  service-panel-violet:
    backgroundColor: "{colors.violet}"
    textColor: "{colors.on-violet}"
    rounded: "{rounded.xxl}"
    padding: 37.44px
  service-panel-white:
    backgroundColor: "{colors.white}"
    textColor: "{colors.ink}"
    rounded: "{rounded.xxl}"
    padding: 37.44px
  drawing-figure:
    backgroundColor: transparent
    border: "inset 1px currentColor 18%"
    typography: "{typography.micro-label}"
    rounded: "{rounded.lg}"
    padding: 14px 16px
  spec-list:
    backgroundColor: transparent
    border: "top 1px solid currentColor"
    typography: "{typography.caption}"
  stat-block:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    typography: "{typography.stat-number}"
  testimonial-card-cream:
    backgroundColor: "{colors.cream}"
    textColor: "{colors.ink}"
    typography: "{typography.quote}"
    rounded: "{rounded.xl}"
    padding: 26px
  testimonial-card-ink:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.on-ink}"
    rounded: "{rounded.xl}"
    padding: 26px
  testimonial-card-lime:
    backgroundColor: "{colors.lime}"
    textColor: "{colors.on-lime}"
    rounded: "{rounded.xl}"
    padding: 26px
  testimonial-card-violet:
    backgroundColor: "{colors.violet}"
    textColor: "{colors.on-violet}"
    rounded: "{rounded.xl}"
    padding: 26px
  avatar-monogram:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.on-ink}"
    typography: "{typography.label}"
    rounded: "{rounded.full}"
    size: 40px
  journal-row:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    border: "top 1px solid {colors.line}"
    typography: "{typography.title-md}"
    padding: 30px 0
  journal-thumb:
    backgroundColor: "{colors.bone}"
    rounded: "{rounded.sm}"
    aspectRatio: 4/5
  cta-band:
    backgroundColor: "{colors.lime}"
    textColor: "{colors.on-lime}"
    typography: "{typography.display-xxl}"
    padding: 18vh
  consent-toast:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.on-ink}"
    typography: "{typography.caption}"
    rounded: "{rounded.md}"
    padding: 20px
    width: 400px
  footer:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.on-ink}"
    typography: "{typography.footer-nav}"
    padding: 108px
  footer-wordmark:
    textColor: "{colors.footer-mark}"
    fontSize: 30vw
  custom-cursor:
    backgroundColor: "{colors.ink}"
    rounded: "{rounded.full}"
    size: 10px
---

## Overview

Keffi Studio's homepage reads like a printed studio monograph. The canvas is a warm off-white **cream** (#f5f5f2) and the text is a near-black **ink** (#111213); headlines are set huge in Inter Display at weight 500 with tight tracking, often three short lines stacked ("Explored widely. / Decided carefully. / Built to last."). Long stretches of the page are just cream, ink and photography.

Color arrives in **slabs**. Two loud accents, acid **lime** (#c4e22e) and deep **violet** (#5b31c8), never color a word or an icon on their own. They fill a whole surface: a service panel, a testimonial card, the closing CTA band. Section changes are color-block changes too: cream → white → ink → mist (#f9f9f9) → white → mist → lime → ink footer. That sequence is the page's pulse.

Shape grammar is two-part. Everything you can press is a full pill (`{rounded.pill}`, 999px): buttons, nav links, chips, social links. Everything that holds content is a soft slab: 18px for imagery, 22px for testimonial cards and the showreel, 26px for the big service panels. Hairlines are drawn as `inset 0 0 0 1px` box-shadows in translucent ink, so they tint correctly over any surface.

Motion carries much of the identity. Lenis smooth scrolling, a 300vh pinned hero where the showreel grows to full-bleed, sticky service panels that stack on top of each other, masked line-by-line text reveals, count-up stats, magnetic CTAs, a 10px difference-blend cursor, and a two-row testimonial marquee. Everything uses one ease: `cubic-bezier(.25, 1, .3, 1)`.

**Key Characteristics:**
- Warm neutral base: cream canvas (#f5f5f2), ink text (#111213), bone (#e9e9e4) as the image placeholder and quiet panel.
- Two accents used only as full-surface fills: lime (#c4e22e) and violet (#5b31c8). Violet also tints star ratings and process step numbers.
- Inter Display 500 at viewport-scaled sizes (44–168px) with -0.045 to -0.055em tracking and sub-1.0 line-height; Inter 400 at 15px/1.55 for body.
- Stylistic alternates `"cv05", "cv12", "cv13"` switched on for every display style (the `--display-features` token).
- Pill for every action, 18–26px slabs for every container, 50% circles for avatars.
- Hairlines as inset 1px rings in ink at 12% (`{colors.line}`) or cream at 16% on dark (`{colors.line-on-dark}`).
- Muted text is ink at 55% alpha (`{colors.mute}`), not a separate gray.
- Uppercase micro-labels (11–12px, +0.08em) as section eyebrows and spec keys.

## Colors

> **Source analyzed:** https://studiokeffi.com/ homepage at 1440, 1024, 768 and 375px widths, from computed styles plus the production stylesheet (`/_next/static/chunks/0h18mifyg0idy.css`). Named tokens come straight from the site's CSS custom properties (`--ink`, `--cream`, `--bone`, `--lime`, `--violet`, `--white`, `--mute`, `--line`, `--mute-l`, `--line-l`).

### Brand & Accent
- **Lime** (`{colors.lime}`, #c4e22e): the signature accent. Fills the Brand service panel, the closing CTA band, one testimonial card, and the avatar of the ink testimonial card. Used as the focus outline on the showreel (`outline: 2px solid var(--lime)`) and as the hover fill of the consent Accept button. Text on lime is always ink.
- **Violet** (`{colors.violet}`, #5b31c8): the second accent. Fills the Web service panel and one testimonial card (text turns white). As a foreground color it appears only on ★ ratings and process step numbers (01–04).
- **Lime Soft** (`{colors.lime-soft}`, #dbe64c): defined as `--f-lime`, a lighter lime used in case-study surfaces. Not seen on the homepage.

### Surface
- **Cream** (`{colors.cream}`, #f5f5f2): body background, the About section, the header nav glass base, cream testimonial cards, and text color on dark surfaces (`{colors.on-ink}`). The site never uses pure white text on ink; it uses cream.
- **White** (`{colors.white}`, #ffffff): Selected Work and Testimonials sections, the Systems service panel, the `button-light` fill.
- **Bone** (`{colors.bone}`, #e9e9e4): image placeholder behind every work card and journal thumbnail, and the Product service panel.
- **Mist** (`{colors.mist}`, #f9f9f9): process and journal section backgrounds. A near-white just off from white, used to separate two light sections.
- **Ink** (`{colors.ink}`, #111213): Services section, footer, consent toast, primary buttons, compact header bar (at 90% alpha, `{colors.nav-glass-dark}`).
- **Reel Canvas** (`{colors.reel-canvas}`, #1d1b18): warm near-black behind the showreel video before frames load.
- **Footer Mark** (`{colors.footer-mark}`, #2c2925): the giant "Keffi" wordmark at the foot of the footer, barely lighter than ink so it reads as embossed.

### Text
- **Ink** (`{colors.ink}`): every headline and body paragraph on light surfaces.
- **Mute** (`{colors.mute}`, ink at 55%, #1112138c): eyebrows, stat captions, testimonial roles, journal meta, process step body text.
- **Mute Strong** (`{colors.mute-strong}`, ink at 70%): the "START A PROJECT" eyebrow on the lime CTA band, where 55% loses too much contrast.
- **Mute on Dark** (`{colors.mute-on-dark}`, cream at 60%): footer labels, legal links, footer status line.

### Hairlines & Borders
- **Line** (`{colors.line}`, ink at 12%): the default ring on `button-line`, tag chips, the header nav pill, and the top border of journal rows. Hover on a journal row darkens it to full ink.
- **Line Strong** (`{colors.line-strong}`, ink at 20%): the hover indicator pill that slides behind header nav links.
- **Line on Dark** (`{colors.line-on-dark}`, cream at 16%): rings on dark pills, footer column dividers, the compact header bar ring.
- **Currentcolor rings**: illustrations and the drawing figure use `color-mix(in srgb, currentColor N%, var(--svc-bg))`, so the same component works on lime, bone, violet and white panels.

### Brand Gradient
Two gradient tokens exist in CSS but are not used on the homepage: `--f-meadow` (layered radial washes of #fffbe6, #a9e6d3 and #cbe979 on #f3f6ea) and `--f-pine` (radial #1f7a4c over a linear #032a1a → #01170e). They read as case-study backdrops. The only gradient on the homepage is functional: `linear-gradient(transparent, rgba(0,0,0,.45))` behind the showreel controls.

## Typography

### Font Family
- **Display**: `Inter Display` (self-hosted woff2: Light, Regular, Medium), stack `"Inter Display", "Inter", system-ui, sans-serif`. Used for every headline, statement paragraph, quote, stat number, card name and footer nav.
- **Body / UI**: `Inter` (variable, self-hosted, weights 100–900), stack `"Inter", system-ui, sans-serif`. Used for body, buttons, nav, labels and captions.
- **OpenType features**: every display style sets `font-feature-settings: "cv05" 1, "cv12" 1, "cv13" 1` (Inter alternates; cv05 is the lowercase l with tail). Stat numbers add `font-variant-numeric: tabular-nums`. Body text has `-webkit-font-smoothing: antialiased`.

### Hierarchy

Measured at 1440px wide. Display sizes are `clamp()` on viewport width, so px values scale.

| Token | Size (1440px) | Weight | Line Height | Letter Spacing | Use |
|---|---|---|---|---|---|
| `{typography.display-xxl}` | 129.6px (9vw) | 500 | 0.90 | -0.055em | "Bring us the hard decision." CTA band |
| `{typography.hero-display}` | 90.72px (6.3vw) | 500 | 0.94 | -0.05em | Three-line hero headline |
| `{typography.display-xl}` | 86.4px (6vw) | 500 | 1.00 | -0.05em | "Our services"; also 80.64px "Trusted by" (5.6vw, lh 0.95) |
| `{typography.display-lg}` | 74.88px (5.2vw) | 500 | 0.95 | -0.05em | Service panel titles (Brand, Product…); process title 70.56px |
| `{typography.display-md}` | 66.24px (4.6vw) | 500 | 0.98 | -0.045em | Section heads ("Selected work", "Latest notes") |
| `{typography.stat-number}` | 66.24px (4.6vw) | 500 | 0.90 | -0.055em | Count-up stats, tabular figures |
| `{typography.statement}` | 48.96px | 400 | 1.04 | -0.03em | About paragraph, masked line reveal |
| `{typography.footer-nav}` | 46.08px | 500 | 1.05 | -0.04em | Footer link list with ↗ |
| `{typography.title-lg}` | 31.68px | 500 | 1.05 | -0.035em | Work card names |
| `{typography.title-md}` | 25.2px | 500 | 1.18 | -0.03em | Journal titles, process step names |
| `{typography.tagline}` | 24.48px | 400 | 1.20 | -0.02em | Service one-liner under the panel title |
| `{typography.quote}` | 23.04px | 400 | 1.22 | -0.02em | Testimonial quote |
| `{typography.lead}` | 18px | 400 | 1.45 | 0 | Process step body (in `{colors.mute}`) |
| `{typography.body-lg}` | 16px | 400 | 1.50 | 0 | Service panel body (at 85% opacity, max 38ch) |
| `{typography.body}` | 15px | 400 | 1.55 | 0 | Default body, card meta |
| `{typography.button}` | 14px | 500 | 1.55 | 0 | All pill buttons |
| `{typography.button-large}` | 16px | 500 | 1.55 | 0 | CTA band button |
| `{typography.caption}` | 14px | 400 | 1.50 | 0 | Stat captions, spec values, consent text |
| `{typography.nav-link}` | 13px | 400 | 1.55 | 0 | Header nav, eyebrow, testimonial role, footer pills |
| `{typography.label}` | 12px | 400 | 1.55 | +0.08em, uppercase | Section eyebrows ("HOW WE WORK"), journal meta, work tags (tags are not uppercase) |
| `{typography.micro-label}` | 11px | 400 | 1.55 | +0.08em, uppercase | Spec keys (SCOPE, TIMELINE), drawing captions |
| `{typography.legal}` | 11px | 400 | 1.55 | +0.12em, uppercase | Footer legal links, "BACK TO TOP ↑" |

### Principles
- **Weight 500 is the headline weight.** Every display style is 500; 400 is reserved for long display text (statement, tagline, quote). 600 appears once in CSS (bold inside article lists). Weight 700 is not used.
- **Tracking tightens as size grows.** -0.02em at ~24px, -0.03em at ~25–49px, -0.035em at ~32px, -0.045 to -0.05em at 66–90px, -0.055em on stats and the CTA band, -0.06em on the 30vw footer wordmark.
- **Display line-height drops below 1.** 0.90–0.98 for the big sizes, so stacked three-line headlines read as one block. Each line sits in an overflow-hidden mask (`.ln`, padding .2em/.24em with matching negative margins) so the descenders survive the reveal animation.
- **Body is 15px, not 16px.** The 16px and 18px sizes appear only in the service panels and process steps.
- **Uppercase is tiny and tracked.** Uppercase only appears at 11–12px with +0.08 to +0.12em tracking.
- **Muted text is alpha, not gray.** Secondary text is ink at 55% (or cream at 60% on dark), so it inherits the surface's warmth.

### Note on Font Substitutes
Inter and Inter Display are open source (rsms.me/inter, Google Fonts "Inter" variable includes an optical-size axis that approximates Inter Display at large sizes). If only Inter is available, keep weight 500 for display and enable `font-optical-sizing: auto`; tracking values can stay as documented. Turn on `"cv05", "cv12", "cv13"` to match the site's letterforms.

## Layout

### Spacing System
- **Page gutter:** `{spacing.page-pad}` = `clamp(16px, 2.6vw, 40px)` → 37.44px at 1440, 26.6px at 1024, 16px at 375.
- **Section padding is viewport-height based:** 126px top at 900px tall (14vh) for Work, Services, Testimonials and Journal; About 144px/108px (16vh/12vh); CTA band 162px (18vh); footer 108px top (12vh).
- **Grid gap:** 20px (`{spacing.lg}`) for the 12-column work grid, the stats row, and journal rows.
- **Component padding:** pills 13×20 (standard), 18×28 (big), 11×16 (consent), 7×14 (nav link), 9×15 (footer pill), 5×11 (tag chip); service panel 37.44px (= page pad); testimonial card 26px; consent toast 20px.
- **Small steps:** 4px (nav pill inner padding), 8px, 10px (card image to meta), 12px (icon gaps), 16px (marquee row gap).

### Grid & Container
- **12-column grid** across the full width minus gutters (1365px wide at 1440; each column ~95px with 20px gaps).
- **Selected Work**: alternating pairs, large card spanning 7 columns (16:11 image) next to a small card spanning 5 (4:5 image), mirrored on the next row.
- **Stats**: 4 equal columns in a 1019px block.
- **Service panels**: max-width 1160px, internal 2-column grid `5fr / 7fr` (text left, drawing right) with a 51.84px column gap.
- **Journal rows**: 12-column grid; thumbnail spans columns 1–2 (width clamp(96px, 8.4vw, 150px)), body spans 4–8.
- **Footer**: 3 equal columns above a full-width wordmark.

### Whitespace Philosophy
Big type, few elements per viewport. The hero is a headline, one pill CTA and a note; the About section is one statement paragraph and two small spec pairs. Density only rises in the footer columns and journal list. Space is measured in vh so every section keeps the same proportion to the screen.

## Elevation & Depth

| Level | Treatment | Use |
|---|---|---|
| Flat | No shadow, no border | Sections, service panels, work card images, testimonial cards |
| Hairline ring | `inset 0 0 0 1px {colors.line}` (ink 12%) or `{colors.line-on-dark}` (cream 16%) | Line buttons, chips, header nav pill, footer pills |
| Glass | `{colors.nav-glass}` (cream 72%) on light; `{colors.nav-glass-dark}` (ink 90%) + `backdrop-filter: blur(14px)` when compact | Header nav pill and compact header bar |
| Float | `inset ring + 0 12px 32px -18px rgba(0,0,0,.5)` | Compact header bar only |
| Toast | `0 18px 50px rgba(17,18,19,.25)` | Consent toast |
| Mockup | `0 0 0 1px rgba(25,25,25,.1), 0 Ncqw Mcqw -Kcqw rgba(25,25,25,.3)` | Illustrated UI mockups inside the process section (content, not chrome) |

**Shadow philosophy.** UI chrome is flat. The only real drop shadows sit under the floating header and the consent toast, the two elements that hover over content. Depth elsewhere comes from color-block changes and from the sticky service panels physically stacking over each other while scrolling.

### Decorative Depth
- **Isometric hairline drawings** (swatch fan, exploded phone, page in drawers, gear train) in each service panel, built with currentColor-mixed strokes and labelled "MOVE OVER THE DRAWING": they react to the pointer.
- **Sticky stacking panels**: each service panel is `position: sticky` at `top: 12vh` with an 18px step, so the next panel slides over the last one like a card deck.
- **Footer wordmark** at 30vw in `{colors.footer-mark}` on ink, cropped at the bottom edge (`margin-bottom: -.15em`).

## Shapes

### Border Radius Scale

| Token | Value | Use |
|---|---|---|
| `{rounded.none}` | 0px | Full-bleed sections, the CTA band |
| `{rounded.xs}` | 3px | Tiny swatches inside illustrations |
| `{rounded.sm}` | 10px | Journal thumbnails |
| `{rounded.md}` | 16px | Consent toast; feature frames on mobile journal pages |
| `{rounded.lg}` | 18px | Work card images, drawing figure, portrait showreel, focus ring on cards |
| `{rounded.xl}` | 22px | Testimonial cards, landscape showreel |
| `{rounded.xxl}` | 26px | Service panels (22px at ≤860px) |
| `{rounded.pill}` | 999px | Every button, nav link, chip, header bar |
| `{rounded.full}` | 50% | Avatars, intro-call faces, cursor, bullet dots |

### Photography Geometry
- Work cards: large 16:11, small 4:5, on a bone placeholder at 18px radius, `object-fit: cover`.
- Journal thumbnails: 4:5 at 10px radius, grayscale by default, full color on hover (always color on touch devices).
- Showreel: 16:9 at 22px radius on landscape; on portrait screens it switches to a 9:16 phone-shaped frame at 18px radius (`width: min(80vw, 32.625vh)`), at 375px it becomes full-bleed during the pin.
- Intro-call faces: 32px circles overlapping by -10px with a 2px ink ring.

## Components

### Top Navigation

**`header-nav-pill`**: centered pill on the hero. Background `{colors.nav-glass}` (cream 72%), inset ring `{colors.line}`, 4px inner padding, 42px tall. Links in `{typography.nav-link}` (13px) at 7×14 padding. A sliding indicator pill (`{colors.line-strong}` ring, ink 4% fill) follows the hovered link. Brand wordmark left, `{component.header-cta}` right.

**`header-compact-bar`**: after scrolling, the header collapses into one dark floating pill (`.hdr.is-compact`) holding logo, nav and CTA: `{colors.nav-glass-dark}` (ink 90%), `backdrop-filter: blur(14px)`, ring `{colors.line-on-dark}` plus `0 12px 32px -18px rgba(0,0,0,.5)`, padding 4/4/4/16, 40px tall. Text flips to cream, the CTA flips to a cream pill with ink text. Transition 0.5s on background and shadow.

**`header-cta`**: "Book a call", ink pill, 13px/500, 11×18, 42px tall, magnetic.

### Buttons

**`button-ink`**: primary. Ink fill, cream text, `{typography.button}` (14/500), 13×20, 48px tall, pill. Label followed by an `→` glyph that nudges `translate(4px)` on hover over 0.5s.

**`button-ink-big`**: CTA band variant, 16px/500, 18×28, 61px tall, magnetic.

**`button-light`**: white fill, ink text; used on the violet panel where ink would be heavy.

**`button-line`**: ghost. Transparent with `inset 0 0 0 1px {colors.line}`; on hover fills ink with cream text (`{component.button-line-active}`). Used for "All projects (24) →" and "All entries →".

**`intro-call-pill`**: hero CTA. Ink pill with two overlapping 32px face avatars on the left, then "Book an intro call →"; padding 7/20/7/7, 46px tall, 12px gap, magnetic. A 12px muted note sits under it.

**`pill-link-on-dark`**: footer contact and social links; transparent, cream text, cream-16% ring, 13px, 9×15.

**`overlay-chip`**: "Showreel" and "Play with sound" chips over video; white 16% fill, white text, 6×12; the play chip brightens to white 30% on hover.

**`tag-chip`**: discipline tags on work cards (Product, Systems, 2026); 12px, 5×11, ink-12% ring.

### Cards & Containers

**`work-card-large` / `work-card-small`**: image slab (bone, 18px radius, 16:11 or 4:5) → 10px gap → meta row: name in `{typography.title-lg}` with index "(01)" at right, one-line description, tag chips. Image scales to 1.04 over 1.2s on hover. Large cards "ride" (parallax offset) on desktop.

**`service-panel-*`**: four sticky stacked panels, 1160px max, 26px radius, 37.44px padding, ~660px tall. Order and fills: Brand on lime, Product on bone, Web on violet (white text, `button-light`), Systems on white. Left column: title `{typography.display-lg}`, tagline, body (16px, 85% opacity, max 38ch), `{component.spec-list}`, CTA. Right column: `{component.drawing-figure}`.

**`drawing-figure`**: 18px radius frame with a currentColor 18% inset ring, 14×16 padding. Top caption row in `{typography.micro-label}` ("SWATCH FAN" … "(01)"), centered isometric line drawing (5:4 stage), bottom hint "• MOVE OVER THE DRAWING".

**`spec-list`**: definition list with a 1px solid currentColor top rule; keys in `{typography.micro-label}`, values in 14px.

**`stat-block`**: number in `{typography.stat-number}` (counts up from 0 on scroll), caption 14px in `{colors.mute}`. Four across.

**`testimonial-card-*`**: 374×250, 22px radius, 26px padding. Five ★ in violet (15px, 2px tracking), quote in `{typography.quote}`, footer row with a 40px `{component.avatar-monogram}`, role and company in 13px mute. Fills rotate cream → ink → lime → violet. Cards run in two horizontal marquee rows (16px gaps) that drift in opposite directions.

**`avatar-monogram`**: 40px circle with two-letter initials (12px/500). Its fill inverts the card: ink on cream cards, lime on ink cards, white with violet text on violet cards.

**`journal-row`**: full-width row with a 1px `{colors.line}` top border, 30px vertical padding. Grayscale 4:5 thumbnail, meta line ("14 OCT 2026 / PROCESS" in `{typography.label}` mute), title `{typography.title-md}`, "3 min read →", summary. Hover: border turns ink, image goes to color and scales 1.05, other rows fade to 60% opacity.

**`cta-band`**: full-bleed lime section, 18vh padding, eyebrow "START A PROJECT" in mute-strong, two-line `{typography.display-xxl}` headline, one paragraph, `{component.button-ink-big}` and a plain email link.

**`consent-toast`**: fixed bottom-left, 400px wide, ink, 16px radius, 20px padding, toast shadow. Two equal pills: Decline (`pill-link-on-dark` style) and Accept (cream, turns lime on hover). Enters with `consent-in` (fade + translateY 16px).

**`showreel`**: in the hero, a 22px-radius video frame (893×502 at rest) on `{colors.reel-canvas}` that grows to full-bleed 1600×900 as the 300vh pinned hero scrolls. Controls bar on a bottom gradient.

### Inputs & Forms

No form inputs on the homepage. Contact is "Book an intro call" (external scheduling) and a mailto link. Input styling is undocumented.

### Footer

**`footer`**: ink background, cream text, 108px top padding. Top: "KEFFI STUDIO" label, a 28.8px Inter Display lede, an availability status line (14px, cream 60%). Nav: six links in `{typography.footer-nav}` (46px) each with ↗, 10px vertical padding. Three columns separated by cream-16% rules, headed by 26px display words ("Write.", …), holding `{component.pill-link-on-dark}` items. Legal row in `{typography.legal}`. Closes with `{component.footer-wordmark}`: "Keffi" at 30vw, line-height 0.8, -0.06em, #2c2925, cropped at the bottom.

## Do's and Don'ts

### Do
- Keep the base cream (#f5f5f2) and ink (#111213); use white, bone and mist only to separate neighbouring sections.
- Use lime and violet as whole-surface fills (panels, cards, the CTA band). Put ink text on lime, white or cream text on violet.
- Set every headline in Inter Display 500 with the cv05/cv12/cv13 alternates, tracking -0.045 to -0.055em, line-height under 1.
- Make every pressable thing a 999px pill; make every content container an 18, 22 or 26px slab.
- Draw borders as `inset 0 0 0 1px` rings in translucent ink or cream.
- Write muted text as ink at 55% alpha, not a separate gray hex.
- Use the single ease `cubic-bezier(.25, 1, .3, 1)` for movement: 0.5s for UI nudges, 1.2s for image scale.
- Add a trailing `→` to action pills and nudge it 4px on hover.

### Don't
- Don't use lime or violet for body text, links or icons; violet is allowed only on stars and step numbers.
- Don't use pure white text on ink; the site uses cream (#f5f5f2).
- Don't use weight 600 or 700 for headlines.
- Don't add drop shadows to cards or buttons. Shadows belong to floating chrome (compact header, toast).
- Don't use square or slightly rounded buttons; there is no 4–8px button radius in the system.
- Don't set uppercase text larger than 12px or without positive tracking.
- Don't put gradients behind content; the only homepage gradient is the video-control scrim.

## Responsive Behavior

### Breakpoints

| Name | Width | Key Changes |
|---|---|---|
| Phone | ≤ 560px | Video player hides its timecode; player padding tightens |
| Tablet / phone | ≤ 860px | Header nav hidden (logo + "Book a call" only, no hamburger); all 12-col layouts collapse to 1 column; hero title 11.5vw; hero pin shortens to 300vh; service panel radius 22px, sticky top 76px, step 12px; journal row becomes 96px thumb + text |
| Short tablet | ≤ 860px and ≤ 760px tall | Service panel body copy hidden |
| Portrait | `orientation: portrait` | Showreel becomes a 9:16 phone frame at 18px radius |
| Desktop | > 860px | Full 12-col grid, centered nav pill, custom cursor (hover devices only) |

Only two width breakpoints exist (860px and 560px). Everything else scales fluidly through `clamp()` and vw/vh units.

### Measured sizes

| Element | 375px | 768px | 1440px |
|---|---|---|---|
| Hero title | 43.1px | 88.3px | 90.7px |
| Section h2 | 40px | 40px | 66.2px |
| "Our services" | 48px | 48px | 86.4px |
| Service panel title | 41.3px | 72px | 74.9px |
| CTA band title | 60px | 69.1px | 129.6px |
| Stat number | 48px | 48px | 66.2px |
| About statement | 30px | 30px | 49px |
| Journal title | 20px | 20px | 25.2px |
| Footer nav link | 30px | n/m | 46.1px |
| Page gutter | 16px | 20px | 37.44px |

### Touch Targets
- Standard pill buttons are 47–48px tall; the big CTA 61px; header CTA 42px; nav links 34px (desktop only).
- Footer pills are 38px tall, under the 44px guideline.
- Testimonial avatars (40px) are not interactive.

### Collapsing Strategy
- **Header**: nav pill disappears at ≤860px; the compact bar spans the full width with logo left and CTA right.
- **Work grid**: 7/5 pairs → single column with 7vh row gaps.
- **Stats**: 4 columns → 2 columns at 768 and 375.
- **Service panels**: 5fr/7fr → stacked text over drawing, still sticky-stacked.
- **Journal**: 12-col row → 96px thumb + text column, summary clamped to 3 lines.
- **Footer**: 3 columns → 1 column.

### Image Behavior
- Images use `object-fit: cover` inside fixed-ratio slabs.
- On touch devices (`hover: none`) journal thumbnails show in color and the custom cursor is removed.
- `prefers-reduced-motion: reduce` disables the consent entrance animation (other scroll effects were not checked for a reduced-motion path).

## Iteration Guide

1. Work on one component at a time and reference its YAML key (`{component.service-panel-lime}`, `{component.journal-row}`).
2. Variants (`-ink`, `-lime`, `-violet`, `-active`, `-big`) are separate entries in `components:`.
3. Use `{token.refs}`; never inline hex.
4. Document default and active/hover-fill states only when they change color (`button-line` → ink fill).
5. Display = Inter Display 500, negative tracking, line-height < 1. Body = Inter 400, 15/1.55. Keep that boundary.
6. When a section needs emphasis, change the surface (cream → lime slab) before adding chrome.
7. New motion uses `cubic-bezier(.25, 1, .3, 1)`.

## Known Gaps

- Form inputs, validation and error states do not exist on the homepage.
- Hover states on nav links, the magnetic button strength, the cursor's label behavior and the marquee speed are JS-driven; exact values were not measured.
- The isometric drawings' pointer interaction and the hero reel scale curve were observed but not quantified.
- Case-study and journal article pages were not analyzed; tokens like `--f-meadow`, `--f-pine` and `--f-lime` belong to them and are listed for completeness only.
- Keyboard focus styles were found only for the showreel (2px lime outline, 4px offset) and card/journal titles (2px ink outline); buttons and nav pills have no custom focus ring in the CSS, so they fall back to the browser default.
- The footer nav size at 768px was not recorded.
- The illustrated process-section mockups (sticky note #fdef75, swatches #120d09, #48230f, #efe6da, #d9822b) are illustration content, not system tokens.
- Whether `prefers-reduced-motion` disables Lenis, the pinned hero or the sticky stack was not verified.
