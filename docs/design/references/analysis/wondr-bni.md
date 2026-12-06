# wondr by BNI reference analysis (187 screenshots)

Source: `docs/design/references/wondr-bni/_all/01.webp` to `187.webp` (labels in `labels.json`). Captured 17 Sep 2026 on an iPhone, light mode only, app version 1.6.0 (screen 155). This is a new account with a zero balance, so no transaction rows, no receipt or success screen, no PIN entry and no OTP code entry were captured.

Method: all 187 screens were viewed as contact sheets, and about 40 were viewed full size (01, 02, 09, 17, 39, 44, 46, 48, 49, 50, 59, 61, 62, 63, 67, 68, 72, 82, 85, 94, 95, 96, 98, 99, 101, 103, 111, 117, 120, 133, 135, 149, 150, 153, 154, 172). Colors are pixel samples (region mode, not single pixels) from PNG conversions. Every screenshot is 590 x 1277 px, which is a 0.5x downscale of a 1179 px wide iPhone (393 pt logical width). **Conversion used throughout: 1 pt/dp = 1.5 px in these files.** Sizes below are given in dp (= pt) and rounded. WebP compression shifts colors by about ±4 per channel, and thin text loses saturation, so text colors are less exact than fill colors.

---

## 1. Token summary (for merging into DESIGN.md)

```yaml
colors:
  # brand (splash 01, measured)
  brand-orange: "#FF7F06"       # splash bg, account card (49), TapCash tile
  brand-lime: "#DAF031"         # splash shape; UI lime below is a softer tint
  brand-turquoise: "#3BDED5"    # splash shape; quick-action tiles (#3DDDD5)
  brand-purple: "#A27DE3"       # splash shape
  brand-pink: "#FDA5FE"         # splash shape; tile pink #FDA9FE
  logo-underline: "#00DCD4"     # turquoise bar under the "o" of the wordmark
  # interactive
  primary: "#71DBD3"            # every filled CTA button (02, 17, 44, 46, 72, 118)
  primary-vivid: "#3DDDD5"      # small secondary filled buttons ("See" 48, "Link" 50), quick-action tiles
  on-primary: "#000000"         # CTA labels are black, not white
  selected: "#DDEF59"           # active segment, active month chip, swap button, "Cashback"/"New" badges
  link: "#D9712B"               # underlined text links ("Enter here", "See All", "Edit"); renders ~#C8-#E0 orange
  icon-accent: "#F2802F"        # orange outline icons in lists and settings (154, 172, 67)
  teal-deep: "#3AA69F"          # progress bar fill (02), recap header (151 #3BA7A0)
  teal-ink: "#155B51"           # info-box border and icon (96, 44)
  focus: "#4D8B88"              # focused input border (72)
  # status
  success: "#01C792"            # "Primary" / "wondr's Choice" chips (62, 09)
  success-check: "#10B880"      # check mark + selected option border #30AA87 (99)
  success-bg: "#E1FEF7"         # selected option card fill (99)
  positive-text: "#38A848"      # "+ 4.62%" returns (85)
  error: "#D65858"              # error icon disc (99, 117); measured #D05858-#E25A61
  badge-orange: "#FF8637"       # count badge (62), notification dot (#FE8000, 49)
  # surfaces
  canvas: "#FFFFFF"
  surface-soft: "#F9F9F9"       # home header band, portfolio body (49, 82)
  surface-muted: "#F2F2F2"      # segmented track, month chips, read-only field, settings page bg, rate strip
  surface-disabled: "#E3E3E3"   # disabled CTA
  keypad-bg: "#DADADA"          # custom numeric keypad tray (72)
  teal-tint-1: "#D8F6F2"        # profile header (154), savings header #DAF3F1 (17)
  teal-tint-2: "#D0F7F3"        # "Auto deposit" tag tab on growth cards (153)
  teal-tint-3: "#99E5E0"        # portfolio header (82), ring #C2F0EC
  lime-tint: "#E9F777"          # promo card (50), chat bubble #ECF889 (184)
  purple-header: "#886BCE"      # Points header (55)
  purple-tint: "#DCCFF4"        # purple promo card (57), chat bubble (184)
  ink-pill: "#0E0E0E"           # floating QRIS button (50)
  scrim: "rgba(0,0,0,0.76)"     # measured #3E3E3E over white
  # text
  ink: "#000000"                # titles and body are pure black
  ink-secondary: "#636363"      # sub-lines ("1 active currencies"), meta ("Money Market")
  ink-tertiary: "#6B6B6B"       # captions ("Updated based on latest rate...")
  placeholder: "#5F5F5F"        # input placeholder; measured #585858-#696969
  ink-disabled: "#888888"       # disabled option text (99)
  ink-disabled-on-fill: "#B9B9B9" # label on disabled CTA
  amount-placeholder: "#BEBEBE" # the "0" after "Rp" (98, 135)
  # lines
  hairline: "#E9E9E9"           # outlined card border (62); some #F0F0F0
  input-border: "#BFBFBF"       # text field border (96, 17)
  divider: "#D0D0D0"            # list dividers (67, 172)
  outline-button: "#666666"     # secondary outline button border (48, 62)
  tile-border: "#C8C8C8"        # "See All" tile outline (49)

# illustration/feature-tile palette (94 "All features")
tile-colors:
  turquoise: "#3DDDD5"
  orange: "#FF8737"
  pink: "#FDA9FE"
  green: "#7AE586"
  yellow: "#FFC533"
  blue: "#90B6FF"   # also #A6C3FE
  purple: "#BBA7E7"

typography:   # family: geometric grotesk, see section 3; sizes from cap-height / 0.71
  display:      { size: 26-28, weight: 700, lineHeight: ~1.3 }   # onboarding/KYC H1 (02, 17, 44)
  amount-xl:    { size: 27, weight: 700 }                         # "Rp 0" amount entry (98, 135)
  keypad-digit: { size: 24, weight: 600 }                         # custom keypad (72)
  balance:      { size: 21, weight: 700 }                         # "Rp********" on account card (49)
  title-lg:     { size: 18-19, weight: 700 }                      # app-bar title, sheet title, empty-state title
  title-md:     { size: 16-17, weight: 700 }                      # home section titles, greeting, card titles
  body:         { size: 14-15, weight: 400, lineHeight: ~1.35-1.4 }
  body-strong:  { size: 14-15, weight: 600 }                      # settings rows, option titles, values
  button:       { size: 15, weight: 600 }
  label:        { size: 12, weight: 400 }                         # floating input labels, field labels
  tile-label:   { size: 12, weight: 500 }                         # quick-action captions
  link-sm:      { size: 11-12, weight: 600, underline: true }     # "See All", "Edit"
  caption:      { size: 10-11, weight: 400 }                      # "Notifications" under icons, rate timestamp
  chip:         { size: 11-12, weight: 500 }                      # "Primary", "Cashback"

rounded:      # dp
  xs: 3        # keypad keys, count badge
  sm: 5        # outlined cards, inputs, info boxes, option cards, amount chips
  md: 6        # account card, settings card groups (5-8)
  tile: 10     # quick-action and feature tiles (87 px square, squircle look)
  lg: 11       # promo cards, dialogs and floating sheets (11-12)
  sheet: 16    # profile/settings sheet top corners (154)
  pill: 9999   # CTA buttons, segmented control, chips, month chips, QRIS pill, toggle

spacing:      # dp
  xxs: 4       # segmented track inset
  xs: 8
  sm: 12       # gap between option cards in a sheet
  md: 16       # sheet/dialog inner padding, amount-chip gutter, home side margin
  lg: 24       # standard screen side margin, gap between stacked inputs
  xl: 32       # quick-action column gap
  xxl: 40
```

---

## 2. Color

### Brand system
The splash (01) states the whole brand: a saturated orange field (#FF7F06) with big off-canvas circles and arcs in lime (#DAF031), turquoise (#3BDED5), purple (#A27DE3) and pink (#FDA5FE). The white "wondr" wordmark has a turquoise underline (#00DCD4) under the "o". The same five hues return everywhere as flat fills; there are no gradients in the UI chrome.

### How color is used inside the app
- **The UI is white and grey; color sits in objects.** Screens use #FFFFFF canvas with #F9F9F9 or #F2F2F2 bands (home header 49, portfolio body 82, settings page 154). Saturated color appears in the account card (orange), quick-action tiles (turquoise/orange/blue/purple), promo cards (lime) and illustrations.
- **Three accents, three jobs.** Teal #71DBD3 means "do it" (every primary CTA, filled chip "All" in 85, quick-action tiles on account info 63). Lime #DDEF59 means "you are here" (active segment in every segmented control, the active month chip in Receipt 59, the swap button in 72, small "New"/"Promo"/"Cashback" badges). Orange means "brand / tap this text" (account card, underlined links, outline icons, count badges).
- **CTA labels are black on teal** (#000 on #71DBD3, contrast about 13:1). There is no white-on-color button anywhere.
- **A softer and a vivid teal coexist.** Big CTAs use the muted #71DBD3; small inline buttons ("See" in coach mark 48, "Link" on top-up cards 50) and quick-action tiles use the vivid #3DDDD5.
- **Status colors are quiet.** Error is a red disc icon (#D65858) with black message text, not red text (99, 117). Success/selection is a green-teal border (#30AA87) + mint fill (#E1FEF7) + check (#10B880) (99, 102). Positive returns are green text (#38A848, 85). The "Primary" chip is #01C792 with dark text (62).
- **Header tints carry context.** Portfolio uses a teal header (#99E5E0, 82), profile a pale teal (#D8F6F2, 154), recap a deep teal (#3BA7A0, 151), Points and Lifestyle a purple header (#886BCE, 55, 139), Invite friends a lime header (161). Each has decorative concentric arcs in a lighter tint (#C2F0EC on 82) at the top right.
- **Scrim** behind dialogs and sheets is a heavy black at about 76% (#3E3E3E over white, 46, 99, 150).

### Text colors
Titles and body text are pure black (#000000). Secondary lines sit around #636363, captions around #6B6B6B, placeholders around #5F5F5F, disabled option text #888888, the label on a disabled button #B9B9B9 on #E3E3E3. The amount placeholder "0" after "Rp" is a light #BEBEBE (98, 135).

---

## 3. Typography

- **Family:** one sans family across the app. It is a geometric grotesk with round bowls, a single-storey "g", a double-storey "a", flat terminals and tight default tracking; bold weights are heavy and compact ("All financial features are at your fingertips", 02). It is probably a licensed or custom brand face. Closest open substitutes by eye: **Plus Jakarta Sans**, Manrope, or Satoshi. This is a visual guess, not confirmed.
- **Weights:** 400 (body), 500 (tile labels, chips), 600 (buttons, list row titles, values), 700 (titles, amounts). No light or italic weights seen.
- **Hierarchy** (measured cap heights converted to font size; ±1 dp):

| Role | Size dp | Weight | Seen on |
| --- | --- | --- | --- |
| Display / step heading | 26-28 | 700 | 02, 17, 39, 44, KYC 25-38 |
| Amount entry "Rp 0" | 27 | 700 | 98, 135 |
| Keypad digit | 24 | 600 | 72, 74 |
| Card balance | 21 | 700 | 49, 63 |
| App-bar title, sheet title, empty title | 18-19 | 700 | 62, 99, 149 |
| Section title, greeting, card title | 16-17 | 700 | 49, 39 |
| Body / input value | 14-15 | 400 | 02, 96, 149 |
| Row title, option title, button label | 14-15 | 600 | 154, 99, 02 |
| Field label (floating label) | 12 | 400 | 98 |
| Tile caption | 12 | 500 | 49 |
| Link "See All" / "Edit" | 11-12 | 600, underlined | 49, 39 |
| Caption, icon caption | 10-11 | 400 | 49, 63 |

- **Line height:** body about 1.35-1.4 (14 dp text on a 19.5 dp pitch, 149); display about 1.3.
- **Numbers:** amounts and balances are bold and black, with "Rp" in the same weight and size as the digits ("Rp 0", 98). Thousands use the Indonesian dot ("Rp150.000", 17), though the rate simulator uses commas ("442,625", 72), so formatting is not consistent.
- **Case:** sentence case everywhere ("Your transaction accounts", "Transfer to new recipient"). Bank names in pickers are all caps (97), as are fund names (85).
- **Links** are orange, semibold and underlined, never blue.

---

## 4. Shape, spacing, layout

### Radius grammar
The grammar is tied to what the element does:
- **Pill (full radius):** every primary and secondary button (47 dp tall), segmented controls, filter chips, month chips, status chips, the floating QRIS button, toggles.
- **Small (about 5 dp):** anything you type into or pick from: text fields, outlined info cards, option cards in sheets, amount chips, the source-of-funds card (62, 96, 98, 99, 117, 135).
- **Medium (6-8 dp):** the account card (49, 63), settings card groups (154).
- **Tile (about 10 dp, squircle look):** the 58 dp quick-action and feature tiles (49, 94).
- **Large (11-12 dp):** promo cards (50), dialogs and floating sheets (46, 48, 99, 150).
- **Sheet top (about 16 dp):** the white content sheet that overlaps a colored header (153, 154).

Corner rendering looks continuous (iOS squircle), so the inset profiles do not fit a circular arc: on buttons the straight edge begins after only 12 px.

### Spacing rhythm (measured)
- Screen side margin: **24 dp** for content screens (x = 36-38 px on 62, 96, 98). Home and settings use **16 dp** for section titles and card groups (x = 24 px on 49, 154).
- Stacked inputs: 53 dp tall with 24-25 dp gaps (98).
- Amount chips: 2 columns, 43 dp tall, 16 dp gutter, 16 dp row gap (135).
- Option cards in a sheet: 12-13 dp gap (99). Sheet and dialog inner padding: 16 dp (99, 46).
- List rows with dividers: 56 dp (172). Settings rows inside a card: about 55 dp (154).
- Quick-action grid: 4 columns, 58 dp tiles on a 90 dp pitch (32 dp gaps), caption 12-16 dp below the tile (49).
- Primary button: full width minus 24 dp margins (343 dp at 393 dp), 47 dp tall, pinned in a bottom bar with about 16 dp above and 36 dp below for the home indicator (02, 96).
- Top app bar: back arrow at 26 dp from the left, title starts at 56 dp, title center about 87 dp from the top of the screen including the status bar (62). There is no large-title collapse; the title is left-aligned next to the arrow.

### Grid
Single column. Cards and inputs are full-width. Horizontal carousels are used for the account cards (with the next card peeking at the right edge, 49), promos (50) and savings types (17). Dots below a carousel: 8 dp, active black, inactive light grey (49, 17).

---

## 5. Elevation and depth

- **Mostly flat.** Cards use a 1 px hairline (#E9E9E9) or an input-grey border (#BFBFBF), with no shadow (62, 85, 39). The account card, tiles and promo cards are flat color fills.
- **Bottom action bar:** a white bar with a soft upward shadow about 10 dp long, fading from about #EAEAEA to the page (85, 96, 61). This is the only common shadow.
- **Bottom-sheet handle sheet (63):** soft upward shadow about 8 dp, plus a grey grabber (#C6C6C6, 36 x 5 dp).
- **Dialogs and sheets float:** inset 24 dp from the screen edges and above the home indicator, rounded on all four corners, over a 76% black scrim (46, 48, 99, 111, 150). Most "bottom sheets" are built this way, not as edge-to-edge sheets.
- **Overlap as depth:** a white sheet with 16 dp top corners slides over a tinted header (153, 154, 63); the portfolio "Total assets" card straddles the teal header and the grey body (82).
- **Coach mark (48):** dims the screen with the same scrim, cuts out the target ("See All" tile) as a white rounded rectangle, and shows a white tooltip card with Skip (outline pill) and See (vivid teal pill).

---

## 6. Components

### Home header + segmented tabs (instead of a bottom nav)
There is no bottom tab bar. Home (49, 149, 153) is a #F9F9F9 band containing the wordmark (top left), a "Points" outline pill with a thin turquoise-to-lime gradient border plus a square logout icon button (top right), a greeting row "Hi, Rudi!" with a person outline icon, and two labelled icon buttons (Notifications, Receipt; the notification dot is orange). Below it sits a **three-way segmented control** (Insights / Transactions / Growth): a white pill track 47 dp tall with a lime (#DDEF59) active pill 32 dp tall, inset 4 dp. Each segment swaps the whole home body. The other main features are reached through the "See All" tile and the "All features" grid (94).

### Floating QRIS button
A black (#0E0E0E) pill, 75 x 43 dp, centered and floating about 50 dp above the bottom edge, with a white "QRIS" logotype (49, 50). It is the only persistent global action and opens the camera scanner (147).

### Account card (balance card)
An orange (#FF7F06 on home, #FF8737 on account info) card, 137 x 135 dp in the home carousel, radius about 6 dp. It has a large decorative quarter circle and a world-map blob in a lighter orange (#FFC79D) at the right. Content: product name (16 dp bold), "1 active currencies" (13 dp), "Total balance in rupiah" label, masked balance "Rp********" (21 dp bold) with an eye toggle, and a white "Primary" pill at the top right. To the left sits a narrow teal "See Portfolio" card with a pie-chart icon in a white circle; on the right a dashed-orange placeholder peeks in (add account). Masking is the default state (49, 63, 82).

### Quick-action grid ("Your top picks")
A 4 x 2 grid of 58 dp squircle tiles with flat fills (turquoise, orange TapCash, blue, purple), a black 2 dp line icon centered, and a 12 dp caption below (two lines allowed: "Virtual / Account"). The last tile is "See All": a white tile with a grey outline and a 2 x 2 squares icon. There is an "Edit" link in the section header (49) and a reorder screen (92). The "All features" page (94) groups the same tiles under section headings (Manage, Open, Investment, Other) separated by full-width dividers, with lime "New"/"Promo" pills overlapping the top-right corner of a tile.

### Section header
A bold 16-17 dp title on the left and an orange underlined "See All" / "Edit" / "See More" link on the right (49, 50, 149).

### Buttons
- **Primary:** a teal #71DBD3 pill, 47 dp tall, full width, black 15 dp semibold label (02, 17, 72).
- **Disabled primary:** #E3E3E3 fill, #B9B9B9 label (96, 98, 101). The button stays visible and is greyed out until the form is valid.
- **Secondary:** a white pill with a 1 dp dark grey (#666) outline and a black label ("Open New Savings Account" 62, "Cancel" 111, "See Card" 63, "Share Link" 163).
- **Small inline:** a vivid teal pill ("See", "Link"), about 27 dp tall (48, 50).
- **Icon side button:** a grey outline pill with a calendar icon placed left of the Continue button for scheduling (98).
- **Text link:** orange, underlined, often with a leading plus-circle icon ("+ Add Product" 82, "+ New Currency" 63).
- **Bottom split bar:** a two-action bar (Sort & Filter | Compare) with icons and a vertical divider (85, 141).

### Inputs
- **Outlined field:** white, 1 dp #BFBFBF border, radius about 5 dp, 53 dp tall. A 12 dp floating label sits above the 14-15 dp value inside the box ("Bank name / BANK NEGARA INDONESIA", 96). The placeholder is grey and inside the box when empty.
- **Trailing affordances:** chevron-down for pickers, contact-book icon for phone numbers (103, 117), clear "x" circle for text (06), right chevron for drill-in pickers (101, 135).
- **Read-only field:** #F2F2F2 fill, no border (120 "Service provider").
- **Focused:** a teal-ink (#4D8B88) border (72).
- **Character counter** right-aligned under the field ("4/15", 06, 157).
- **Currency split field:** currency code block (bold, "USD" with chevron) | value right-aligned, divided by a vertical line (72, 133).
- **Amount entry:** a borderless "Rp 0" in 27 dp bold over a single underline divider; the "0" is the light placeholder grey (98, 135).
- **Search field:** outlined (black 1.5 dp border on 85) or grey, with a leading magnifier and placeholder ("What to invest today?").

### Segmented control (secondary)
A #F2F2F2 pill track 43 dp tall with a lime active pill, two options, labels 15 dp (bold when active). Used on most sub-screens: Savings & Current / Credit Card (62), Account / Phone-Email (96), Prepaid / Postpaid (117), Rate / Simulation (72), Saved / Last (95), Assets / Loans (82).

### Chips and filters
- **Month chips** (Receipt 59): a horizontal scroll of grey #F2F2F2 pills 31 dp tall; active = lime.
- **Filter chips** (85): outline pills (grey border, black text); the active one is filled teal #71DBD3.
- **Status chips:** "Primary" green #01C792 (62), "wondr's Choice" green (09), "Cashback"/"New"/"Promo" lime (153, 94), a promo date chip in a darker lime (50).
- **Count badge:** an orange rounded square with a white number (62).

### Cards and lists
- **Outlined info card:** white, hairline border, about 5 dp radius, 16 dp padding (62, 39, 85). Product cards (85) split the lower half into two stat columns with a vertical divider: "1-year return / + 4.62%" in green and "Total AUM / Rp3,26 trillion".
- **Growth product card (153):** an outlined card with a teal-tint tag tab glued to the top-left corner (flat bottom-right corner, "Auto deposit", "Attractive rate"), a 16 dp bold title, a lime chip, a description and a chevron, with a spot illustration clipped into the top-right corner.
- **Settings group card (154):** white cards (radius about 8 dp) on a #F2F2F2 page; rows 55 dp tall with an orange outline icon, a 15 dp semibold label and a black chevron; inset dividers inside multi-row groups.
- **Plain list rows (67, 172, 174):** full-width rows with 1 dp #D0D0D0 dividers, an orange leading icon, a bold title, an optional description line, and a trailing chevron or toggle.
- **Detail key-value card (44, 133):** label on the left in black regular, value on the right; a divider before "Total transaction", which is bold.
- **Info box:** white with a 1 dp dark teal (#155B51) border, a teal info-circle icon and black text (96, 44). Neutral rate strips use a #F2F2F2 fill with a small icon (72, 133).
- **Dashed card:** a dashed-border "add" placeholder ("+ New Currency" 63; e-wallet top-up cards in teal dashes 50; dashed orange next-account card 49).
- **Collapsible sections:** a bold title with a chevron up or down (39, 61, 92).

### Bottom sheets and dialogs
- **Floating dialog:** white, about 12 dp radius, 16 dp padding, inset 24 dp, close "x" at the top right, an 18 dp bold title, body, and stacked buttons (primary pill above an outline pill, 111, 187).
- **Selection sheet:** a title plus a list of option cards with about 5 dp radius; selected = mint fill + green border + check; disabled = grey text plus a red-disc error line inside the card (99). Lists of plain pills for single choice (100 "Transaction purpose", 102 "Choose frequency").
- **Info sheet:** a title plus bullet list and a close "x" (150, 60).
- **Illustration dialog:** a spot illustration on a colored rounded panel at the top, then title, body, and "Okay, Got It" (27, 78, 90).
- **Attached sheet with grabber:** only on account info (63).

### Numeric keypad
A custom in-app keypad (72, 74) replaces the system keyboard for amounts: a #DADADA tray, white keys (121 x 49 dp, radius about 3 dp), a 3 x 4 grid with "." and a backspace glyph, 24 dp semibold digits, and a full-width teal "Done" pill below. Phone and text fields use the iOS system keyboard (06, 08). **A PIN pad was not captured**: screen 178 promotes "PIN-less Transactions", and the PIN is mentioned in 44 and 172, but there is no screenshot of PIN entry.

### Toggles and selection controls
- Toggle: iOS-style, 48 x 24 dp, off = #7A7A7A track (172), on = teal (66, 152).
- Radio: a black 2 dp outline circle (61, 145, 171). Checkbox: a black outline square; checked = black fill with a white tick (05, 53).
- Selected list option: a mint card with a green check (99, 100, 32 "Yes").

### Progress
Onboarding step bars: 4 dp tall, rounded, active segment #3AA69F filling a #C1EFED track; one bar per carousel slide (02, 03, 110, 112). In the card-choice flow, "Step 1 of 2" text plus a thin teal progress line (81).

### Empty states
One reusable illustration (an open orange cardboard box with a spider web and "pop" lines, on a turquoise rounded rectangle, about 130 x 80 dp) is used on every empty list (59, 68, 95, 104, 106, 107, 109, 116, 129, 131, 149, 151). It sits centered with an 18-19 dp bold title ("There were no transactions this month") and a 14 dp centered body that explains how to fill the list. No CTA is shown inside the empty state; the screen's own buttons remain. Some empty states use a feature-specific illustration instead (105 scheduled transfers with numbered how-to steps, 137 credit card, 84 investments).

### Toasts and inline feedback
No toast or snackbar was captured. Inline feedback is a red disc "!" icon followed by black 12-13 dp bold text under the control ("Looks like your balance isn't sufficient for this transaction.", 117; "Your balance isn't sufficient..." under the USD field, 134). A "We're improving this feature" dialog with a red icon and "Back to Home" covers unavailable features (69).

### Masking and privacy
Balances are masked by default ("Rp********") with an eye icon; "Source of funds" sections have an eye-slash toggle on the right (98, 133, 135). Account numbers in screenshots are blurred by the capturer, not by the app. Screen 12 shows a privacy notice that replaces the screen when a screenshot is attempted on sensitive pages.

---

## 7. Iconography and illustration

- **Icons:** outline line icons with a stroke of about 2 dp, rounded caps and joins, on a 24 dp grid. They are black in chrome (back arrow, bell, receipt, filter, info circle, chevrons) and orange (#F2802F) as leading icons in settings and list rows (154, 172, 67). Inside colored tiles the icons are black, about 28 dp, with small accent badges (plus, gear, arrow) built into the glyph (49, 94, 95). The info icon next to titles is an orange outline circle "i" (09, 149, 63). Transfer actions use teal (#3AA69F) outline icons inside outlined squircles (95).
- **Third-party marks:** bank and e-wallet logos in neutral circles (97 uses a generic bank icon for every bank; 114 and 125 show real brand logos).
- **Illustration style:** flat vector characters with thick black outlines and flat fills in the brand palette (orange, turquoise, lime, purple, pink, yellow), skin tones without gradients, and simple cloud and confetti shapes. They usually sit inside a rounded colored panel (02, 03, 10, 13, 27, 78) or are clipped into card corners (153, 82). Hero banners on product screens are full-width illustration tiles (17-24, 80, 138). The tone is playful and youth-oriented (wondrZ for children, character collection 164).
- **Decorative geometry:** large concentric arcs and circles bleeding off the screen edge in a lighter tint of the header color (01, 43, 82, 154, 161).

---

## 8. Motion hints (static evidence only)

Carousel dots imply horizontal paging (17, 49, 50). The segmented controls imply a sliding pill. The coach mark (48) and floating dialogs imply fade-and-scale overlays. The bottom-sheet grabber on 63 implies a draggable sheet. The face-verification screens (14, 15) give live instructions ("OPEN YOUR MOUTH") in caps above a circular camera mask. The "Great! We'll continue processing your details..." screen (43) uses a simple turquoise ring loader. No real motion was observable.

---

## 9. Flow patterns

### Onboarding (02-03, 110, 112)
A white screen with the wordmark at the top left, an EN/ID toggle pill (turquoise) at the top right, a segmented progress bar, a 26-28 dp bold headline plus a 15 dp body, an illustration panel, and a pinned teal "Start Now" CTA with an orange "Login with code? Enter here" link below.

### Signup and KYC (04-44)
One question per screen. Each has a back arrow, a 26 dp bold question as the title ("What's your mother's maiden name?", "Which branch do you want to manage your account?"), a one-line helper, then the inputs, with a pinned CTA. Answer lists are full-width outlined option boxes, about 5 dp radius, 12 dp gap (35-37 income/purpose). Long pickers become searchable lists (33 job, 30-31 province/district with a teal vertical stepper for the chosen path). The process covers e-KTP photo (11, dark camera with a frame), face liveness (13-15) and signature pad (42). Product choice (17-24) is a carousel of offer cards on colored illustration headers, with a lime "wondr's Choice" band attached under the recommended card. A long review page with "Edit" links per section and collapsible groups (39-41) ends in "Confirm Details & Continue". The finish screen shows a results card plus a details card with a copy icon and a "Create Virtual Debit PIN" CTA (44), then a celebration illustration "Welcome to wondr" (45). Terms screens use a floating round "scroll down" button (black circle with an arrow, 04, 165, 173) and a checkbox consent block (05).

### Transfer / pay (95-135)
1. Hub (95): an outlined card with three outlined icon actions (New Recipient, New Group, Transfer Schedules), a Saved/Last segmented control, then the recipient list or empty state.
2. Destination (96, 103): Account vs Phone/Email segmented, bank picker field, account number field, teal info box, disabled Continue.
3. Details (98): a recipient header (light avatar circle with a teal initial, name, bank and masked number), an "Amount" label with a big "Rp 0", a Source of funds card with masking toggle, picker fields for method and purpose, an optional note, and a calendar button next to Continue.
4. Method sheet (99): option cards with the fee in the title, service time, minimum, and disabled reasons inline.
5. Bills (116-128): a category icon grid, provider lists with a leading logo and dividers, amount chips in a 2-column grid (117, 135), and data packages as outlined cards with price in bold (122).
6. Overseas (132-134): a country picker sheet with flags, a currency split field, a grey indicative-rate strip, a down arrow, and a fee breakdown card with a bold "Total transaction"; arrival-time sentence above the CTA.
A final review/PIN/success screen was **not captured** (zero balance).

### Transaction history (59-61, 67-68)
"Receipt" is the history screen: an app bar with info and filter icons, horizontal month chips (active lime), then the list (empty in capture). Filter (61) is a full screen of collapsible sections (Source of funds with radio, Transaction period, method, status), a "Filter inactive / Reset" status line, and a pinned Apply. e-Statements (67) is a divided list of statement types with orange icons.

### Settings and profile (154-187)
A pale teal header with a large avatar circle and name, then a #F2F2F2 sheet with a dismissible biometrics promo carousel and white grouped cards. Sub-pages are plain divided lists with toggles (169 notification settings with "Push notification · Email" sub-lines and edit pencils) or with chevrons. Limits (175-177) are cards listing the limit name and amount with chevrons; the editor (177) has minus/plus circle steppers around a 27 dp bold amount. Help (179-180) has a teal header card, a category icon row and FAQ rows. Account deletion (184) uses chat-bubble cards (lime and purple tints) with avatars to discourage deletion.

---

## 10. Not captured / not measurable

- No PIN entry pad, OTP code entry, transaction review/confirmation, success receipt, or populated transaction-history rows (new account, zero balance).
- No dark mode, no Android build, no tablet layout.
- No toast/snackbar, pressed/hover states, or loading skeletons other than the grey placeholder blocks behind the dialog on 46.
- Font family cannot be confirmed from pixels; sizes are ±1 dp, and weights are judged by eye.
- Corner radii are estimates from a 0.5x downscale (±1-2 dp); the corners are continuous, so a circular radius is only an approximation.
- Shadow blur and opacity are inferred from 8-15 px gradients, not exact values.
- Text colors are less reliable than fills because of WebP compression and anti-aliasing (the orange link measured from #C8702A to #E09860).
- No motion, timing or haptics.
