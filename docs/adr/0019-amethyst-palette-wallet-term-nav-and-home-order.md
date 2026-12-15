# ADR-0019: Amethyst palette, Wallet as the envelope term, icon-only navigation, Home order

Date: 2026-12-09, open readings answered 2026-12-10. Status: Accepted 2026-12-11 (owner, D-71); `docs/spec` was already updated (D-67), the design-system files on branch `tkt-00-design-system` are not. The Wallet term is superseded by ADR-0020 (Wallet = account, Budget = envelope).

## Context
After the app comparison the owner chose a single accent, purple `#4A20D8`, used with a light and a dark mode, and asked to drop yellow. The owner also gave reference shots for the navigation bar, Home and goals, and then specified the Home order and the navigation layout in detail. Mockups: FigCraft pages `1 Simpul terang`, `2 Simpul gelap`, `10 Warna` (local file, not in git).

## Decision

### Palette
- The accent is named **Amethyst** (`#4A20D8`, step 500); the neutral scale is **Batu**; `#0A0B12` is **Tinta**. Yellow and the old D-60 purple `#3020F2` are gone.
- Variations follow Mobbin's colour meanings: tints (add white) 50 to 400, shades (add black) 600 to 950, tones (add grey) `amethyst-tone/25`, `/50`, `/75`. Tones are defined and not used yet.
- Screens use 27 semantic tokens with a Light and a Dark value, not raw steps. Dark mode uses tints (`primary` is `amethyst/400`) because `amethyst/500` on `#060607` is 2.4:1. Backgrounds and cards stay neutral in both modes.
- Warnings use the `chip` tint. Red is kept for destructive actions only.
- Export: `docs/design/colors/` (`amethyst_colors.dart`, `amethyst.css`, `amethyst.tokens.json`, `README.md`).

### Term: Wallet
The UI name of the envelope becomes **Wallet** (was Amplop). The code name stays `envelope`. `CLAUDE.md`, the glossary and the spec now read "envelope = Wallet". ADR-0017 and ADR-0018 keep their original wording and are read with this change.
- Collision to resolve: the member-card feature is called "Dompet kartu" (SCR-M30, "Cards wallet"). Rename it before TKT-21, for example "Kartu member".

### Navigation
A dark pill, icon-only, with no text labels. Its shape (owner's drawing): Home and Wallet share one flat-topped block on the left, Activity and Wealth share one on the right, and only the Add button is a lobe, with a concave notch on each side. The five buttons: Home, Wallet, **Add (always in the center)**, Activity, Wealth. Add is a plain Amethyst plus on its bead, with no white circle. The notch is about 12 px deep on a 60 px pill. The active tab is an Amethyst circle with a white icon: `amethyst/400` in Light (3.6:1 against the bar) and `amethyst/300` in Dark (4.3:1 against the bar, 3.5:1 for the white icon). Every button needs an accessible label in code (Semantics), because the labels are no longer visible. Lainnya stays behind the avatar on Home.

### Home, top to bottom
1. Header: an initial avatar and the space name, no dropdown and no payday text. One button on the right with a flame and the streak count; it opens the Streak, Reminder and Badge sheet (below). Tapping the avatar opens the Pindah Space sheet (owner, 2026-12-09). ADR-0017 put Lainnya (Settings, member cards, account deletion) behind the avatar; it is now the last row of the Pindah Space sheet (owner, 2026-12-10).
2. Hero text, three lines at most: "Total saldo", the number, one sentence "Dana Bebas ... · ... per hari". The number is **total assets: the sum of all account balances**. **Dana Bebas** is the part not assigned to any Wallet (budget).
3. **Active card**: a compact card (art, name, last digits, balance) under "Kartu aktif". The tap targets are the "Ganti" text and the card itself. Both open a bottom sheet listing every account, plus a **Total aset** row that combines all accounts.
4. One card with two sections, **Terpakai on the left** and **Masuk bulan ini on the right**, each with amount, percent chip and bar, in solid body colours.
5. Budget per category (the Wallets).
6. Recent transactions.

Placement of the Terpakai/Masuk card: **outside the purple hero.** The hero is for one number and one control (the active card). Terpakai and Masuk carry an amount, a percent, a bar and a caption each, and small coloured text on a gradient is the weakest contrast on the screen; on a neutral surface it passes AA. Putting them in the hero would also add about 100 px, pushing budget per category below the first screen. The card is separate from the other lists, so it reads as "this month" and the hero reads as "now". Reference 5 puts two plain numbers in its hero; Simpul's card has more in it. If the owner wants the two to feel connected, let the card overlap the hero edge by about 24 px instead of moving it inside.

Removed from ADR-0017's Home: the Pita Alokasi ribbon, the four quick-action tiles, the translucent stat cards, the bills block and the top-right icons. **(R1, answered 2026-12-10)** Home no longer lists due bills. The bills list lives in the Kekayaan tab (Tagihan, with list and calendar views). Bills due in the next 7 days also appear in the Reminder tab of the Streak, Reminder and Badge sheet.
**(R2, answered 2026-12-10)** Percent definitions, per income period, in base currency:
- Masuk = income journals received this period / planned income this period. Planned income is the sum of active INCOME recurring items due in the period. With no plan, the card shows the amount and no percent.
- Terpakai = expense journals this period / income received this period. With no income yet, the card shows the amount and no percent.
- Transfers, opening balances (BR-35), adjustments and reversed journals are excluded from both.

### Streak, Reminder and Badge (mockup only)
One sheet with three tabs, opened from the header button, in the manner of Monveo's bell and badge sheets: Streak (current, best, a month calendar of days with a record), Reminder (upcoming bills and savings top-ups, a dashed card to add one) and Badge (earned and in-progress badges with requirements). Screens S87 to S89.
- Reminders stay inside the app. Local notifications are cut (D-66), so this is a list, not a push.
**(R5, answered 2026-12-10)** Rules, to be added to the spec by the ticket that builds the sheet:
- A day counts for the streak when the user created at least one EXPENSE, INCOME or TRANSFER journal on that local calendar day (user time zone). Opening balances, adjustments and reversals do not count. Backdated entries count on the day they were created, not the day they describe.
- The streak breaks after one full local day with no counting journal. Current and best streak are computed from journals; no streak table.
- Badges: Starter (streak 3 and 10 journals), Rajin (streak 7), Konsisten (streak 30), Penabung (a SAVINGS budget reaches its target), Tertata (20 journals assigned to a budget other than Dana Bebas), Cocok (first balance adjustment, a reconciliation). A badge, once earned, stays earned even if later data changes; that needs a small `user_badges (user_id, code, earned_at)` table, written when a rule first passes. This is a schema change and needs the owner's review with the migration.
- Reminder lists bills due in 7 days and savings top-ups due before the next payday, computed from recurring items and targets; no push notifications (D-66).

### Goals (Target)
A goal is still a SAVINGS Wallet with a target and a date (BR-29), no new data. The list shows one dashed card with a centered plus as the only way to add a goal; there is no header plus and no floating button.

## Consequences
- No new dependency, no schema or contract change. Contract and generated clients are untouched.
- Active card selection is client state first. **(R3)** If it must survive reinstall, it needs a user setting; decide in the Home ticket.
- `DESIGN.md` and `tokens.json` (D-60) are outdated and must be replaced from `docs/design/colors/` before any styled UI work. The design freeze (D-51) still applies until the owner lifts it.
- Older mockup screens use literal hex values equal to the tokens; only Home, navigation, Target and the palette page are bound to variables.
