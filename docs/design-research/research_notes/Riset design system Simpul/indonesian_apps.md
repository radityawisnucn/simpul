# Indonesian digital banking and money apps: competitive UX notes for Simpul (2024–2026)

Research date: 2026-12-04. Method: web search plus fetches of official pages, App Store (ID) listings, Indonesian tech/finance press. Several official pages (jago.com blog, bisnis.com) returned HTTP 403 to automated fetch, so some Jago details come from search-result snippets and secondary press. No Reddit threads surfaced in searches. Mobbin was not accessible. App Store review samples visible to the fetcher were small (about 4–10 reviews each), so review themes are indicative only.

## 1. Pockets/envelopes: how Jago, Superbank, blu, Jenius and SeaBank structure "money in buckets"

### Takeaway
Pockets are now the mainstream mental model in Indonesian digital banking: Jago (up to 60 Kantong, typed as Bayar/Nabung/Bersama/Arisan), blu (20 savings pockets plus group "patungan"), Superbank (up to 8 Saku, each with its own account number) and Jenius (up to 3 Flexi Saver). Shared pockets are a growth driver, led by Gen Z and millennials. SeaBank is the outlier with no pocket feature advertised. Indonesian users already understand "Kantong/Saku" well, which makes Simpul's Amplop easy to explain, but none of these apps offer a true envelope budget across several accounts (account × envelope cells). That is Simpul's gap to fill.

### Cited Findings
**Bank Jago: Kantong**
- One account can open up to 60 Kantong (data from 2024; early 2021 reports said 40) — [Bisnis.com 2024 via search snippet](https://finansial.bisnis.com/read/20240509/90/1764030/mengenal-kantong-fitur-bank-jago-bisnis-hingga-liburan); App Store listing also says "up to 60 accounts" — [App Store ID: Jago](https://apps.apple.com/ID/app/id1539402234?mt=8)
- Kantong types named in press: **Kantong Bayar** (linked to the Visa debit card for daily spending), **Kantong Nabung** (savings target, progress tracking, auto-budgeting), **Kantong Bersama** (shared), **Kantong Arisan** (scheduled contributions, automatic draw, funds withdrawable only by the winner in turn) — [SWA, 2026](https://swa.co.id/read/468855/bank-jago-genjot-kantong-bersama-tumbuh-87-dominan-gen-zmilenial)
- Kantong Bersama count grew 87% YoY to Dec 2025; about 85% of its users are aged 20–34; total Kantong created reached nearly 40 million by end of 2025, about 9.5 million new per year; Kantong Arisan is in the top 5 shared-pocket types and its nominal value grew 69% YoY — [SWA, 2026](https://swa.co.id/read/468855/bank-jago-genjot-kantong-bersama-tumbuh-87-dominan-gen-zmilenial); [Bisnis.com Jan 2026](https://finansial.bisnis.com/read/20260130/90/1948546/gen-z-dan-milenial-dominasi-pengguna-kantong-bersama-bank-jago)
- Kantong Bersama is positioned on **transparency**: all members can see contents at any time. Users increasingly name pockets by purpose (emergency fund, daily expenses, household) — [SWA, 2026](https://swa.co.id/read/468855/bank-jago-genjot-kantong-bersama-tumbuh-87-dominan-gen-zmilenial)
- Jago has a blog post on personalizing the account and Kantong (nickname, profile picture). The fetch was blocked; per search snippet it does not mention per-pocket colour/image options — [Jago blog (403 to fetch)](https://www.jago.com/en/blog/personalization-jago-account-pockets-application)
- Third-party reviews single out Kantong as Jago's signature feature for separating savings from spending — [GoodStats](https://data.goodstats.id/statistic/seabank-pimpin-pasar-perbankan-digital-bank-jago-dan-blu-by-bca-susul-dengan-tingkat-konversi-tinggi-e60p0); [GNFI 2025](https://www.goodnewsfromindonesia.id/2025/08/20/kenali-5-bank-digital-terbaik-di-indonesia-2025-lengkap-dengan-fitur-unggulan)

**Superbank: Saku and Celengan**
- Up to 8 Saku; each Saku has its own account number, so other banks can transfer into it directly — [Mojok](https://mojok.co/terminal/superbank-bank-digital-dengan-4-kelebihan-dan-kekurangan/)
- Saku is framed for "hobbies, trips, or daily needs" with 5% p.a.; **Celengan** auto-saves through round-ups or a fixed daily debit of Rp1.000–Rp50.000, "breaks" automatically at Rp5.000.000 or early without penalty, 10% p.a.; the Celengan mascot/assistant is called "Celi" — [App Store ID: Superbank](https://apps.apple.com/id/app/superbank-save-borrow-grow/id6444720285); [Kontan](https://keuangan.kontan.co.id/news/rilis-tabungan-baru-celengan-by-superbank-tawarkan-bunga-hingga-10-per-tahun); [Gizmologi](https://gizmologi.id/news/fintech/celengan-by-superbank-gen-z/)
- A user review asks for the ability to **rename and delete Saku**, which suggests pocket management was limited at the time of the review — [App Store ID: Superbank](https://apps.apple.com/id/app/superbank-save-borrow-grow/id6444720285)

**blu by BCA Digital: bluSaving and bluGether**
- bluSaving splits savings into separate pots: 10 in 2021, 20 from 2022 onward (current listing: 20 pockets) — [SWA 2022](https://swa.co.id/swa/trends/management/blu-by-bca-digital-sudah-luncurkan-15-inovasi-fitur-di-2022); [App Store ID: blu](https://apps.apple.com/id/app/blu-by-bca-digital/id1550237185?l=id)
- bluGether is group saving ("patungan"); sources conflict on member cap: up to 99 friends (press) vs up to 50 people (current App Store listing). Described as working like a "rekening bendahara" (treasurer account) — [search summary of blu press](https://finance.detik.com/moneter/d-8597834/blu-by-bca-digital-seni-menabung-santai-untuk-generasi-muda-nikmati-hidup); contradicted by [App Store ID: blu](https://apps.apple.com/id/app/blu-by-bca-digital/id1550237185?l=id)
- Recent additions listed: Money Lock, bluGenie, blu for Teens (from age 10), gold, mutual funds, QRIS Tap — [App Store ID: blu](https://apps.apple.com/id/app/blu-by-bca-digital/id1550237185?l=id)

**Jenius (SMBC Indonesia): Flexi Saver, Dream Saver, Moneytory**
- Flexi Saver: up to 3 savings, up to 5% p.a. tiered/progressive from 28 June 2024 (previously 2.5%); SMBC blog still says 2.5%, so sources conflict — [Jenius FAQ](https://www.jenius.com/en/faq/tabungan-investasi/flexi-saver); [SMBCI blog](https://www.smbci.com/id/berita-media/blog/Lifestyle/jenius-dari-smbc-indonesia-menggali-fiturdan-kelebihan-platform-finansial-modern)
- Moneytory (launched June 2020) auto-records spending from Active Balance and cards into categories; unmatched transactions go to **"Belum Terkategori"** for the user to fix; home shows total income/expense plus a category percentage diagram and a spending trend by date; Overview = Income, Expense, Net Income by week, month or 3 months — [Gizmologi 2020](https://gizmologi.id/apps/jenius-rilis-moneytory/); [Kontan 2020](https://keuangan.kontan.co.id/news/bantu-nasabah-jaga-cash-flow-jenius-luncurkan-fitur-moneytory?page=2); [Jenius FAQ](https://www.jenius.com/en/faq/mengenal-jenius/moneytory)
- Navigation drift: 2020 articles put Moneytory on Home; the current FAQ places it under Wealth tab, "Insights for You" / "Financial Tracker" — [Jenius FAQ](https://www.jenius.com/en/faq/moneytory)

**SeaBank**
- The App Store listing advertises no pocket/sub-account feature, only Tabungan and Deposito. Users have requested a "Hide Saldo" option (2021 review) and flexible savings — [App Store ID: SeaBank](https://apps.apple.com/id/app/seabank/id1525477806)

### Inferences
- "Kantong" (Jago) and "Saku" (Superbank) are the dominant Indonesian words for pockets. "Amplop" is distinct and carries the "envelope budgeting" meaning, which suits Simpul, but the onboarding should bridge it: "Amplop itu seperti Kantong, tapi bisa berisi uang dari beberapa Rekening."
- Typed pockets (Bayar vs Nabung) map well onto Simpul envelope kinds (spending vs goal/sinking fund). Giving envelopes a type with distinct affordances (progress bar for goals, remaining-this-period for spending) is a proven pattern.
- Goal progress, auto-fill ("auto-budgeting"), and round-up/daily auto-save are the most marketed pocket behaviours. Simpul could borrow auto-fill rules per period (e.g. "isi Rp500.000 tiap gajian") from Dana Bebas.
- Shared pockets are a big growth vector (Kantong Bersama, bluGether, Kantong Arisan). Simpul's member cards could borrow the "transparency" framing, but shared budgets are out of scope unless the spec adds them.
- Uncategorized inbox ("Belum Terkategori") is a good pattern for Simpul when imported/recurring transactions lack an envelope: route them to Dana Bebas or an "Belum diamplopkan" queue.
- Friction to avoid: Superbank users asking to rename/delete Saku implies pockets must be fully editable, archivable and deletable from day one.

### Gaps
- Jago Kantong creation flow, colour/icon/photo options and the move-money gesture (drag vs form) could not be verified; the jago.com help/blog pages blocked automated fetches. Needs manual check in-app or via screenshots (Mobbin/App Store screenshots).
- Superbank home layout details beyond release notes ("A brand new homepage that looks so sleek", "Cleaner visuals, smoother flow") were not found.
- Exact current bluGether member cap (50 vs 99) unresolved.

## 2. Visual identity, balance display, number formatting and copy tone

### Takeaway
All apps reviewed use casual Indonesian with "kamu" and a branded nickname for the user (Jago: "Jagoan"/"Kakak", blu: "Sobatblu", Superbank: "Super Friend"). Formal "Anda" was not observed in any consumer listing sampled. Indonesian number format uses "Rp" with no space in most press copy and "." thousand separators, plus "ribu/juta" abbreviations in compact contexts. Hard sourcing on colour palettes and typography is thin; most of the palette notes below are unverified.

### Cited Findings
- Jago developer replies address users as "Jagoan" and "Kakak" with "kamu"; friendly, informal — [App Store ID: Jago](https://apps.apple.com/ID/app/id1539402234?mt=8)
- blu copy is casual and energetic with Gen Z slang; users are "kamu" and "Sobatblu" — [App Store ID: blu](https://apps.apple.com/id/app/blu-by-bca-digital/id1550237185?l=id)
- Superbank uses "kamu" and "Super Friend" — [App Store ID: Superbank](https://apps.apple.com/id/app/superbank-save-borrow-grow/id6444720285)
- SeaBank description uses "kamu", tagline "Simpel, Untung, untuk Semua!" — [App Store ID: SeaBank](https://apps.apple.com/id/app/seabank/id1525477806)
- Finku developer replies in Indonesian use "kamu" — [App Store ID: Finku](https://apps.apple.com/id/app/finku-budget-money-manager/id1587320325)
- Price formatting in Indonesian listings: "Rp 29.500", "Rp 15ribu", "Rp 230ribu" (Finku in-app purchases) — [App Store ID: Finku](https://apps.apple.com/id/app/finku-budget-money-manager/id1587320325); press copy uses "Rp1.000 hingga Rp50.000", "Rp5.000.000", "Rp30.000.000" — [Kontan](https://keuangan.kontan.co.id/news/rilis-tabungan-baru-celengan-by-superbank-tawarkan-bunga-hingga-10-per-tahun); [App Store ID: SeaBank](https://apps.apple.com/id/app/seabank/id1525477806)
- Balance hiding: SeaBank users requested "Hide Saldo" (2021) — [App Store ID: SeaBank](https://apps.apple.com/id/app/seabank/id1525477806). This shows Indonesian users expect an eye toggle for balances.
- Jago brand orange approximated as **#FDAF27** in a student UX case study (Skilvul challenge, not official); the same author could not confirm Jago's typeface — [Medium UX case studies on Jago Last Wish, via search](https://medium.com/@jrizkiii/ux-case-study-designing-digital-life-insurance-called-jago-last-wish-by-bank-jago-67f9b9037dad) **(unverified, non-official)**
- Superbank was renamed from Bank Fama in Feb 2023 under Emtek; backed by Grab, Emtek, Singtel, KakaoBank; broad launch June 2024 with in-Grab account opening — [DailySocial](https://en.dailysocial.id/post/bank-fama-changed-its-name-to-superbank); [CNBC Indonesia](https://www.cnbcindonesia.com/market/20240619124000-17-547443/superbank-milik-emtek-resmi-meluncur-tawarkan-bunga-tabungan-6); [itnews Asia](https://www.itnews.asia/news/indonesias-bank-fama-rebranded-as-superbank-in-digital-push-591170). No source found describing its palette or type.

### Inferences
- Simpul should use "kamu" in Indonesian copy; "Anda" would read as a legacy-bank tone next to every competitor. Avoid a branded user nickname unless the owner wants personality; it is a common but optional pattern.
- Formatting rule for Simpul (IDR exponent 0): "Rp" + dot thousands, no decimals (e.g. "Rp1.250.000"). For tight spaces (charts, chips), use "Rp1,2 jt"/"Rp250 rb" (comma as decimal separator in id-ID). The space after "Rp" is inconsistent across sources; pick one (intl `NumberFormat.currency(locale: 'id_ID')` yields "Rp" followed by a non-breaking space by default; verify in Flutter).
- Provide a global hide-balance eye toggle on the home/total; it is an explicit user request in this market.

### Gaps
- Official palettes and typefaces for Jago, Superbank, blu, SeaBank, Jenius were not found in any primary source. From general knowledge (UNVERIFIED): Jago = warm orange/yellow with rounded illustration; blu = light/cyan blue; SeaBank = orange; Jenius = cyan/teal blue; Superbank = purple-ish. Verify via App Store screenshots or brand pages before citing.
- No published design-system or brand case study from Jago, Superbank, blu or SeaBank design teams was found. Medium results for "Bank Jago UX" are almost entirely student "Jago Last Wish" challenge projects (Skilvul), not company work — [example](https://uxplanet.org/ux-case-study-jago-last-wish-life-insurance-feature-by-bank-jago-6a2dd2cf8ef8).

## 3. Navigation, home layout, onboarding, transaction history and insights

### Takeaway
Primary-source detail on tab bars and home layouts was scarce. What is documented: onboarding speed is a headline selling point (SeaBank "about 3 minutes"), insights live in a separate tab rather than on home (Jenius moved Moneytory from Home into Wealth/Insights), and category donut charts plus a trend line are the standard insight visual (Jenius, Finku).

### Cited Findings
- SeaBank account opening "about 3 minutes" is in the listing description; reviewers praise fast, simple opening — [App Store ID: SeaBank](https://apps.apple.com/id/app/seabank/id1525477806)
- Superbank lets Grab users open an account inside Grab without a separate app download — [CNBC Indonesia](https://www.cnbcindonesia.com/market/20240619124000-17-547443/superbank-milik-emtek-resmi-meluncur-tawarkan-bunga-tabungan-6)
- Superbank release notes: v1.40.0 "brand new homepage", v1.44.0 "Cleaner visuals, smoother flow" — [App Store ID: Superbank](https://apps.apple.com/id/app/superbank-save-borrow-grow/id6444720285)
- Jenius Moneytory: category percentage diagram + spending trend by date; Overview by week/month/3 months; now under Wealth → Insights for You / Financial Tracker alongside View Transactions and e-Statement — [Jenius FAQ](https://www.jenius.com/en/faq/moneytory); [Gizmologi](https://gizmologi.id/apps/jenius-rilis-moneytory/)
- Finku: 28+ budget categories; spending summary per category as a **donut chart**; logging by bank/e-wallet connection, receipt scan, e-statement upload, Apple Shortcuts, chat with FinGPT; "cash flow score"; Shared View for partners/family — [Teknologi.id](https://teknologi.id/fintech/tips-budgeting-di-finku-buat-pengeluaran-anti-boros); [App Store ID: Finku](https://apps.apple.com/id/app/finku-budget-money-manager/id1587320325); [Fortune IDN](https://www.fortuneidn.com/finance/70-warga-ri-sulit-menabung-finku-hadirkan-fitur-auto-budgeting-ai-00-ccw2k-qm5klh)

### Inferences
- Insights in their own tab (not cluttering home) is a defensible pattern for Simpul; home should lead with Dana Bebas and envelope status, with charts one tap away.
- Donut by category + trend line is the expected baseline; Simpul's differentiator is budget-vs-actual per Amplop per period, which none of the banks show.
- "Belum Terkategori" + editable categories is the accepted way to handle auto-import errors.

### Gaps
- Bottom tab structures (number of tabs, labels) for Jago, Superbank, blu, SeaBank were not confirmed from primary sources. Needs App Store screenshot review or Mobbin.
- Transaction-history UI details (grouping by date, search, filters) not documented in any source found.

## 4. User sentiment: ratings and review themes

### Takeaway
Ratings are high across the board on the Indonesian App Store (SeaBank 4.9 from about 383k; Jago 4.8 from about 57k; blu 4.8 from about 57k; Finku 4.6 from about 3.7k; Superbank 4.3 from about 6.7k). Complaints cluster around reliability (login/2FA, failed transfers, app not opening) and templated customer-service replies, not visual design. Feature requests are about control: hide balance, rename/delete pockets, physical card.

### Cited Findings
- Jago: 4.8, about 57k ratings, #14 Finance. Complaints: login trouble with two-step verification and security questions, a balance discrepancy, template CS replies. Praise: free interbank transfers — [App Store ID: Jago](https://apps.apple.com/ID/app/id1539402234?mt=8)
- blu: 4.8, about 57k ratings, #35 Finance (note: identical count to Jago in the fetch output; possibly coincidence, possibly a fetch artifact; re-verify). Complaints: app not opening, failed top-ups (GoPay), generic error messages. Praise: easy to use — [App Store ID: blu](https://apps.apple.com/id/app/blu-by-bca-digital/id1550237185?l=id)
- SeaBank: 4.9, about 383k ratings. Praise: fast opening, free top-ups/transfers, daily interest, email receipts. Complaints (mostly 2021): month-long delayed transfer, slow CS. Requests: debit card, hide balance, flexible savings — [App Store ID: SeaBank](https://apps.apple.com/id/app/seabank/id1525477806)
- Superbank: 4.3, about 6.7k ratings. Praise: security, ease, speed. Requests: rename/delete Saku; past biometric-login and chat bugs. Many reviews are referral-code spam — [App Store ID: Superbank](https://apps.apple.com/id/app/superbank-save-borrow-grow/id6444720285)
- Superbank editorial critique: no debit card, no QRIS (must route via OVO/Grab, "sedikit menyebalkan"), no BI-FAST, no daily interest so users can't see balance grow daily — [Mojok](https://mojok.co/terminal/superbank-bank-digital-dengan-4-kelebihan-dan-kekurangan/)
- Finku: 4.6, about 3.7k ratings; visible reviews (2021) praise ease, automation, charts, cash-flow score; premium Rp 15ribu one-time / Rp 29.500 monthly / Rp 230ribu yearly — [App Store ID: Finku](https://apps.apple.com/id/app/finku-budget-money-manager/id1587320325)
- Populix survey: 57% of respondents used SeaBank in the past month; among Gen Z, Jago 36% and blu 26% followed SeaBank; blu chosen for app security and responsive CS — [Investortrust](https://investortrust.id/financial/33008/survei-populix-tiga-bank-digital-ini-paling-banyak-dipilih-gen-z); [GoodStats](https://data.goodstats.id/statistic/seabank-pimpin-pasar-perbankan-digital-bank-jago-dan-blu-by-bca-susul-dengan-tingkat-konversi-tinggi-e60p0)
- DailySocial frames digital banks as still a "nice to have" alternative to primary banks — [DailySocial](https://en.dailysocial.id/post/nice-digital-bank-to-have)
- A Hugging Face dataset of Indonesian Google Play bank-app reviews exists and could be mined for themes — [roniwahyu/googleplay-bank-apps-indonesia](https://huggingface.co/datasets/roniwahyu/googleplay-bank-apps-indonesia) (not analysed here)

### Inferences
- "Digital bank as secondary account" means Indonesian users routinely hold several Rekening (BCA + Jago + SeaBank + e-wallets). This directly validates Simpul's account × envelope model: users need one place that spans all of them.
- Error states matter more than polish in this market's reviews: Simpul should show specific, actionable error copy (not "Terjadi kesalahan") and never lose a transaction on retry (aligns with idempotency).
- Hide balance and full pocket CRUD are table stakes.

### Gaps
- Google Play ratings were not fetched (Play pages not retrieved). Reddit r/indonesia threads did not surface in search.
- Review samples are tiny and skew to 2021 for SeaBank/Finku.

## 5. "Monveo" identification and budgeting apps (Finku, Fundtastic, Catatan Keuangan)

### Takeaway
"Monveo" most likely refers to a solo-built iOS expense tracker by Indonesian designer Shobrun Bagastio (monveo.site), self-reported as top #15 Finance and featured by EKRAF. Confidence: moderate-high (about 70%) that this is the intended app; other close names exist (MonEVO, Monvo AI, Monit). "Fundtastic" is not a budgeting app: it is an Indonesian investment app (reksa dana, gold, bonds). Finku is the most relevant Indonesian budgeting comparator, and it is category-budget based, not envelope based.

### Cited Findings
- Monveo: "minimal expense tracker and personal finance app", iOS; features: AI voice expense recording, smart budgeting with real-time progress, import from notifications, multi-wallet/account, goals, recurring transactions, reminders, insights; design direction "minimal, intuitive, distraction-free"; designed in Figma/Illustrator; recognition by Indonesian Government via EKRAF; site monveo.site. Claims (25k users, top #15) are self-reported on a portfolio page dated July–Nov 2026 — [Contra: Building Monveo](https://contra.com/p/v776XeoM-building-monveo-how-i-hit-25k-users-and-top-15-in-30-days-solo); [Contra: Monveo App Store visual direction](https://contra.com/p/v776XeoM-monveo-app-store-visual-direction)
- Alternatives with similar names: MonEVO (Product Hunt, spending/income dashboards) — [Product Hunt](https://www.producthunt.com/p/monevo); Monvo AI – Money Tracker — [App Store](https://apps.apple.com/app/id6758025154); Monit: Platform Keuangan — [App Store](https://apps.apple.com/app/id6444934588)
- FUNDtastic: investment app for passive investors (mutual funds, gold, government bonds), auto-DCA, financial planner consultations, Jakarta-based; flolab published a UX case study and Dribbble shots ("FUNDtastic: Untung Terus") — [App Store](https://apps.apple.com/mx/app/fundtastic/id1445382351); [DailySocial](https://dailysocial.id/post/fundtastic-aims-for-millennials-through-wealth-platform-branding); [Medium flolab case study](https://medium.com/flolab/fundtastic-app-ux-case-study-invest-your-money-to-reach-your-goals-b214ebecc392); [Dribbble](https://dribbble.com/flolab/projects/1457800-FUNDtastic)
- Finku: AI-based personal finance app, free with premium; category budgets (28+), donut charts, FinGPT chat logging, receipt scan, bank/e-wallet connection, Shared View — [App Store ID: Finku](https://apps.apple.com/id/app/finku-budget-money-manager/id1587320325); [Teknologi.id](https://teknologi.id/fintech/tips-budgeting-di-finku-buat-pengeluaran-anti-boros); [MomsMoney/Kontan](https://momsmoney.kontan.co.id/news/mengenal-finku-aplikasi-yang-bisa-bantu-kelola-keuangan)
- Search found no Indonesian-built envelope-budgeting app; envelope apps surfaced were foreign (Budget Touch, Fund it!) — [Budget Touch](https://apps.apple.com/id/app/budget-touch/id343488462?l=id); [Fund it!](https://apps.apple.com/al/app/fund-it/id6448676618)

### Inferences
- Monveo and Finku both lean on AI/voice/chat capture. Fast capture is the competitive frontier for trackers; Simpul's manual-entry flow must be very short (amount first, then Amplop, then Rekening, with smart defaults).
- No local competitor appears to own "envelope budgeting across accounts with Dana Bebas" (YNAB-style "give every rupiah a job"). That is Simpul's clearest positioning, flagged as inference from absence of evidence.
- FUNDtastic's flolab case study is one of the few published Indonesian fintech UX case studies by a professional studio; worth reading for goal-based framing.

### Gaps
- Could not open monveo.site or the Monveo App Store listing to confirm interface language, colours, or budgeting mechanics.
- "Catatan Keuangan" generic apps (e.g. "Catatan Keuangan Harian" on Play Store) were not researched in this pass due to tool budget.
- No 2024–2026 company design blog posts (Jago, blu, Superbank, SeaBank) found.
