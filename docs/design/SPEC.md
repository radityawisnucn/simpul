# TKT-00 Spec: Simpul Design System

Status: draft for owner review (2026-12-03). Tracker: none yet (no repository remote); this file stands in for the issue until GitHub Issues exist in TKT-01. Label: `ready-for-agent`.

Parent spec: `docs/spec/` (v1.0 frozen). This spec covers only the design system deliverable. Vocabulary follows the glossary (`docs/spec/03-domain-glossary.md`): Account = Rekening, Envelope = Amplop, Free Funds = Dana Bebas, Cell, Journal, Recurring item, Member card.

## Problem Statement

The owner is about to build 36 screens in Flutter with AI help, alone, at 20 hours a week, with no visual reference. Without a fixed set of colors, type sizes, spacing, components and screen patterns decided up front, every ticket would re-decide what a button, an amount or an overspent state looks like. The result would be an inconsistent app that looks AI-generated, feels unlike iOS on the iPhones most beta users carry, and breaks in dark mode, large text or the PWA. Visitors judge the product in seconds, so the first impression has to be calm, trustworthy and clearly not an official bank app.

## Solution

A small, documented design system in `docs/design/` that every UI ticket uses as-is:

- One machine-readable token file (color, typography, spacing, radius, elevation, motion, light and dark) that later generates the Flutter theme, so the docs and the code cannot drift.
- A human-readable design guide explaining the visual direction, the token roles, money and number display, states (overspent, warning, stale rate, offline), accessibility rules, and institution monograms.
- A component catalogue covering the components listed in spec 12.3, each with anatomy, variants, states, semantics identifier pattern and do and don't notes.
- Static mockups of the key screens (Home, Add transaction, Envelopes, Envelope detail, Accounts, Transfer review, Allocate income, Wealth, Card detail, one onboarding step) in light and dark, at phone width and in the centered 430 px frame used on wide screens.

The owner is guided through it step by step: visual direction first, then tokens, then components, then mockups, approving each step before the next.

## User Stories

1. As the owner, I want one agreed visual direction written down, so that I stop re-deciding style per screen.
2. As the owner, I want the direction chosen without needing an external website reference, so that I can start now.
3. As the owner, I want a short brand description (personality, tone, what Simpul is not), so that UI and copy stay consistent.
4. As the owner, I want a color palette with semantic roles (background, surface, text, primary, inflow, outflow, overspent, warning, success, info, separators), so that components refer to roles, not hex codes.
5. As the owner, I want every color role defined for light and dark mode, so that dark mode is not an afterthought.
6. As a user with low vision, I want text and essential icons to meet WCAG AA contrast in both themes, so that I can read my balances.
7. As a color-blind user, I want inflow, outflow and overspent shown with signs, icons or labels besides color, so that I never rely on color alone.
8. As the owner, I want a type scale mapped to iOS text styles (large title, title, headline, body, callout, subheadline, footnote, caption), so that the app feels native on iPhone.
9. As a user, I want large balances to use tabular numerals, so that amounts line up in lists.
10. As a user who enlarges system text to 200%, I want amounts to wrap instead of being cut, so that I can always read the full number.
11. As the owner, I want a spacing scale and layout grid (gutters, list insets, section spacing), so that screens share the same rhythm.
12. As the owner, I want corner radius and elevation tokens, so that cards, sheets and buttons look like one family.
13. As the owner, I want motion tokens (durations, curves) and rules for when to animate, so that motion is purposeful and respects reduced-motion settings.
14. As the owner, I want haptic rules (success, warning, error, selection), so that feedback feels native on Android and on iPhone builds.
15. As a user, I want amounts displayed the same way everywhere (currency prefix, separators by locale, no IDR decimals, sign handling), so that I trust the numbers.
16. As a user, I want a clear visual for an overspent cell or envelope, so that I notice it without panic.
17. As a user, I want a clear visual for a soft-limit warning, distinct from an error, so that I know I can still save.
18. As a user, I want a clear visual for a blocked action (account balance too low), so that I know why Save is disabled.
19. As a user, I want a caption style for "rate as of <date>" and stale rates, so that I know net worth is an estimate.
20. As a user, I want an offline banner and a server-unreachable state that look calm, so that I am not alarmed.
21. As the owner, I want institution monograms (colored circle with initials) with rules for color and text contrast, so that banks are recognisable without official logos.
22. As the owner, I want envelope icon and color choices limited to a curated set, so that user-picked colors never clash or fail contrast.
23. As the owner, I want each component from spec 12.3 documented with anatomy, variants and states, so that AI-generated widgets match the catalogue.
24. As the owner, I want each component to state its semantics identifier pattern, so that QA automation can find it later.
25. As the owner, I want a custom numeric keypad design for amount entry, so that recording an expense is fast with one thumb.
26. As the owner, I want picker sheets (account, envelope) designed with balances visible, so that users choose with context.
27. As the owner, I want a review bottom sheet pattern for transfers and FX, so that confirmation is consistent.
28. As the owner, I want a result screen pattern for success and failure, so that outcomes are clear.
29. As the owner, I want progress patterns for limits (bar) and savings targets (ring), so that budget state is readable at a glance.
30. As the owner, I want chart styling (cashflow, by envelope, donut, calendar heat) aligned with the palette, so that charts look part of the app.
31. As the owner, I want empty, loading (skeleton), error and offline states designed once, so that every data screen reuses them.
32. As the owner, I want the bottom tab bar, large-title navigation and grouped inset lists specified, so that navigation feels like iOS.
33. As the owner, I want the wide-screen rule (centered 430 px frame) shown in a mockup, so that visitors on laptops see a deliberate layout.
34. As the owner, I want the "not a bank" notice designed, so that it is visible but not ugly.
35. As the owner, I want mockups of the key screens in light and dark, so that I can judge the system before coding.
36. As the owner, I want the mockups to use realistic Indonesian data (Jago, BCA, GoPay, rupiah amounts), so that I can spot layout problems with long names and large numbers.
37. As the owner, I want an app icon and name lockup direction, so that the APK, PWA and marketing site share an identity.
38. As the owner, I want the token file validated automatically for contrast, so that a bad color edit is caught.
39. As a future maintainer, I want the token file to be the only source of colors and sizes, so that changing a token updates both docs and app.
40. As the owner, I want the design guide to say which antislop rules apply, so that generic AI-looking UI is avoided.

## Implementation Decisions

- **Deliverables** live in `docs/design/`: a token file (single source of truth), a design guide, a component catalogue, mockups (static images or HTML renders) and this spec.
- **Token format:** one JSON file with three layers: primitive values (raw palette, raw sizes), semantic roles (for example `color.text.primary`, `color.money.outflow`, `color.state.overspent`) with light and dark values, and component tokens only where a component needs an exception. Components and screens reference semantic roles only.
- **Generation seam:** in TKT-01 a small generator turns the token file into a Dart theme layer (colors, text styles, spacing constants, radii, durations) consumed through the app's theme. No color or size literal appears in feature code.
- **Visual direction:** iOS-first following Apple Human Interface Guidelines (large titles, grouped inset lists, bottom sheets, system font), calm money UI, one primary number per card, color as reinforcement only, no official bank logos. The specific brand personality and accent color are chosen with the owner in step 1.
- **Typography (decided 2026-12-03, step 1 Q3):** Plus Jakarta Sans (Tokotype, Open Font License) bundled with the app for all text and numerals, because Flutter web renders with bundled fonts and cannot use San Francisco on iPhone PWAs; the same font then looks identical on Android and iOS. Tabular numerals for amounts; sizes mapped to iOS text styles (Large Title to Caption) and scaling with the system text size. Adds about 100 KB to the web build.
- **Brand personality (step 1 Q2):** calm, honest, friendly (tenang, jujur, akrab). Calm: overspent is never shown like an alarm. Honest: rates carry dates, estimates are called estimates. Friendly: "kamu" and everyday words like Dana Bebas. Not a bank, not a trading app, no noisy gamification.
- **Themes (step 1 Q4):** light and dark designed together from the start; default follows the device setting, overridable in Settings.
- **Test seams (step 1 Q0):** confirmed as written under Testing Decisions.
- **Money display rules** follow BR-44 (id and en locale formats, IDR without decimals); the design guide shows each case including negative, zero, very large (12 digits) and USD.
- **Semantic states:** overspent, soft-limit warning, blocked, stale rate, offline, server unreachable, success; each has a color role plus a non-color signal (icon, sign or label).
- **Institution monograms:** generated from catalog name and color; text color chosen automatically for contrast; never official logos (D-27).
- **Accessibility:** WCAG AA contrast for all text and essential icons in both themes; touch targets at least 44 points; reduced-motion respected; screen-reader labels for amounts read as words.
- **Components:** the list in spec 12.3 (MoneyText, AmountNumpad, InstitutionMonogram, AccountPickerSheet, EnvelopePickerSheet, ProgressBar, TargetRing, OverspentBadge, CurrencyToggle, StaleRateCaption, ReviewSheet, ResultView, EmptyState, ErrorState, OfflineBanner, SkeletonList, StreakBadge, CalendarMonthGrid, DonutChart, CashflowChart, CodeView, PinPad) plus navigation shells (tab bar, large-title bar, grouped list, section header, primary and secondary buttons, text field, segmented control, chips).
- **Semantics identifiers:** each component documents its identifier pattern following `screen.element.kind` (spec 12.6).
- **Skills used:** `ui-ux-pro-max` for palette, type pairing and UX rules; `antislop`, `antislop-ui`, `antislop-layoutmobile`, `antislop-human` for anti-generic and accessibility checks; `antislop-pixel` only if a web reference is supplied later.
- **Process:** four owner-approved steps (direction → tokens → components → mockups); each step's output is committed to `docs/design/` before the next starts.

## Testing Decisions

- A good test checks external behaviour: given the token file, every text-on-background pair used by a semantic role meets its contrast target; it does not test how the file is structured internally.
- **Seam 1 (TKT-00):** a contrast check run against the token file, covering every declared foreground/background role pair in light and dark, failing on any pair below WCAG AA (4.5:1 normal text, 3:1 large text and essential icons).
- **Seam 2 (TKT-01 onward, recorded here so the design is testable later):** Flutter golden tests of the component catalogue rendered from the generated theme in light, dark and 200% text scale. This is the only UI seam; feature screens reuse the same components.
- Prior art: none in the repository yet (greenfield). The contrast checker bundled with `antislop-human` is the reference tool for seam 1.

## Out of Scope

- Writing Flutter code (theme generator and widgets start in TKT-01 and later tickets).
- The marketing site's visual design (separate spec after M6), beyond sharing the identity direction.
- Final illustrations for empty states and onboarding slides (placeholders with style rules only).
- A final production app icon export set (direction and one master only).
- Desktop-specific layouts (backlog).
- Cloning any specific existing app's look.

## Further Notes

- No web reference exists yet. If the owner later supplies one, `antislop-pixel` can extract a measured `design.md` from it, which is then reconciled with the token file instead of replacing it.
- Effort budget for TKT-00 is about 30 hours (milestone M0, due 2026-12-15).
