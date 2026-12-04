# Reference batch A: UI analysis

Batch: 17 screenshots from /Users/radityawisnu/Coding/simpul/docs/design/references/. Hex values are estimates read from the screenshots.

## FreshLine set (files 1–8): one Dribbble-style case study for a B2B produce/logistics app (Nigeria, Naira ₦)

Shared system across files 1–8:
- Palette: deep forest green #06302A / #0B3B33 (primary fill, hero cards, buttons), lime accent #A6D95E (secondary CTA, progress fill, success circle), pale mint tint #E8F2DF (info banners), off-white bg #F7F8F7, white surfaces #FFFFFF, hairline border #E3E6E3, text #111 / secondary #6B716D. Status pills: blue "In transit" #E6EEF9/#3B6FC4, amber "Loading" #FBEFD9/#C98A2B, green "Delivered/Scheduled" #E3EFE9/#1F5E4D.
- Type: one grotesk (looks like Inter Display / "Geist"-like, tight tracking on headings). Headings semibold ~28–34pt with negative letter-spacing, body regular 14–15pt grey. Big numerals (1,240 kg) bold ~44pt with smaller unit suffix ("kg" ~20pt) baseline-aligned; proportional figures, comma grouping.
- Shape: pill buttons (full radius, ~52–56pt tall); cards radius ~16; inputs radius ~12, 48pt tall, 1px grey border, label above; chips full pill; segment/filter chips pill with filled-dark active state. Bottom nav floating pill bar, active tab gets pale-green pill behind icon+label.
- Icons: thin 1.5px outline line icons (Lucide/Phosphor-style), in circular tinted containers.
- Copy: English, terse and confident, plainspoken ("Nobody chases anybody.", "Move it before it wilts", "Skip for now"). Arrow glyphs in CTAs (→ for continue, ↗ for navigating out).

### 1. Pasted 2026-12-05 at 2.08.48 AM.png: FreshLine, splash + 3 onboarding slides (overview board)
- Layout: 4-phone board on dark-green gradient. Phone 1 = splash: full-bleed photo (market crates) with heavy green overlay, centered logo, small tagline bottom ("Farm produce, moving on time."). Phones 2–4 = onboarding: logo top center (~8%), photo card ~45% with glassy floating chips overlapping top edge (source + status pill) and bottom edge (3 metric chips), headline 2 lines centered (~12%), 2-line grey subcopy, page dots, primary pill CTA, "Already have an account? Sign in" link.
- Focal point: photo card with data chips: it turns a stock photo into a product preview (real-looking data: 1,240 kg, 30 km, ₦610/kg).
- Colors: light slides bg mint-to-white gradient #EEF5EC→#F8FAF8; CTA #0A3A32.
- Components: page indicator = elongated active pill (~20×6) + small grey dots; CTA "Continue →" on slides 1–2; final slide swaps to stacked "Continue with Email" (dark fill) + "Continue with Google" (white, outlined). No Skip button on slides.
- Illustration: AI-looking/stock photography (smiling farmer in field at golden hour, POS terminal with "Pagamento Efetuado": Portuguese text in a Nigerian app = stock photo leak).
- Good: 3 steps only, each slide pairs benefit + concrete number; auth choice placed on last slide, so onboarding flows straight into sign-up. Data chips make the value tangible.
- Cliché: golden-hour stock photo, glassmorphism chip rails, centered 2-line hero headline: very Dribbble 2025.

### 2. Pasted 2026-12-05 at 2.08.58 AM.png: FreshLine, sign-up → role picker → payout → home empty state
- Layout: Phone 1 "Create your account": back button (circular outlined 32pt) top-left, H1 left-aligned, subcopy, 4 labelled inputs (name, email, phone, password with inline "Show"), consent checkbox (round check), pill CTA pinned near bottom, sign-in link. Phone 2: segmented progress bar (3 segments, "2 of 3" label right) beside back button; "What do you do?" + 3 radio cards (icon tile, title, one-line description, radio right; selected = green border + mint fill + filled check), then business name + dropdown; CTA "Continue →" + "Skip for now" text link. Phone 3 "Where should we pay you?": bank dropdown, account number, auto-resolved account-name tile (mint, check icon), trust note card with shield icon ("FreshLine never holds your money..."), CTA "Finish setup →", "Skip for now". Phone 4: home with dark "Finish setting up" checklist card (1 of 3 done, segmented lime progress, rows with circle checkboxes + chevrons), then dashed-border empty state ("No lots sourced yet", icon in tinted circle, small pill CTA "Browse nearby lots ↗"), floating pill bottom nav (Overview, Inventory, Shipments, Account).
- Colors: bg #F7F8F7, focused input border dark green #0B3B33 (2px), inactive border #D9DDD9.
- Typography: H1 ~28pt semibold left-aligned; labels 13pt medium; input text 16pt.
- Good: progress "2 of 3" + skip for optional steps; account-name verification tile; trust microcopy at the money step; post-onboarding checklist instead of forcing everything up front; honest empty states with one action.
- Cliché: minimal. Avatar initials "TO" in mint circle is standard.

### 3. Pasted 2026-12-05 at 2.09.06 AM.png: FreshLine, home (empty vs filled) + Shipments list (empty vs filled)
- Home filled: greeting ("Good Morning!" small grey + name semibold), bell in outlined circle; dark hero card (#06302A, decorative large translucent circle top-right) with pill label "READY TO MOVE" (caps, small), big number "1,240 kg", sub line, divider, two mini stats (Avg price ₦620/kg, Top grade A·92%) + lime pill CTA "View suppliers ↗"; mint banner "₦2.1M pending payout" with icon tile + chevron; "This week's pipeline" 4-node stepper (circles with icons connected by line, last node filled dark with check; kg value + label under each); "Recent activity" list cards (icon tile, title, meta line with • separators, relative time right) with "See all" link.
- Shipments: title + subtitle count ("4 active · 12 this month"), search icon button; filter chips row (Active filled dark, others outlined); shipment cards: ID bold, meta, status pill top-right, thin progress bar, route row "Ibadan → Lagos" + ETA right + chevron. Empty state same dashed-box pattern ("No active shipments", "Create a shipment ↗").
- Good: designs both empty and filled states side by side; summary card answers "what can I act on now"; middot meta separators; status colors limited and soft.
- Cliché: decorative blurred circle on hero card; dark-green hero balance card is a fintech default.

### 4. Pasted 2026-12-05 at 2.09.12 AM.png: FreshLine, home, inventory list, supplier detail, new-shipment form
- Inventory: back + title + filter icon button; search field (pill-ish, radius 12, leading icon, placeholder "Search commodity, producer or lot"); horizontally scrolling commodity chips; summary row "1,240 kg available now" + "Within 30 km ⌄" dropdown chip; mint tip banner with bolt icon ("Pool 3 lots on one truck and save ₦18,400 in freight."); list cards: icon tile, name + verified badge, grade pill (green A / amber B), weight, distance + duration with icons, price right-aligned bold "₦610" + "per kg" small.
- Supplier detail: dark green header (~18%) with avatar icon, name + verified, location line; 3-stat strip card (4.8 rating, 128 lots, 1.2% reject rate) with vertical dividers; "Ready to move 320 kg tomatoes" card with price; quality snapshot with labelled horizontal bars (green, amber for defect); delivery card with 3 columns and a grey note; sticky bottom bar: outlined "Message" + filled "Request 320 kg quote ↗".
- New shipment (modal, close X top-right): "Step 2 of 3 · Load & vehicle" + segmented progress; section labels in small caps grey (ROUTE, LOAD DETAILS, VEHICLE TYPE, PICKUP WINDOW); route card with pickup/drop-off timeline dots; 3-up tiles for load details; selectable vehicle tiles (selected = dark border + mint fill); date-time row; sticky footer "Estimated total ₦214,600" left + "Review shipment ↗" pill right.
- Good: sticky total + CTA footer; uppercase section labels give structure in a long form; selectable tiles with price per option; CTA text includes the quantity ("Request 320 kg quote").
- Cliché: low; it is dense and specific.

### 5. Pasted 2026-12-05 at 2.10.19 AM.png: FreshLine, onboarding slide 1 (full size)
- Same as file 1 phone 2 at full resolution. Measurements (at 393pt width): photo card radius ~28, side margin ~20; top chip rail is a frosted glass bar (white 60% + blur) containing a light chip "Adeyemi Farms" and a dark chip "Grade A"; bottom rail 3 white chips with icon + value, ~40pt tall. Headline ~36pt semibold, tracking about -2%, line-height ~1.1, color #141A17. Subcopy 16pt #5E6661, centered, 2 lines. Dots: active pill 24×8 #0E5A4A, inactive 8×8 #C9CDCA. CTA 56pt tall, full pill, #06302A, white label 18pt medium with → icon. Footer link grey + "Sign in" in green #0E5A4A medium.
- Copy: "See what's ready to move today" / "Live lots from verified producers near you: graded and priced before you commit."
- Cliché: AI-generated farmer stock image, frosted chip rails.

### 6. Pasted 2026-12-05 at 2.10.38 AM.png: FreshLine, onboarding slide 3 / auth entry (full size)
- Same layout; photo of hand holding green POS terminal (Portuguese "Pagamento Efetuado" visible). Chips: "Escrow · PAY-2291" + dark "Released"; bottom "Escrow", "₦195,200", "24h".
- Headline "Get paid when it lands"; sub "Funds sit in escrow until delivery is confirmed. Nobody chases anybody."
- Dots: third active. CTAs: "Continue with Email" (dark fill, 56pt pill) + "Continue with Google" (white, 1px grey #D5D9D6 border, Google G logo) stacked with 12pt gap; "Already have an account? Sign in".
- Good: the last onboarding slide doubles as the auth gate, saving a screen. Copy has personality without slang.
- Cliché: stock photo; foreign-language POS screen shows a lack of care.

### 7. Pasted 2026-12-05 at 2.10.44 AM.png: FreshLine, home top (close-up in device frame)
- Detail of hero card: radius ~24, bg #05302A, inner decorative circles #0B4A3E (bottom-left) and #1A4535 (top-right). Label pill: outline 1px rgba(255,255,255,.2), bg rgba(255,255,255,.08), caps 13pt semibold with truck icon in lime. Big number "1,240" ~56pt bold, tight tracking, unit "kg" ~28pt same weight. Secondary text white 70%. Mini stats labels white 50% 14pt, values white 20pt semibold. Lime CTA #A8DB62 with dark-green text #0B3B33, pill, ~48pt tall.
- Payout banner: bg #EAF3DC, border #D3E5BF, radius 20, icon tile white radius 12; title 20pt semibold with ₦ glyph; sub 15pt grey; chevron right.
- Pipeline stepper: 56pt circles, 1.5px dark-green outline, pale fill #F1F5F2; completed node filled #0E5A4A with white check; connector 2px #D5D9D6.
- Greeting: avatar 56pt mint circle #E6F1DE with initials dark green; bell button 56pt white circle with hairline border.
- Good: number+unit typographic treatment worth copying for money (amount large, currency/unit smaller). Cliché: decorative circles.

### 8. Pasted 2026-12-05 at 2.10.54 AM.png: FreshLine, success screen (dark)
- Layout: full dark bg #05302A. Success badge centered at ~25%: lime circle #A6D95E ~120pt with dark outline check icon, inside a halo ring #1B3F35 ~160pt. Title "Shipment booked" ~34pt bold white; body 17pt white 70% with ID + amount inline ("₦214,600 is held in escrow until you confirm delivery."). Summary card bg #133D34 (white 6%), radius 20, 3 rows (lime line icon, grey label left, white value right), hairline dividers. Bottom: lime primary pill "Track shipment ↗" (60pt tall, dark text) + secondary pill "Back to overview" (bg #0A4237, 1px border white 10%, white text).
- Good: success screen states what happened to the money and what happens next; two clear exits. Inverted dark scheme for the moment of completion.
- Cliché: halo-check success icon is standard, but executed cleanly.

### 9. Pasted 2026-12-05 at 2.11.38 AM.png: FreshLine, 5 App Store marketing screenshots
- Layout: 5 tall panels, dark green radial-gradient bg (#0A3A2E center → #06241D edges, glow top-left). Each: 3-line headline top (~30%) in white bold ~40pt with ONE key word highlighted in a lime pill/marker (#A6D95E bg, dark text: "pocket", "graded", "believes it", "truck", "produce does"); 2-line white 75% subcopy; tilted/cropped phone mockup bottom ~60%, overlapping photo tiles (farmers, trucks) bleeding off edges.
- Screens shown in mockups: home, quality inspection (photo evidence, grade segmented selectors A/B/C, computed grade card "Grade A 92 points", Reject/Approve & seal lot), inventory, live map tracking with timeline (picked up, quality sealed, in transit, arrival), payment detail (₦195,200 in escrow, breakdown rows: produce, freight, platform fee 3%, producer receives; status timeline; Receipt + Confirm delivery).
- Copy: English, punchy, benefit-first ("Your farm gate, now in your pocket", "Inspect it once. The whole chain believes it", "No chasing. No trust gap.").
- Good: payment breakdown (gross → fees → net) and escrow status timeline are directly relevant to a ledger app. Highlighted-word headline is effective for store listing.
- Cliché: highlighter-pill-on-one-word is a 2024–25 Dribbble staple; stock/AI farmer photos.

### 10. Pasted 2026-12-05 at 2.12.23 AM.png: unnamed real-estate investment app ("Adeola House", Lagos, ₦), Financials tab + Edit-assumptions bottom sheet
- Layout (phone 1): header with outlined square-ish back button (radius 12) left, centered title + subtitle ("Victoria Island · ₦4.80B"), kebab button right; underlined text tabs (Overview, Financials, Documents, Diligence, Ris… scrolling, active = dark text + 2px green underline); segmented control Base/Upside/Downside (grey track #EFF1F0, white active thumb, radius 14); 3 KPI cards in a row (label grey 13pt, value 22pt semibold, caption grey); bar chart card "Net operating income ₦ millions" (5 bars Y1–Y5, mint #6CC4A1, last bar dark #0B6B4F, values on top, rounded top corners ~8); insight callout with dashed green border + mint bg #DDF1E7 + sparkle icon + inline link "Test this scenario"; key assumptions list (label left, value right bold, hairline dividers); sticky footer two equal buttons "Export model" (white outlined) + "Edit assumptions" (filled #0B6B4F), radius ~14 (rounded rectangle, not pill), 52pt tall.
- Phone 2: bottom sheet (radius 28 top, grab handle) over dimmed screen (scrim ~50% dark-green-grey). Title "Edit assumptions" + subtitle, "Reset" green text link + circular close. 3 sliders: label left, value pill right (mint bg, green text), green track filled, white thumb with green ring 24pt, helper reference text below ("Lagos office average 10.30%"). "Live impact" dark card (#06302A) with old value struck-through grey and new value in salmon/coral #F08C6B (negative change). Footer Cancel / Apply to model.
- Typography: grotesk (Inter-like), tabular-ish numerals in KPIs.
- Good: before/after values with strikethrough, reference benchmarks beneath sliders, scenario segmented control. Very applicable to budgeting "what-if".
- Cliché: sparkle "AI insight" icon in dashed box is a 2025 AI trope; otherwise restrained.

### 11. Pasted 2026-12-05 at 2.14.37 AM.png: PowerPay (prepaid electricity, ₦), 2 onboarding slides + home
- Layout: onboarding = logo + wordmark top center (~10%), large 3D-ish isometric outline illustration ~40% (lightning bolt / bar chart, black 1.5px outlines + lime fills), faint doodle icons scattered behind, headline centered 2 lines (~24pt semibold), 3-line grey monospace body, dots, full-width CTA at bottom ("Next" on slide 1, "Get Started" on slide 2). Only 2 slides, no Skip, no sign-in link.
- Home: pill header bar (memoji avatar, "Hello, Dapson", bell); "Prepaid Meter" label + meter number chip with copy icon; lime hero card "Available Units 258.65 kWh" with white "Topup unit" pill; 2 lime stat tiles (Average daily use 8.5 kWh, Est days left 38 days); "Recent Topups" list (provider logo, kWh, date, amount right, green "Successful"); floating black pill tab bar (active "Home" lime pill with label, other tabs icon-only white circles).
- Colors: bg #F4F4F2, primary lime #D4E77A / #DCEB8A, ink #1E1E1E, status green #3BA55C. Light.
- Typography: monospace everywhere (Space Mono / JetBrains Mono feel) for body, numbers and labels; headings in a rounded grotesk. Numbers bold mono.
- Components: CTA radius ~12, 48pt, lime fill with dark text and a subtle bottom shadow; cards radius ~16; page dots: active = lime rounded rect with outline.
- Copy: English, generic ("Fast & easy electricity payments on the go", "made easy", "anytime, anywhere").
- Good: "Est days left" metric is a nice forward-looking number (relevant to budget runway). Monospace gives tech character.
- Cliché: "Fast & easy… on the go", "made easy", memoji avatar, isometric lime 3D icon, black floating tab bar: classic Dribbble shot. Low-contrast lime CTA with dark text; monospace body hurts readability.

## Apeex Wallet set (files 12–14): crypto wallet, mascot-led brand

Shared: pure black #0F0F0F / #000 and white #FFFFFF, monochrome UI with all color carried by full-bleed illustrations. Type: neo-grotesk (Inter Display-like) regular/medium, headline Title Case, tight tracking, ~40pt, centered. Pill buttons ~56pt tall, black fill white label; secondary = white with 1px #E3E3E3 border or plain grey text link. Page indicator = 3 equal-width segment bars (~36×4, active #111133 navy-black, inactive #E6E6E6): Stories-style. Copy: English, Title Case, playful brand voice ("Go Wild with Your Wealth").

### 12. Pasted 2026-12-05 at 2.16.14 AM.png: Apeex Wallet, splash + onboarding slide 1
- Splash: black full screen, centered white blob-monkey logo mark + wordmark "Apeex Wallet" (light weight), faint diagonal light streaks bottom.
- Slide 1: white bg; illustration card ~55% height inset ~10pt with radius ~40 (follows device corner), sky-blue #5AB4F7 bg with faint globe grid, painterly/realistic capuchin monkey with crypto coin icons (BTC, ETH, SOL, USDT) as 3D-ish badges. Below: 3 segment indicator, headline "Go Wild with Your Wealth" 2 lines, black pill CTA "Create a New Wallet", text link "Import an existing wallet" grey #6B6B78.
- Good: same CTA on every slide (user can start from any slide, no Next needed); strong ownable mascot; segment bars imply short progress.
- Cliché: coin badges floating around a hero; Title Case hype headline.

### 13. Pasted 2026-12-05 at 2.16.21 AM.png: Apeex Wallet, onboarding slides 2–3
- Same template; slide 2 hot pink #FF5F8F bg with monkey hanging + green shield keyhole icon, "Smarter Security, Zero Hassle"; slide 3 mint green #2BDC90 bg with sunburst lines, monkey holding BTC coin + banana, "Swap, Stake and Explore".
- Each slide changes the illustration bg color (blue → pink → green) while UI below stays identical.
- Good: color-per-slide makes progress feel distinct with no extra UI; no subcopy at all, headline only.
- Cliché: "Zero Hassle", "Swap, Stake and Explore": generic feature-list headlines.

### 14. Pasted 2026-12-05 at 2.16.29 AM.png: Apeex Wallet, sign-up ("Welcome to Apeex") vs sign-in ("Welcome Back!")
- Layout: back chevron top-left (bare, no container); black monkey logo mark centered ~20%; H1 centered ~40pt regular; 2-line grey subcopy; large empty gap; stacked social buttons at bottom third: "Continue with Google" (black pill + color G), "Continue with Apple" (black pill + Apple logo), "Or" grey, outlined white pill "Use Secret Recovery Phrase" / "Import Secret Recovery Phrase" (navy text #1A1A40); legal line grey 14pt with "Terms of Service" and "Privacy Policy" in darker grey.
- Good: sign-up and sign-in screens are near-identical mirrors (one template, copy swapped); thumb-zone buttons; consent by continuing instead of checkbox.
- Cliché: "Your crypto journey starts here… explore Web3 your way" is boilerplate copy; big empty middle.

### 15. Pasted 2026-12-05 at 2.16.50 AM.png: Apeex Wallet, notification permission pre-prompt + "wallet ready" success
- Permission: logo + wordmark top; 3 stacked mock notification pills (light grey #F3F3F3, radius ~40, staggered widths/offsets) each with colored round avatar (blue/pink/green monkey), bold title "You received AAVE", grey sub, tiny "19m ago"; headline "Never Miss a Move" ~44pt centered, 2-line grey sub; "Skip for later" grey text ABOVE the black pill "Enable" CTA at bottom.
- Success: 3D glossy blue verified-badge (scalloped seal + white check, glassy render) ~30%; "Your wallet is Ready!" headline; sub "Your jungle, your rules. Jump in and start exploring Web3."; single black pill "Open wallet".
- Good: OS-permission pre-prompt that shows exactly what the notifications will look like; skip is offered. Reuses slide palette colors in the avatars.
- Cliché: 3D glossy verified-badge render (very common AI/Dribbble asset); "Your X is Ready!"; placing Skip above primary is unconventional but keeps the CTA thumb-anchored.

### 16. Pasted 2026-12-05 at 2.18.11 AM.png: minto (neobank, USD), 6 screens: onboarding, home, send money, savings goals, cards, activity
- Palette: pale sage bg #F1F3EA / white #FFFFFF, lime/chartreuse primary #C9F04F→#B8E33A (CTA fill, active chips, quick-action tiles), deep green #2E6B3A (accent text "Less limits.", progress bars, selected bar), ink #121212, grey #8A8A8A, positive green #2E8B47, negative red/coral arrow tile. Light.
- Typography: bold grotesk (Satoshi/General Sans-like) headings ~32pt with tight tracking; money hero 44–56pt bold with cents same size; lining figures; positive amounts "+$125.00" green, negatives "−$10.99" ink.
- Onboarding (1 slide shown, 3 dots: active short pill dark green): wordmark top, 3D glossy green coins with glass ring (~40%), two-tone headline "More life." (ink) / "Less limits." (green), grey sub, lime pill-ish CTA (radius ~16, 52pt, slight inner glow/bevel) "Let's get started", "Already a member? Log in", trust line with shield "Protected. Private. Always yours."
- Home: avatar photo + "Good morning, Alex Jordan", bell in rounded-square; total balance card (sage #EEF2E6, radius 24, centered label with chevron, $24,680.50, mint chip "+$768.40 this month"); 4 quick-action tiles (rounded square 56pt, first two lime-filled, others grey; labels below); promo banner lime with caps label "GROW AT 5% AER" pill + "Small steps. Big futures." + 3D glass piggy bank; recent activity rows (brand logo/arrow tile, title, "Music · Today, 9:12 AM", amount right); bottom tab bar flat, active tab pale-green rounded-rect highlight.
- Send money: centered recipient avatar + name + handle; "You send" $250.00 huge; currency picker "USD ⌄"; "$24,680.50 available"; "+ Add a little note" pill field; custom numeric keypad (large light digits, backspace icon); "Arrives instantly · No fees"; lime CTA "Review transfer".
- Savings goals "Your little big goals": total saved card with glass piggy; green insight banner "Good things are adding up. You've earned $34.60 this month."; savings pockets cards (icon tile in tinted square, name "Japan, here I come", sub "A little adventure fund", $3,420 of $5,000, 68%, green progress bar 6pt).
- Cards: segmented Virtual/Physical; lime gradient card with masked number; 3 round icon actions (Freeze, Show details, Settings); "Monthly spending limit $1,245.00 / $3,000.00" with progress; black pill "Add to Apple Wallet".
- Activity: month chips (Sep/Oct/Nov, active lime); "Total spent this month $2,450.80", chip "12.8% less than last month"; weekly bar chart (lime bars, selected dark green with tooltip $428, radius 8 top); "Monthly budget $749.20 left" bar; top categories (icon tile, name, "42% of your spending", amount).
- Copy: English, friendly-casual ("Your little big goals", "Rainy day, sorted", "Add a little note").
- Good: very relevant to Simpul: savings pockets with of-target + %, monthly budget remaining bar, category share %, month-over-month delta chip, numeric keypad amount entry, "available" balance shown at entry.
- Cliché: 3D glossy coins/glass piggy bank, "More life. Less limits." two-tone slogan, lime-on-sage fintech palette (heavily trending), stock headshot avatars, "Small steps. Big futures."

### 17. Pasted 2026-12-05 at 2.18.44 AM.png: GO Club (walking app), "GO Plus" paywall (from a paywall-rating showcase: "<$10K" revenue chip, "8/10" score)
- Layout: dark bg #0B0B0B fading to electric indigo/violet gradient #3A2BE0→#5B4BFF at bottom 40%. Close X in dark circle top-right; logo "GO" white + "Plus" blue #3D7BFF with orange sparkle; sub "Get the most out of your journey with GO Plus!"; 6 feature rows with yellow #F5E52A line icons + white 15pt labels; segmented Monthly/Yearly/Lifetime (dark track, grey active thumb); price card (glass, 1px violet border, radius 24) "$19.99" in yellow bold ~44pt + "/ year", footnote about local currency; toggle row "Show Family Sharing Plans"; CTA large pill white-lavender #EEEAFE with indigo text "Continue"; footer "Recurring Billing. Cancel anytime."
- Typography: rounded geometric grotesk with stylized "y" (Space Grotesk / "Darker" feel).
- Good: price legible, cancel terms visible, plan toggle up top.
- Cliché: dark-to-purple glow gradient paywall, yellow-on-black icon list, sparkle: standard paywall template. Not relevant to Simpul (no paywall planned) except the plan-period segmented control and price emphasis.

---

## SYNTHESIS

**Sources in batch:** 3 coherent case studies (FreshLine 1–9, Apeex Wallet 12–15, minto 16) plus three singles (real-estate model 10, PowerPay 11, GO Club paywall 17). Every one is a Dribbble/X showcase render, not a shipped app, so take the layout logic and treat the decoration as trend.

**Onboarding flows**
- Step count: 2 to 3 slides. FreshLine 3, Apeex 3, minto 3 (dots), PowerPay 2. Several use a splash screen first: logo centered on a dark or brand-colored background (FreshLine, Apeex).
- Slide template is nearly identical everywhere: small logo/wordmark at top, illustration block of about 40–55% of the height (often a rounded inset card with radius 28–40), a centered 2-line headline of 32–44pt, 1–2 lines of grey subcopy, a page indicator, and a full-width bottom CTA with a secondary text link under it.
- Skip/next: no reference puts "Skip" in the top-right corner. Two patterns cover all of them. (a) "Continue →" on each slide, with the last slide turning into the auth choice (FreshLine). (b) The same final CTA on every slide ("Create a New Wallet") plus a secondary link ("Import an existing wallet"), so the user can leave from any slide (Apeex). PowerPay uses the plain Next → Get Started. "Skip for now" / "Skip for later" appears only on optional setup steps and permission prompts, as grey text near the primary CTA.
- Sign-in escape hatch sits under the CTA on every slide: "Already have an account? Sign in" / "Already a member? Log in".
- Page indicators: an elongated active pill with small dots (FreshLine, minto, PowerPay), or equal segment bars in the Stories style (Apeex). Setup steps use a segmented progress bar with "2 of 3".
- Illustration styles: (1) stock/AI photography with glass data chips (FreshLine), (2) painterly mascot on a flat color that changes per slide (Apeex), (3) 3D glossy objects such as coins, piggy banks and badges (minto, Apeex success), (4) isometric outline plus fill (PowerPay). Option 3 is the most clichéd. Options 1 and 2 only work when the content is real (FreshLine's chips carry real numbers) or the mascot is ownable.
- CTA wording: "Continue", "Get Started", "Let's get started", "Create a New Wallet", "Continue with Email/Google/Apple", "Enable", "Open wallet", "Finish setup". Sentence case dominates; Apeex uses Title Case.
- Post-onboarding: FreshLine and Apeex both defer non-essential setup. FreshLine uses skippable steps plus a "Finish setting up 1 of 3" checklist card on home; Apeex shows a notification pre-prompt with a preview, then a "ready" success screen.

**Auth**
- Social-first: Google (plus Apple on iOS) as full-width pills; email as the dark primary (FreshLine) or a secondary recovery option (Apeex). Sign-up and sign-in screens are mirror templates. Consent is either a checkbox (FreshLine) or a "By continuing, you agree…" line (Apeex).
- Sign-up form (FreshLine): labels above the inputs, 48pt fields with radius about 12 and a 1px grey border, a 2px dark-green border on focus, an inline "Show" on the password field, and a radio-card role picker.

**Colors**
- The dominant family is green. Deep forest #06302A–#0B6B4F as primary with a lime accent #A6D95E–#C9F04F (FreshLine, minto, real-estate, PowerPay). Supporting colors: an off-white or sage background (#F1F3EA–#F7F8F7), white cards, and a pale mint #E6F1DE–#EAF3DC for info and positive banners.
- Monochrome black/white with color only inside illustrations (Apeex). The paywall uses dark plus an indigo glow.
- Semantics: green for positive and success, coral/salmon for negative deltas (#F08C6B in the live-impact card), amber for warning (grade B, defect, loading), soft blue for in-progress.
- Hero summary cards: either a dark-green card with white text and a lime CTA (FreshLine) or a light sage card with an ink number (minto).

**Typography**
- Neo-grotesk throughout (Inter Display, Satoshi or General Sans feel), with semibold/bold headings, negative tracking and line-height around 1.1. Body is 14–16pt in grey #5E6661–#8A8A8A. PowerPay's monospace body is the outlier and reads poorly.
- Money and number pattern: a huge bold figure (44–56pt) with a smaller unit or suffix ("1,240 kg", "$19.99 / year", "$1,245.00 / $3,000.00"), grouped thousands, the ₦/$ symbol attached, a "+$768.40 this month" delta chip under the hero, and amounts right-aligned in lists.

**Shape, radius, spacing**
- Buttons are mostly full pills at 52–60pt height. Exceptions: the real-estate app and minto use rounded rectangles at radius 14–16. Primary is a solid dark or lime fill; secondary is white with a 1px border. Paired footer buttons split 50/50 or 1:2.
- Cards use radius 16–24. Hero cards and photo cards go up to 24–40, bottom sheets 28, inputs and icon tiles 12, chips and pills full.
- Screen side margin is about 20–24pt. Gap between cards is 12pt. Sections are spaced 24–32pt apart, with a semibold section title plus a "See all" link on the right.
- Icons are thin outline icons at 1.5px (Lucide/Phosphor), placed in tinted circles or rounded squares of 40–56pt.
- Navigation: a 4-tab bottom bar where the active tab gets a pale tinted pill behind icon and label. It is either floating with a margin (FreshLine, PowerPay) or flat (minto).

**Patterns worth carrying into Simpul:** designing empty and filled states side by side; dashed-border empty states with one action; a setup checklist card on home; skippable optional steps with "N of 3"; a trust note at money steps; a success screen that states where the money went and what happens next; a gross → fees → net breakdown; savings pockets showing "$X of $Y" with % and a bar; a "budget left" bar; month chips with a delta chip; numeric keypad amount entry that shows the available balance; before/after values with strikethrough for what-if edits; a sticky footer that holds the total and the CTA.

**Clichés to avoid:** 3D glossy coins, piggy banks and verified badges; AI stock photos (FreshLine's Portuguese POS screen); glass chip rails; decorative translucent circles on hero cards; a highlighter pill on one headline word; a sparkle "AI insight" icon; "Fast & easy… on the go", "made easy", "Zero Hassle", "journey starts here", "More life. Less limits."; lime-on-sage as an unexamined default; memoji or stock headshots.
