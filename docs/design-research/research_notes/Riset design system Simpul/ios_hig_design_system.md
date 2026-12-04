# iOS HIG and design-system best practices for Simpul (personal finance, Flutter), as of December 2026

Method note: Apple HIG pages render client-side, so the HIG text below was read from Apple's own DocC JSON behind each page (`developer.apple.com/tutorials/data/design/human-interface-guidelines/<page>.json`), which holds the same text and change logs as the public page. Citations link to the public page. Dates in brackets are the latest entry in each page's change log, read on 2026-12-04.

## Q1. What do Apple's Human Interface Guidelines (Liquid Glass era: iOS 26, and iOS 27 refinements) say about navigation, layout, type, color, materials, touch targets, lists, charts, haptics, motion, symbols and accessibility?

### Takeaway
The HIG now splits the UI into two layers. Content goes on solid or standard-material surfaces. Navigation and controls (tab bar, toolbars, sheets) float above it on Liquid Glass, which is monochrome by default, with color reserved for the primary action. The hard numbers have not changed: Body 17pt (minimum 11pt), Dynamic Type from xSmall to AX5 (Body 14pt to 53pt), 44×44pt default hit targets (28×28pt minimum), WCAG AA contrast (4.5:1 up to 17pt, 3:1 at 18pt or bold), and color never as the only signal. iOS 27 (WWDC June 2026) refined Liquid Glass with a user transparency slider and better legibility, without changing the model.

### Cited Findings

**Versions and dates**
- Typography page last changed **16 Dec 2025** ("Added emphasized weights to the Dynamic Type style specifications"); Dynamic Type guidance expanded 7 Mar 2025. — [HIG Typography](https://developer.apple.com/design/human-interface-guidelines/typography)
- Materials page: Liquid Glass guidance added **9 Jun 2025**, updated **9 Sep 2025**. — [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- Color page: system color values updated and Liquid Glass guidance added 9 Jun 2025, updated **16 Dec 2025**. — [HIG Color](https://developer.apple.com/design/human-interface-guidelines/color)
- Layout page: "Updated guidance to reflect current best practices" **9 Sep 2026**; iPhone 17 / iPhone Air specs added 9 Sep 2025. — [HIG Layout](https://developer.apple.com/design/human-interface-guidelines/layout)
- Tab bars: "Updated terminology and art" **8 Jun 2026**; Liquid Glass guidance 28 Jul 2025 and 16 Dec 2025. — [HIG Tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars)
- Sheets: "Updated guidance for button placement" **24 Mar 2026**. — [HIG Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets)
- Accessibility: last change 9 Jun 2025 (Assistive Access, Switch Control, Accessibility Nutrition Labels); VoiceOver guidance moved to its own page on 7 Mar 2025. — [HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility)
- Charting data page unchanged since 23 Sep 2022; Playing haptics since 7 May 2024; Dark Mode since 6 Aug 2024; Motion got Liquid Glass guidance 9 Sep 2025. — [HIG Charting data](https://developer.apple.com/design/human-interface-guidelines/charting-data), [HIG Playing haptics](https://developer.apple.com/design/human-interface-guidelines/playing-haptics), [HIG Dark Mode](https://developer.apple.com/design/human-interface-guidelines/dark-mode), [HIG Motion](https://developer.apple.com/design/human-interface-guidelines/motion)

**iOS 27 (WWDC26, June 2026). Secondary sources only; I found no HIG changelog entry that names iOS 27.**
- iOS 27 adds a Settings slider that runs Liquid Glass from "ultra clear to fully tinted", diffuses busy content behind glass better, adds a darkened edge and brighter specular highlights, applies a uniform toolbar treatment when content scrolls under floating bars, and adapts glass to Reduce Transparency and Increase Contrast. Apps already on Liquid Glass get most of this without recompiling. — [MacRumors, 10 Jun 2026](https://www.macrumors.com/2026/06/10/how-liquid-glass-is-changing-in-ios-27/)
- Bloomberg-sourced reports said iOS 27 would partly reverse the iOS 26 tab bar change that split search into its own button. MacRumors' post-keynote roundup does not mention a tab bar change, so this is unconfirmed. — [9to5Mac, 12 May 2026](https://9to5mac.com/2026/05/12/ios-27-to-make-key-design-changes-to-streamline-liquid-glass-report/); [MacRumors](https://www.macrumors.com/2026/06/10/how-liquid-glass-is-changing-in-ios-27/)

**Materials and Liquid Glass**
- Liquid Glass "forms a distinct functional layer for controls and navigation elements — like tab bars and sidebars — that floats above the content layer." — [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- "Don't use Liquid Glass in the content layer." Use standard materials for app backgrounds. Sliders and toggles are the exception: they turn glassy only while being touched. Apply glass to custom controls "sparingly". — [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- Two variants. **Regular** blurs the background and adjusts its luminosity; use it for text-heavy components such as alerts, sidebars and popovers. **Clear** is highly translucent and only for components over media. If the content under clear glass is bright, add a **35% opacity dark dimming layer**. — [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- iOS keeps four standard materials (ultra-thin, thin, regular (default), thick) for the content layer, plus vibrancy levels for labels (label, secondary, tertiary, quaternary), fills (fill, secondary, tertiary) and one separator. Avoid quaternary labels on thin and ultra-thin materials because the contrast is too low. — [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- Liquid Glass has no color of its own. Toolbar and tab bar symbols and text are monochrome by default. "To emphasize primary actions, apply color to the background rather than to symbols or text", as prominent buttons like Done do with the accent color. "Refrain from adding color to the background of multiple controls." — [HIG Color](https://developer.apple.com/design/human-interface-guidelines/color)
- "Even if your app ships in a single appearance mode, provide both light and dark colors to support Liquid Glass adaptivity." — [HIG Color](https://developer.apple.com/design/human-interface-guidelines/color)
- Layout: "Instead of applying a solid or semi-opaque background color beneath controls, use a scroll edge effect"; extend full-screen backgrounds under tab bars and toolbars. — [HIG Layout](https://developer.apple.com/design/human-interface-guidelines/layout)

**Navigation (tab bar, toolbar or navigation bar, sheets, modality)**
- On iOS the tab bar "floats above content at the bottom of the screen" on Liquid Glass. It can minimize on scroll when an accessory is attached, and it can include a dedicated search tab at the trailing end. — [HIG Tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars)
- Tab bar rules: use it for navigation, not actions (actions go in a toolbar); keep it visible across sections, except under a modal; avoid the overflow "More" tab; never disable or hide tabs (if a section is empty, explain why); use single-word labels; prefer filled SF Symbols; reserve badges for critical information. — [HIG Tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars)
- Toolbars (the navigation bar on iOS): keep titles **under 15 characters**; don't use the app name as a title; use the standard Back and Close symbols, not text labels saying "Back" or "Close"; the primary action (Done) goes on the trailing edge; reduce custom toolbar backgrounds and tinted controls. — [HIG Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars)
- Sheets: Cancel goes on the leading edge, Done on the trailing edge. Always pair Done with Cancel or Back, and never show all three. Show one sheet at a time. Detents: **large** is full height, **medium** is about half. Include a grabber on resizable sheets (it also works with VoiceOver). Support swipe to dismiss, and when there are unsaved changes, confirm with an action sheet. Use full-screen modals for complex multistep flows. — [HIG Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets)
- Modality: present modally only for a clear benefit; keep modal tasks "simple, short, and streamlined"; avoid "an app within your app"; give every modal a title naming its task; confirm before closing if work would be lost. — [HIG Modality](https://developer.apple.com/design/human-interface-guidelines/modality)

**Layout and safe areas**
- Respect system safe areas, margins and layout guides. Lay out by size class (compact or regular), not by device or orientation. At large text sizes, stack horizontally adjacent views and let rows grow. — [HIG Layout](https://developer.apple.com/design/human-interface-guidelines/layout)
- Spacing between controls: about **12pt of padding** around bezeled elements and about **24pt** around elements without a bezel. — [HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility)

**Typography (SF Pro, Dynamic Type)**
- iOS default text size is **17pt**, minimum **11pt**. Avoid Ultralight, Thin and Light weights; prefer Regular, Medium, Semibold or Bold. — [HIG Typography](https://developer.apple.com/design/human-interface-guidelines/typography)
- iOS Dynamic Type at **Large (default)**, as size/leading in pt, with weight and the emphasized weight:
  - Large Title 34/41 Regular (Bold)
  - Title 1 28/34 Regular (Bold)
  - Title 2 22/28 Regular (Bold)
  - Title 3 20/25 Regular (Semibold)
  - Headline 17/22 **Semibold**
  - Body 17/22 Regular (Semibold)
  - Callout 16/21
  - Subhead 15/20
  - Footnote 13/18
  - Caption 1 12/16
  - Caption 2 11/13

  — [HIG Typography](https://developer.apple.com/design/human-interface-guidelines/typography)
- Range: at **xSmall**, Body is 14/19 and Large Title 31/38. At **xLarge**, Body is 19/24. At **AX5** (largest accessibility size), Body is **53/62**, Large Title 60/70 and Caption 2 40/48. — [HIG Typography](https://developer.apple.com/design/human-interface-guidelines/typography)
- System fonts adjust tracking at every size and use dynamic optical sizes. Don't embed SF in your app. SF Pro Rounded exists for a softer voice. — [HIG Typography](https://developer.apple.com/design/human-interface-guidelines/typography)
- Dynamic Type rules: the layout must adapt to every size; scale meaningful icons along with text; minimize truncation, aiming to show as much at AX sizes as at the largest standard size; switch to stacked layouts and fewer columns at large sizes; keep the hierarchy consistent. Not every word needs to scale (for example, tab titles). — [HIG Typography](https://developer.apple.com/design/human-interface-guidelines/typography)
- Let people enlarge text by **at least 200%**. — [HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility)

**Color and Dark Mode**
- Use semantic dynamic colors. iOS has two background sets, each with primary, secondary and tertiary levels: `systemBackground` for plain content and `systemGroupedBackground` for grouped lists. Foreground colors are label, secondaryLabel, tertiaryLabel, quaternaryLabel, placeholderText, separator, opaqueSeparator and link. Never repurpose them (for example, don't use separator as a text color). Don't hard-code system color values, because they change between releases. — [HIG Color](https://developer.apple.com/design/human-interface-guidelines/color)
- Every custom color needs four variants: light, dark, and an increased-contrast version of each. — [HIG Color](https://developer.apple.com/design/human-interface-guidelines/color)
- Don't use one color for two meanings. Consider cultural meaning: "red communicates danger in some cultures, but has positive connotations in other cultures." — [HIG Color](https://developer.apple.com/design/human-interface-guidelines/color)
- Dark Mode contrast should be at least **4.5:1**; aim for **7:1** for custom foreground and background colors, "especially in small text". "Avoid offering an app-specific appearance setting." Dark palettes are not plain inversions. — [HIG Dark Mode](https://developer.apple.com/design/human-interface-guidelines/dark-mode)

**Touch targets and accessibility**
- iOS control size: **44×44pt default, 28×28pt minimum**. — [HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility)
- Contrast thresholds used by Accessibility Inspector (WCAG AA): text up to 17pt needs **4.5:1**; 18pt and above needs **3:1**; bold text at any size needs **3:1**. APCA is mentioned as an alternative measure. If the default palette falls short, provide a higher-contrast scheme under Increase Contrast. — [HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility)
- "Convey information with more than color alone." Red-green and blue-orange pairs are the problem cases; use shapes or icons as well. — [HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility)
- Offer non-gesture alternatives (a button as well as swipe to dismiss), label everything for VoiceOver and Voice Control, and pair audio cues with haptics. — [HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility)

**Lists, forms and alerts**
- Use the grouped list style (headers, footers, extra spacing) for grouped data. Keep row text succinct. Navigation lists keep the selected row highlighted; option lists flash the row and then show a checkmark. — [HIG Lists and tables](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables)
- Text fields: show the keyboard type that fits the content (for example, numeric); keep a visible label because placeholders disappear; use secure fields for sensitive data. — [HIG Text fields](https://developer.apple.com/design/human-interface-guidelines/text-fields)
- Alerts: don't alert for common, undoable actions, even destructive ones. Do alert for uncommon destructive actions that can't be undone. Button titles are specific verbs ("Delete", not "OK", "Yes" or "No"). Always title the cancel button "Cancel" and never make it the default. Use the destructive style only for destructive actions the person didn't deliberately choose. Titles should not wrap beyond two lines. — [HIG Alerts](https://developer.apple.com/design/human-interface-guidelines/alerts)
- Undo: help people predict what undo will do, show its result (scroll to the restored item), and allow multiple undo steps. — [HIG Undo and redo](https://developer.apple.com/design/human-interface-guidelines/undo-and-redo)

**Charts (Swift Charts guidance)**
- Don't chart data that only needs listing; a sortable list may be better. Keep charts simple and use progressive disclosure. Prefer familiar bar and line charts. Add descriptive titles and summaries such as totals and averages. Every chart must be accessible, with labels plus Audio Graphs (Swift Charts provides these by default). — [HIG Charting data](https://developer.apple.com/design/human-interface-guidelines/charting-data), [HIG Charts](https://developer.apple.com/design/human-interface-guidelines/charts)
- Bar charts work well with a **zero lower bound**. Use tick sequences people recognize (0, 5, 10). Keep vertical-axis labels short and put units in the title. Consider moving the Y axis to the trailing side to keep a clean leading edge. Don't distinguish series by color alone; use shapes or patterns, and add separators between stacked segments. Signal data changes in ways that reach VoiceOver users and people with animations off. — [HIG Charts](https://developer.apple.com/design/human-interface-guidelines/charts)

**Haptics and motion**
- Use system haptics only for their documented meanings. **Notification** haptics report the outcome of a task (Apple's own example is "depositing a check"). **Impact** haptics accompany physical metaphors. **Selection** haptics play while a value changes. Make haptics optional, don't overuse them, and keep them short and tied to discrete events. — [HIG Playing haptics](https://developer.apple.com/design/human-interface-guidelines/playing-haptics)
- Motion should be purposeful and optional (never the only way to convey information), brief and precise, absent from frequent interactions, and cancellable without waiting. — [HIG Motion](https://developer.apple.com/design/human-interface-guidelines/motion)

**SF Symbols**
- Four rendering modes (monochrome, hierarchical, palette, multicolor). Variable color can show progress-like values from 0 to 100%. SF Symbols 7 adds gradients. Symbols match the weight of adjacent text. Onboarding should be fast and optional; prefer contextual tips (TipKit) and interactive teaching over tutorials. — [HIG SF Symbols](https://developer.apple.com/design/human-interface-guidelines/sf-symbols), [HIG Onboarding](https://developer.apple.com/design/human-interface-guidelines/onboarding)

### Inferences
- Simpul should copy the iOS 26/27 layer model: a solid content layer (balances, lists, cards) and a separate, quiet navigation layer. Building fake glass in Flutter is not worth it (see Q4). A translucent blur on the tab bar and app bar is optional polish.
- Reserve accent color for a single primary action per screen, such as "Simpan transaksi", as HIG Color describes.
- Use 44pt as the floor for every tappable element, including keypad keys and row actions. Finance keypads can and should be larger.
- Base type on iOS Body 17 and Headline 17 Semibold. Test layouts at AX5 (Body 53pt): balance rows must reflow to a stacked layout rather than truncate the amount.
- Red/green has cultural nuance in Indonesia (red is also a celebratory color), and HIG says not to rely on color alone. Signed amounts should therefore always carry a sign, an icon or a label.

### Gaps
- Exact RGB values of iOS system colors: these are images on the HIG page and Apple says not to hard-code them.
- No authoritative HIG changelog entry tied to "iOS 27". The 2026 page updates (Layout 9 Sep 2026, Tab bars 8 Jun 2026, Sheets 24 Mar 2026) don't name an OS. Whether iOS 27 moved search back into the tab bar is unconfirmed.
- The HIG doesn't state standard layout margin values (16 vs 20pt) in text. These come from UIKit `readableContentGuide` and `layoutMargins` at runtime, not from a documented token.

## Q2. Which design-token structures do mature design systems recommend (color roles, type scale, spacing, radius, elevation)?

### Takeaway
Mature systems use three tiers: reference/primitive tokens (raw palette), system/semantic tokens (roles like `primary`, `onSurface`, `surfaceContainer`) and component tokens. Spacing is a 4pt-based scale with an 8pt rhythm (Atlassian: 0, 2, 4, 6, 8, 12, 16, 20, 24, 32, 40, 48, 64, 80px). Type is a small set of named roles: Material 3 has 15 styles across five families; Apple has 11 text styles.

### Cited Findings
- Flutter's `ColorScheme` implements the full Material 3 color-role set:
  - primary, onPrimary, primaryContainer, onPrimaryContainer, plus the matching secondary and tertiary sets
  - error, onError, errorContainer, onErrorContainer
  - surface, onSurface, onSurfaceVariant, surfaceDim, surfaceBright, surfaceContainerLowest/Low/(base)/High/Highest
  - outline, outlineVariant, inverseSurface, onInverseSurface, inversePrimary, shadow, scrim, surfaceTint
  - "fixed" variants (primaryFixed, primaryFixedDim, onPrimaryFixed, onPrimaryFixedVariant, and likewise for secondary and tertiary)
  - `background`, `onBackground` and `surfaceVariant` remain but are legacy

  — [Flutter API: ColorScheme](https://api.flutter.dev/flutter/material/ColorScheme-class.html)
- Material 3 type scale as implemented in Flutter (size/line-height multiplier, weight, tracking):
  - displayLarge 57/1.12 w400 −0.25; displayMedium 45/1.16; displaySmall 36/1.22
  - headlineLarge 32/1.25; headlineMedium 28/1.29; headlineSmall 24/1.33
  - titleLarge 22/1.27 w400; titleMedium 16/1.50 w500 +0.15; titleSmall 14/1.43 w500 +0.1
  - bodyLarge 16/1.50 w400 +0.5; bodyMedium 14/1.43 +0.25; bodySmall 12/1.33 +0.4
  - labelLarge 14/1.43 w500 +0.1; labelMedium 12/1.33 w500 +0.5; labelSmall 11/1.45 w500 +0.5

  — [Flutter source: typography.dart (_M3Typography)](https://github.com/flutter/flutter/blob/master/packages/flutter/lib/src/material/typography.dart)
- Atlassian spacing tokens (base unit 8px): space.0 = 0, space.025 = 2px, space.050 = 4px, space.075 = 6px, space.100 = 8px, space.150 = 12px, space.200 = 16px, space.250 = 20px, space.300 = 24px, space.400 = 32px, space.500 = 40px, space.600 = 48px, space.800 = 64px, space.1000 = 80px. The names encode the multiplier of 8. — [Atlassian Design: Spacing](https://atlassian.design/foundations/spacing)
- GOV.UK uses two scales. The responsive scale (units 0 to 9) changes at a 640px breakpoint: unit 6 is 20px on small screens and 30px on large, unit 9 is 40px and 60px. Units 0 to 3 (0, 5, 10, 15px) are constant. There is also a static scale. — [GOV.UK Design System: Spacing](https://design-system.service.gov.uk/styles/spacing/)
- Flutter's `ThemeExtension` is "an interface that defines custom additions to a ThemeData object… Typically used for custom colors". Subclasses implement `copyWith` and `lerp` so values animate smoothly when the theme switches. — [Flutter API: ThemeExtension](https://api.flutter.dev/flutter/material/ThemeExtension-class.html)

### Inferences
Proposed Simpul token skeleton, synthesized from the sources above. This is a recommendation, not a quote.
- **Color**: primitives (palette ramps) → semantic roles (Material `ColorScheme` roles plus a Simpul `ThemeExtension` for finance semantics: `amountPositive`, `amountNegative`, `amountNeutral`, `overBudget`, `warning`, `envelopeFill`, `chartSeries1..n`) → component tokens only when needed. Each semantic color needs light, dark and high-contrast values, per HIG Color.
- **Type**: map roles to platform styles. Amounts use a separate `moneyLarge`/`moneyBody` role with tabular figures.
- **Spacing**: 4-based with an 8 rhythm: 0, 2, 4, 8, 12, 16, 20, 24, 32, 40, 48 (a subset of Atlassian's scale). Screen margin 16 on compact width. 12pt gap around bezeled controls and 24pt around unbezeled ones, per HIG.
- **Radius and elevation**: keep few steps (for example 0/8/12/16/full). Elevation in M3 is mostly expressed through surface-container tones rather than shadows.

### Gaps
- m3.material.io and polaris-react.shopify.com render client-side and could not be read. M3 shape-scale values (corner radius steps), elevation levels and Material 3 Expressive (2025) changes are not verified from a primary source here. Shopify Polaris token values were not retrieved.
- No source found for a canonical radius scale shared across these systems.

## Q3. Which finance-specific UX patterns apply: displaying money, number entry, confirmation and undo, trust, onboarding, dense lists?

### Takeaway
Show amounts with explicit signs (a minus prefix, not parentheses) and with a non-color cue for direction. Format IDR with zero decimals by setting the fraction digits explicitly, because default ICU output can add ",50". Confirm only for serious, irreversible, money-moving actions with specific verb buttons. Everything else (editing or deleting an entry, which in a double-entry ledger is a reversal) should get undo instead. Never hide negative information.

### Cited Findings
- IDR has **0 minor-unit digits** in CLDR (`{"_digits": "0", "_rounding": "0"}`). — [CLDR currencyData.json](https://github.com/unicode-org/cldr-json/blob/main/cldr-json/cldr-core/supplemental/currencyData.json)
- Observed in Node 23 ICU: `Intl.NumberFormat("id-ID",{style:"currency",currency:"IDR"}).format(-1234567.5)` gives `"-Rp 1.234.567,50"`, so the default can still show decimals. With `maximumFractionDigits:0` it gives `"-Rp 1.234.567"`; `signDisplay:"exceptZero"` gives `"+Rp 1.234.567"`; compact notation gives `"1,3 jt"`, `"2,5 M"` and `"1,5 rb"`; USD in id-ID gives `"US$12,50"`. The thousands separator is ".", the decimal separator ",", and there is a non-breaking space after "Rp". — local test run (Node v23.7.0, ICU) on 2026-12-04; no URL
- GOV.UK money style: use decimals only when there are minor units ("£75.50, not £75.00"); use a comma above 999; use a minus sign for negatives ("–6"); use "to" for ranges; use numerals in tables. — [GOV.UK A to Z style guide](https://guidance.publishing.service.gov.uk/writing-to-gov-uk-standards/style-guides/a-to-z-style-guide/)
- A practitioner bank style guide (not research) says to write negative amounts with a minus prefix, not parentheses, and to keep decimals and currency placement consistent. — [bank-wiki UX principles](https://bank-wiki.pages.dev/design/ux-principles/)
- Audit of real banking apps: a transaction history that doesn't show incoming vs outgoing forces users to open each item. The fix is color coding or +/− signs, as Wise does. — [Markswebb: banking app UX problems](https://markswebb.com/insights/banking-app-ux-problems/)
- "Hiding or minimising negative information (overdraft, a declined transaction, a pending hold) is not a UX kindness"; doing so erodes trust. — [ZURB: why financial products lose trust](https://zurb.com/blog/why-financial-products-work-but-still-lose-trust)
- Confirmation dialogs are for actions with serious consequences, "such as destroying work or costing money", especially irreversible ones. Overuse trains users to click through. Restate the specific action and name the items. Use outcome labels ("Delete file" / "Keep file"), not Yes/No, and no default "Yes". Provide undo wherever possible, since confirmations can't catch every error. Published 18 Feb 2018 by Jakob Nielsen, reviewed 7 Aug 2026. — [NN/g: Confirmation Dialogs](https://www.nngroup.com/articles/confirmation-dialog/)
- Apple: don't alert for common undoable destructive actions, and do alert for uncommon irreversible ones; Notification haptics signal task outcomes, with "depositing a check" as Apple's example. — [HIG Alerts](https://developer.apple.com/design/human-interface-guidelines/alerts), [HIG Playing haptics](https://developer.apple.com/design/human-interface-guidelines/playing-haptics)
- Empty sections: don't hide tabs; "If a section is empty, explain why its content is unavailable." — [HIG Tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars)
- Onboarding: fast, optional, interactive; contextual tips beat one long tutorial. — [HIG Onboarding](https://developer.apple.com/design/human-interface-guidelines/onboarding)
- Data-dense charts: use lists when people only need the data, a zero baseline for bars, and units in titles. — [HIG Charting data](https://developer.apple.com/design/human-interface-guidelines/charting-data), [HIG Charts](https://developer.apple.com/design/human-interface-guidelines/charts)

### Inferences
- **Money display rules for Simpul**:
  - Format with `NumberFormat.currency(locale: 'id', symbol: 'Rp', decimalDigits: 0)` for IDR and 2 decimals for USD. The digit count comes from the currency exponent already in the schema (int64 minor units).
  - Use tabular figures (`FontFeature.tabularFigures()`) everywhere amounts sit in columns, and right-align amounts in lists.
  - Negative amounts get a minus sign and expense color. Income gets a "+" and income color. Add an arrow or category icon so direction never depends on color.
  - Compact forms ("1,3 jt", "2,5 M") only for chart axes and summaries, never for ledger rows.
  - VoiceOver/TalkBack labels should read the full amount ("minus 1.234.567 rupiah").
- **Number entry**: a custom in-app numeric keypad with keys of at least 44pt (ideally 56–64pt) and a "000" key, which suits IDR magnitudes. Show the formatted amount live as the user types. Fall back to `TextInputType.number` on the platform keyboard.
- **Confirm vs undo**: post a transaction immediately and show a SnackBar with "Urungkan". Because journals are append-only, undo creates a reversal. Use specific-verb confirmation dialogs only for rare irreversible actions (closing an account, deleting a budget period). This fits both NN/g and the HIG.
- **Haptics**: success notification on save, selection haptic on keypad and picker, error notification on validation failure. All optional and absent on the iOS PWA (see Q4).
- **Trust cues**: show overdraft and over-budget states plainly, show "last updated" and sync state, use no bank logos (project rule; colored monograms instead), and mask sensitive values on demand.

### Gaps
- No NN/g or Baymard research article specifically on fintech transaction lists or number keypads was retrievable (an NN/g "financial-ux" URL returned 404). The list and keypad guidance above comes from practitioner sources plus inference.
- No primary source found on Indonesian users' color associations for money (red/green) or on Indonesian conventions for showing negative balances.
- Dart `intl` was not executed here; its IDR default decimal behavior is inferred and should be verified in a unit test.

## Q4. How to implement this in Flutter: ThemeExtension tokens, adaptive Cupertino/Material widgets, text scaling, and iOS PWA caveats?

### Takeaway
Use Material 3 `ThemeData` plus `ThemeExtension`s as the single token source, and use `.adaptive` constructors for controls where platform convention matters. Flutter's Cupertino widgets still have no Liquid Glass: issue #170310 was **open** as of 22 Nov 2026, so don't chase glass. On the iOS PWA, enable `viewport-fit=cover` and wrap content in `SafeArea` (honored since Flutter 3.50). Expect no Vibration API in iOS Safari and treat haptics as no-ops there.

### Cited Findings
- Flutter adapts some things automatically: page transitions (iOS slide with parallax, `fullscreenDialog` for bottom-up modals), back swipe, scroll physics, overscroll, scrollbars, status-bar tap to scroll to top, text-editing gestures, and SF vs Roboto fonts. Platform conventions such as tabs and dialogs are not automatic, so the app must choose them. — [Flutter docs: Automatic platform adaptations (updated 2026-09-29, Flutter 3.50)](https://docs.flutter.dev/ui/adaptive-responsive/platform-adaptations)
- Adaptive constructors: `Switch.adaptive`, `Slider.adaptive`, `CircularProgressIndicator.adaptive`, `RefreshIndicator.adaptive`, `Checkbox.adaptive`, `Radio.adaptive` and `AlertDialog.adaptive` swap in Cupertino equivalents on iOS. The docs recommend following platform conventions for input, selection and system-information controls. — [Flutter docs: platform adaptations](https://docs.flutter.dev/ui/adaptive-responsive/platform-adaptations)
- For bars and fields, the guidance is preliminary: Material `NavigationBar` on Android and `CupertinoTabBar` on iOS; app bars can be tuned for iOS, for example with `toolbarHeight: 44`; iOS-style text fields are about 36pt tall with light borders. `Icons.adaptive` provides platform-adaptive icons. — [Flutter docs: platform adaptations](https://docs.flutter.dev/ui/adaptive-responsive/platform-adaptations)
- Haptic differences Flutter applies: picker scrolling gives a light impact on iOS. — [Flutter docs: platform adaptations](https://docs.flutter.dev/ui/adaptive-responsive/platform-adaptations)
- flutter/flutter#170310 "Support for iOS 26 'Liquid Glass' Design in Cupertino Widgets" is **OPEN** (last updated 2026-11-22). The Flutter on latest iOS docs list it among features not yet implemented. Third-party packages (cupertino_native_better, liquid_glass_native, ios_liquid_glass_effect) wrap native iOS 26 controls through platform views; pure-Dart imitations exist. — [GitHub issue #170310](https://github.com/flutter/flutter/issues/170310) (read via `gh` on 2026-12-04); [Flutter docs: Flutter on latest iOS](https://docs.flutter.dev/platform-integration/ios/ios-latest); [pub.dev cupertino_native_better](https://pub.dev/documentation/cupertino_native_better/1.6.0/); [pub.dev liquid_glass_native](https://pub.dev/documentation/liquid_glass_native/latest/)
- Flutter web (stable **3.50**) now honors `viewport-fit=cover`. It reads `env(safe-area-inset-*)` and exposes the values through `MediaQuery.paddingOf` and `SafeArea`, so apps render edge-to-edge and must wrap content in `SafeArea`. Without `cover`, Flutter reports `ViewPadding.zero` and renders inside the safe area. — [Flutter breaking change: viewport-fit=cover SafeArea](https://docs.flutter.dev/release/breaking-changes/viewport-fit-cover-safe-area)
- WebKit bugs for iOS home-screen apps: safe-area insets didn't apply without `viewport-fit=cover`; height values were wrong with `cover`, still reproducing on iOS 18.3.1; and a reported **iOS 26.1** regression stopped installed web apps from rendering behind the status bar. — [WebKit bug 236445](https://bugs.webkit.org/show_bug.cgi?id=236445), [WebKit bug 254868](https://bugs.webkit.org/show_bug.cgi?id=254868), [WebKit bug 301108](https://bugs.webkit.org/show_bug.cgi?id=301108)
- The Vibration API (`navigator.vibrate`) is **unsupported in iOS Safari** in every version 17.0 through 26.7. — [caniuse data: vibration](https://github.com/Fyrd/caniuse/blob/main/features-json/vibration.json)
- `MediaQueryData.textScaler` reflects the OS text-scaling preference and changes when the user changes accessibility settings. The default mapping is linear (`TextScaler.linear(factor)`). — [Flutter API: MediaQueryData.textScaler](https://api.flutter.dev/flutter/widgets/MediaQueryData/textScaler.html)
- `ThemeExtension` subclasses implement `copyWith` and `lerp` for animated theme transitions. — [Flutter API: ThemeExtension](https://api.flutter.dev/flutter/material/ThemeExtension-class.html)

### Inferences
- **Architecture**:
  - One `AppTokens` layer: `ColorScheme` from a seed or hand-tuned palette, plus `ThemeExtension<SimpulColors>`, `ThemeExtension<SimpulSpacing>` and `ThemeExtension<SimpulMoneyText>`, each with light, dark and high-contrast instances. Select high contrast via `MediaQuery.highContrastOf`.
  - Read flags such as `MediaQuery.disableAnimationsOf` and `boldTextOf` through the existing `PlatformCapabilities` abstraction, not `kIsWeb` (project rule).
- **Material-first with iOS adaptations**: Material 3 widgets everywhere, `.adaptive` for switches, dialogs and progress indicators, `CupertinoTabBar` or an iOS-styled `NavigationBar` on iOS, `fullscreenDialog: true` for the transaction-entry flow, and `showModalBottomSheet` with a drag handle for sheets. Skip Liquid Glass until #170310 lands. A blurred `BackdropFilter` behind the tab bar is optional and costly on the web.
- **Text scaling**: don't globally clamp `textScaler`. Test at a 2.0× or higher scale factor (HIG: at least 200%). Clamp locally only for tab labels if needed, since HIG notes tab titles needn't scale. Use `LayoutBuilder` or text scale thresholds to switch balance rows from a row to a stacked layout.
- **iOS PWA**:
  - Set `viewport-fit=cover`, wrap screens in `SafeArea`, and test on iOS 26.x for the status-bar regression.
  - Route haptics through a capability check that becomes a no-op on web iOS.
  - Don't depend on standalone-only features. A PWA is the only iOS channel here, so its limits are product constraints.

### Gaps
- No primary source checked for nonlinear text scaling in Flutter (whether `textScaler` reflects iOS Dynamic Type's nonlinear curve), or for PWA-on-iOS text-size inheritance (iOS Safari does not pass Dynamic Type to web content unless the CSS uses `-apple-system-body`; this is unverified here).
- Maintenance status and App Store suitability of the third-party Liquid Glass packages were not assessed.
- Web Push and badging support for iOS home-screen apps was not verified in this pass.
