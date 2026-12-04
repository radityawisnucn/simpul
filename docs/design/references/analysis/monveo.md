# Monveo reference analysis (25 screenshots)

Source: `docs/design/references/monveo/` (iPhone, 1320x2868, all dark mode, captured 4 Dec 2026, app v1.1.3.12).
Not captured: the Home tab itself, the budget screen, the category/wallet picker sheets, the voice result/draft, the transfer flow, and settings. Statements about those come from indirect evidence (changelog, paywall, onboarding copy) and are marked "inferred".

## 1. Screen-by-screen index

| File | Screen type | What it shows |
| --- | --- | --- |
| IMG_4350 | Welcome / sign-in | Carousel slide 1 of 5: an animated voice ring with a sample chip "Bought a coffee for $4 using cash." Bottom sheet: "Welcome to Monveo", claim "record in under 5 seconds with AI voice and smart receipt scanning". Actions: Continue with Google, Continue with Apple, "Continue without an account (Your data stay on your device.)". |
| IMG_4351 | Onboarding step 1 (progress about 33%) | "Hi Raditya, beri nama Space pertamamu." A Space is a separate ledger (personal, side job, business). Fields: avatar with monogram "RS" and camera badge, Space name, Bahasa (Bahasa Indonesia), Currency (IDR). CTA Lanjut. |
| IMG_4352 | Onboarding step 2 (about 50%) | "Apa yang mau kamu catat?" Three tracking modes as radio rows: Pengeluaran saja (expenses only); Pemasukan & Pengeluaran (cashflow, wallet, budget, transfer); Full Net Worth (assets, debt, financial health), tagged "Top pick" and selected. Each has an info icon. Back + Lanjut. |
| IMG_4353 | Onboarding step 3 (about 66%) | "Pilih kategorimu." Expense/Income segmented control; multi-select chips with emoji (Kopi, Belanja bahan makanan, Transportasi, Sewa, Tagihan, Belanja, Kesehatan, Makan di luar, Langganan, Perjalanan, Pendidikan, Keluarga, Bensin, Gym, Hadiah, Asuransi, Rumah, Hiburan). Selected chips get a tinted colored border (teal, blue, purple). Several chips use a generic sparkle emoji placeholder. |
| IMG_4354 | Category appearance sheet: Warna | Big preview tile (rounded square, color fill, emoji). Tabs Warna / Ikon / Emoji. "Warna custom #65717C" row + 30-swatch palette grid (6x5). CTA Terapkan. |
| IMG_4355 | Category appearance sheet: Ikon | Search "Cari ikon", color dot, grid of outline line icons (Tabler-style) in rounded-square tiles: food, drink, transport, shopping, receipts, entertainment. |
| IMG_4356 | Category appearance sheet: Emoji | Search "Cari emoji", grid of Apple emoji (coffee, plate, car, bags, receipt, money, bank, card, coin, bitcoin, chart, food). Selected tile turns white. |
| IMG_4357 | Paywall "Monveo Pro" | Full-bleed stock-style photo (man with open arms, doves, suitcase), laurel "Rating Global 4.3, 27k+ users", headline "Perjalanan menuju kebebasan finansial dimulai di sini." Countdown "Promo terbatas · Paket tahunan 3 hari 23:59:45". Plans Rp 29ribu Bulanan / Rp 199ribu Tahunan "Hemat 43%". Pro list: web access + advanced analytics + financial health insight; unlimited voice, receipt scan, statement import, wallets, categories, assets; cloud + media sync; multi space, shared space, collaboration. Testimonial carousel. CTA "Gabung Perjalanan Ini". Footer: privacy, terms, restore purchase. |
| IMG_4358 | Input help modal over the capture sheet | "Cara input transaksi": 1 Voice, 2 Apple Shortcuts (monveo://voice deep link, Scanner shortcut) + "Tambah shortcut" button, 3 Scan/Foto (reads merchant, amount, date, source), 4 Attach (gallery screenshot to draft), 5 Share (share sheet from another app), 6 Input Manual. CTA "Oke, mengerti". Behind: bottom buttons Tambah Manual / Scan atau Lampirkan. |
| IMG_4359 | Capture sheet: voice (default from +) | Dismissible tip: separate several transactions with "dan", e.g. "kopi 20 ribu dan parkir 5 ribu". Dashed circle "Ketuk untuk mulai". Language pill "ID" with mic. Bottom: Tambah Manual, Scan atau Lampirkan. |
| IMG_4360 | Manual add: expense | Segmented Pemasukan / Pengeluaran (with 3D plus/minus emoji-like icons). Large centered amount "Rp 0". Fields: Nama transaksi, category dropdown (Coffee), Wallet dropdown. Date segmented: Hari ini / Pilih tanggal / Recurring; shows "12.57 - Jum, 04 Des 2026". Disabled Simpan (grey). No custom keypad visible (system keyboard implied). |
| IMG_4361 | Manual add: income | Same form, category "Uang saku". Extra card "Tautkan ke goal: Simpan income ini lalu sisihkan ke goal." |
| IMG_4362 | Manual add: income + recurring | Photo-attach button next to the name. Recurring selected: Tanggal mulai (date-time), Frekuensi (Harian dropdown). Goal link card stays. |
| IMG_4363 | Manual add: expense + recurring | Same as 4362 for expense; no goal card. |
| IMG_4364 | Insights sheet: Ringkasan | Tabs Ringkasan / Analitik / Habit. "Financial Health" ring gauge 69/100 (yellow arc), badge "Cukup", "Periode: Periode ini", verdict sentence and hint. Indikator list: Kebiasaan Menabung (Data belum cukup), Arus Kas (Data belum cukup), Net Worth "Positif", badge "Sehat", "Net worth saat ini: Rp 4,091,000", target "Aset melebihi utang". |
| IMG_4365 | Insights sheet: Analitik | "Angka kunci" with period selector "Periode Saya" (custom period), prev/next arrows "1 - 31 Des 2026 / Periode ini". Toggle "Bandingkan dengan periode sebelumnya vs 1 - 30 Nov 2026". Area/line chart (y 0/50k/100k, x 1 Des/16 Des/31 Des, coral line, dashed gridlines). 2x2+1 stat grid with delta chips: Pemasukan, Pengeluaran, Arus kas, Transaksi count, Pengeluaran per hari. Then "Kategori" section (cut off). |
| IMG_4366 | Insights sheet: Habit | "Streak mencatat": Streak 0 hari, Terbaik 0 hari, Di Monveo 1 hari. "Aktivitas mencatat" month calendar heatmap (Des 2026, Mon-first, today outlined), legend Sedikit to Banyak in 4 green steps, "Hari aktif: 0 · Catatan: 0". |
| IMG_4367 | Transactions tab (History), empty | "Filter cepat": search + filter button. "Periode ini" card with overflow menu; empty state: plus tile, "Belum ada transaksi", hint (voice, receipt, manual), CTA "Tambah transaksi". Bottom nav visible: floating pill with 4 icons (Home, History, Wallet/Card, Reports pie) + separate round + button. |
| IMG_4368 | Wallets tab | "Saldo wallet Rp 4,091,000" with eye (hide balance) and overflow. "Wallet" card with transfer and add buttons. Stacked Apple Wallet-style gradient cards: Superbank Rp 3,350,000, Jago Rp 670,000, Gopay Rp 59,000, Cash Rp 12,000, Seabank Rp 0, Shopeepay Rp 0; type label "E-wallet" at bottom of the last expanded card. Icons are generic emoji (bank building, phone, cash), color by type (blue = bank, teal = e-wallet, orange = cash). |
| IMG_4369 | Add investment sheet | Segmented Harga auto / Manual. Tipe investasi (Kripto). Cari ticker (BTC). Asset tile, Aset terpilih BTC/IDR, Nominal investasi Rp 0, Harga beli rata-rata 950,503,000 (editable), Harga terakhir Rp 950,503,000, Estimasi didapat (cut). CTA Tambah investasi. |
| IMG_4370 | What's new sheet | "Apa yang baru" Versi 1.1.3.12; "Lihat 38 pembaruan sebelumnya" accordion. Notes mention: Resolusi 2027 coin event (collect 7 coins by logging consecutive days, coins at top of Home), shareable coin receipt, AI Assistant in Home shortcut row, onboarding animation, dark theme default. |
| IMG_4372 | Coin / achievement sheet | 3D bronze "Starter" coin (carousel, next coin peeking), "Berikutnya" chip. Progress bars: Streak harian 1/3 hari (red fill), Transaksi tercatat 8/10 (green fill). "Streak kamu": Sekarang 1 hari, Terbaik 1 hari, Tercatat 8 transaksi. "Cara kerja" accordion. CTA Bagikan. |
| IMG_4374 | Consultation marketplace | "Pesan Konsultasi": cards of certified planners (CFP, CSA, QWP, WMI), rating "Baru", languages, 1 jam, Rp249.000 / Rp300.000. |
| IMG_4376 | Recurring list | Header with back + title "Transaksi recurring". Empty state. "Langganan populer" presets with official brand logos: Netflix, Spotify, YouTube Premium, Disney+, Prime Video, iCloud+, Google One; each "Bulanan · Lainnya" with + button. CTA Tambah recurring. |
| IMG_4377 | Notifications / reminders sheet | Tabs Notifikasi / Reminder. Empty state "Belum ada reminder" (payment, bill, or to-log reminders). CTA Tambah reminder. |

## 2. Feature map

- Navigation: floating bottom pill with 4 icon-only tabs (Home, History/Transactions, Wallets, Reports) plus a detached circular "+" FAB on the right. No labels on tabs. Most secondary screens are bottom sheets with grabber + round X (insights, capture, recurring, reminders, coins, consultation, changelog).
- Spaces: multiple ledgers (personal, side job, business); multi/shared space is Pro.
- Onboarding: social sign-in or local-only mode; Space name + language + currency; tracking mode (expenses only, cashflow, full net worth); category starter pack chips.
- Home (inferred, not captured): coin counter top corner, shortcut row with AI Assistant.
- Add transaction: "+" opens voice capture first (tap circle, language pill, multi-transaction via "dan"). Secondary: Tambah Manual, Scan atau Lampirkan (camera/gallery). Also Apple Shortcuts deep link, iOS share sheet. Manual form: type toggle, large amount, name, category dropdown, wallet dropdown, date (today / pick / recurring with start + frequency), photo attachment, income can be linked to a goal. No custom keypad seen.
- Categories: expense/income, color (30 swatches + custom hex), outline icon set or emoji, search.
- Wallets: total with hide toggle, stacked gradient cards per wallet with balance, transfer button, add button, wallet types (bank, e-wallet, cash).
- Investments: crypto (and likely stocks) with ticker search, auto price, average buy price, manual mode.
- Budgets: only mentioned in onboarding copy and paywall; not captured.
- Periods: "Periode Saya" custom period (testimonial praises custom date period); prev/next period navigation; compare vs previous period.
- Recurring: Daily/... frequency from the add form; recurring list with subscription presets (brand logos).
- Reminders + notifications inbox.
- Reports: Financial Health score 0-100 with indicators (saving habit, cashflow, net worth), Analitik (line chart, key numbers with % delta, categories), Habit (streaks, calendar heatmap).
- Gamification: coins for streak + count, shareable "coin receipt", seasonal events.
- Monetization: Pro subscription (Rp 29k/month, Rp 199k/year) with countdown promo; paid consultations with planners.
- Misc: in-app changelog, web access (Pro), cloud sync (Pro), statement import (Pro).

## 3. Visual system (estimated)

- Mode: dark by default (changelog says app starts dark). No light screens captured.
- Colors:
  - App background: near-black #0A0A0B.
  - Sheet background: #1A1A1C.
  - Outer card/section: #262628; inner card (inset): #1C1C1E; input/pill fill: #2E2F35.
  - Hairline separators: #2C2C2E.
  - Text primary #F5F5F7; secondary #9A9AA0; tertiary/placeholder #5E5E66.
  - Primary CTA: off-white #F7F7F7 fill with near-black text #1C1C1E (inverted button); disabled CTA grey #7A7A7A with dark grey text.
  - Income: green via 3D plus emoji (~#2E8B3A); expense: red via 3D minus bar (~#C0262D). Chart expense line coral #F87171.
  - Status: health yellow #FBBF24 ("Cukup"), green #34D399 ("Sehat"), streak flame #F87171, trophy amber #F59E0B, heatmap greens #1F4D3A to #34D399.
  - Wallet gradients: bank blue #5B8DEF to #2B6CD0; e-wallet teal #2A9D8F to #0B4D45; cash orange #F5B061 to #D9621A.
- Typography: geometric humanist sans, very likely Plus Jakarta Sans. Large onboarding titles ~32pt regular/medium (not bold), section labels ~17pt in secondary grey, amounts in regular weight (not bold), amount on add screen ~40pt grey placeholder. Little weight contrast; hierarchy by size and grey level.
- Radius: very round. Outer cards ~28-32pt, inner cards ~24pt, inputs/buttons fully pill-shaped (~32pt on 64pt height), icon tiles ~20pt squircles, sheets ~40pt top corners.
- Card style: "card in a card" nesting: a lighter outer container with a grey caption label at top, and a darker inset panel holding content. No shadows, no borders except subtle 1pt inner rim on inset panels.
- Icons: thin outline (Tabler/Lucide-like) for UI and category icons; Apple emoji and 3D glossy emoji-like glyphs for categories, wallets, income/expense markers; 3D rendered coins.
- Charts: minimal area/line with dashed gridlines, abbreviated y labels (50k, 100k), 3 x labels; donut gauge for score; calendar heatmap with 5-step green legend.
- Money format: "Rp 4,091,000" (space after Rp, comma thousands, en-US style) in wallets, health, investment; "Rp249.000" (no space, dot thousands, id-ID) in consultations; "Rp 29ribu" in paywall; chart axis "50k". Inconsistent. Indonesian convention is dot thousands.
- Dates: "12.57 - Jum, 04 Des 2026" (Indonesian abbreviations, dot time separator), "1 - 31 Des 2026".

## 4. Comparison vs Simpul

| Area | Monveo has | Simpul has | Gap / idea to borrow |
| --- | --- | --- | --- |
| Accounts | Wallets with types (bank, e-wallet, cash), total + hide balance, transfer | Rekening, double-entry, IDR/USD | Borrow: hide-balance eye on totals; account type grouping; transfer shortcut on accounts screen. |
| Envelopes | None seen (budget only via onboarding copy) | Amplop × Rekening cell model, Dana Bebas | Simpul's core differentiator; no reference here. Keep it central. |
| Budget periods | "Periode Saya" custom period, prev/next nav, compare vs previous | Periods tied to payday | Borrow: period stepper header and "compare with previous period" toggle; per-day spend metric. |
| Transaction entry | Voice (AI, multi-item via "dan"), receipt scan, share sheet, Shortcuts, manual | Manual (journal-backed) | Idea (later, post-MVP, ADR needed): share-sheet/receipt draft. Voice/LLM parsing is out of scope for now. Borrow: "Hari ini / Pilih tanggal / Recurring" segmented date control and big amount header. |
| Recurring & bills | Frequency on add form, list, subscription presets, reminders | Bills & recurring | Borrow: preset list of common subscriptions (without logos, use monograms), reminder tab. |
| Wealth | Full Net Worth mode, investments with ticker + auto price, avg buy price | Wealth/net worth, IDR/USD | Borrow: avg buy price vs last price fields; manual vs auto price toggle. Auto price needs a data source + ADR. |
| Goals | Income can be linked to a goal at entry | Envelopes can play the goal role | Idea: "allocate this income now" step after income entry, mapping to Dana Bebas allocation. |
| Insights | Financial Health score, indicators, analytics, habit heatmap | Reports (spec) | Borrow: indicators with "Data belum cukup" honest empty states; logging heatmap is cheap and motivating. Treat a single 0-100 score with caution. |
| Onboarding | Space + language + currency, tracking-mode choice, starter categories | Spec onboarding | Borrow: starter chips for envelopes; language + currency on first step. Tracking-mode choice could map to "simple / envelopes / full wealth" but adds branching. |
| Categories | Color + icon + emoji, custom hex | Envelope appearance | Borrow: color + outline icon picker; keep emoji optional. |
| Member cards | Not present | Member/loyalty cards | Simpul-only. |
| Spaces/sharing | Multi space, shared space (Pro) | Single user | Not needed now. |
| Offline | "Continue without account, data stays on device" | Server-backed API | Note: users value a no-account start; out of scope with current architecture. |

Do NOT copy:
- Official brand logos (Netflix, Spotify, Disney+, banks via emoji) on subscriptions: violates Simpul's "no official logos, colored monograms" rule and is a trademark risk.
- Paywall with stock-photo hero, fake-urgency countdown ("3 hari 23:59:45"), and rating laurels: manipulative pattern, off-brand for a personal tool.
- Gamified coins, streak pressure and seasonal events: noise for a ledger app; streaks punish missed days and push low-quality entries.
- Paid planner consultation marketplace: unrelated scope, regulatory exposure (financial advice).
- Mixed money formats (comma vs dot, "ribu", "k"): Simpul must format IDR with dot thousands consistently from int64 minor units.
- Single Financial Health score as the headline: opaque formula, shows 69 "Cukup" with "data belum cukup" for two of three indicators, which is misleading.
- 3D glossy emoji as semantic markers for income/expense: low contrast on dark, not accessible, ambiguous at small size.
- Icon-only bottom nav without labels: weak discoverability and accessibility.
- Voice-first default on "+": forces an extra tap for the most common manual case and depends on an LLM backend.

## 5. UX strengths and weaknesses

Strengths
- Capture is fast and has many entry points (voice, scan, share, Shortcuts, manual); the help modal explains them in one place.
- Manual form is short: type, amount, name, category, wallet, date. Recurring is inline, not a separate flow.
- Onboarding personalizes the app (tracking depth, starter categories) and says "can change later".
- Honest empty states with a clear next action ("Belum ada transaksi" + button, "Data belum cukup").
- Analytics period stepper + compare toggle is clean; delta chips on stat tiles.
- Calendar heatmap gives visible logging feedback.
- Wallet stack makes balances scannable; hide-balance toggle protects privacy in public.
- Consistent component kit: pill inputs, segmented controls, sheets with grabber + X.

Weaknesses
- Almost everything is a bottom sheet; deep sheets (insights with 3 tabs, long scroll) lose context and back navigation.
- Icon-only tab bar, no labels.
- Low contrast: grey-on-grey secondary text (#9A9AA0 on #262628 is fine, but placeholder #5E5E66 on #2E2F35 is below 3:1); disabled Simpan barely distinct.
- No custom numeric keypad; amount entry relies on system keyboard; "Rp 0" placeholder is grey and off-center.
- Inconsistent number formatting across screens.
- Category picker in the form is a plain dropdown; no recent/frequent categories.
- Monetization surfaces (paywall, consultations, coins) compete with the core task.
- Financial Health score shown with insufficient data.
- Generic sparkle emoji used as fallback icon for many categories looks unfinished.
