# Architecture Decision Records

Format: Context, Decision, Consequences, Alternatives. Status is Accepted unless noted. A changed decision gets a new ADR that supersedes the old one; old ADRs are never edited except for the status line.

| ADR | Title | Spec decision |
| --- | --- | --- |
| [0001](0001-go-monolith-with-gin.md) | One Go service with Gin, jobs in process | D-01, D-02 |
| [0002](0002-sqlc-instead-of-orm.md) | pgx + sqlc instead of an ORM | D-03 |
| [0003](0003-contract-first-openapi.md) | Contract-first OpenAPI with generated server and client | D-10 |
| [0004](0004-journal-postings-cell-model.md) | Journal + postings on (account, envelope) cells | D-14, D-30, D-49 |
| [0005](0005-money-minor-units-and-decimals.md) | Money as minor units, IDR exponent 0, decimals for prices and rates | D-06, D-13 |
| [0006](0006-pessimistic-locking-order.md) | Pessimistic account-row locks in ascending id order | D-15 |
| [0007](0007-idempotency-keys.md) | Idempotency keys stored in the same transaction | D-16 |
| [0008](0008-flutter-android-and-pwa.md) | Flutter for Android APK and PWA instead of App Store | D-07, D-08, D-09 |
| [0009](0009-homelab-staging-pull-deploy.md) | Homelab with staging, image promotion and pull-based deploy | D-19, A-11 |
| [0010](0010-fx-reference-rates.md) | Daily ECB reference rates and per-date conversion | D-18, D-33, A-07, A-12 |
| [0011](0011-auth-tokens.md) | JWT access + rotating refresh, cookie on web | D-11, D-12 |
| [0012](0012-defer-hosting-local-walking-skeleton.md) | Defer hosting; the walking skeleton runs locally until TKT-02D | D-54, A-11 |
| [0013](0013-auth-libraries.md) | Auth libraries: golang-jwt, x/crypto argon2, flutter_secure_storage | D-11, D-12 |
| [0015](0015-google-sign-in-libraries.md) | Google Sign-In libraries: go-oidc, google_sign_in, google_sign_in_web | D-11 |
| [0016](0016-mail-delivery.md) | Mail delivery: Resend over HTTP, file mailer for local | D-20 |
| [0017](0017-product-flow-and-scope-after-comparison.md) | Product flow, navigation and v1.0 scope after the app comparison | D-62 to D-66 |
| [0018](0018-account-first-setup-and-product-tour.md) | Account-first setup, budgets with deadlines, product tour | D-71 |
| [0019](0019-amethyst-palette-wallet-term-nav-and-home-order.md) | Amethyst palette, Wallet term, icon-only navigation, Home order | D-67, D-71 |
| [0020](0020-money-hierarchy-wallet-pocket-budget.md) | Money hierarchy Total aset > Wallet > Pocket > Budget | D-68, D-69 |
| [0021](0021-real-bank-card-art-in-app.md) | Real bank card art in the app, at the owner's risk | D-70 |
| [0022](0022-ui-follows-figcraft-mockups.md) | The Flutter UI follows the FigCraft mockups; design pause lifted | D-74 |
| [0023](0023-welcome-pager-with-fixed-actions.md) | Welcome is a pager of five slides with the way in fixed below (Proposed) | D-77 |
| [0024](0024-qr-encoder-for-member-cards.md) | QR encoder for member cards (Proposed) | D-07, D-84 |
| [0025](0025-offline-card-cache-storage.md) | Where the offline copy of member cards lives (Accepted for the PWA, 2026-12-22) | D-45, D-84 |
| [0024](0024-qr-encoder-for-member-cards.md) | QR encoder for member cards (Accepted) | D-07, D-84 |
| [0025](0025-offline-card-cache-storage.md) | Where the offline copy of member cards lives (Proposed) | D-45, D-84 |
| [0027](0027-pwa-caching-and-update-prompt.md) | PWA caching and the new-version prompt without Flutter's service worker | NFR-PERF-03 |
| [0026](0026-share-plus-for-csv-export.md) | share_plus to hand the CSV export to the user | D-94 |
| [0028](0028-goals-tab-wallet-holds-wealth-and-entry-sheets.md) | Targets tab, Wallet shows all assets, entry as sheets | D-96 |
| [0029](0029-card-design-per-wallet.md) | The user picks the card design of a Wallet | D-97 |
| [0030](0030-spaces-as-owned-users.md) | A Space is a users row owned by the login | D-98 |
| [0031](0031-voice-entry-with-the-platform-recogniser.md) | Voice entry with the platform's recogniser | D-99 |
| [0032](0032-streak-overview-and-one-question-setup.md) | Recording streak, Overview page, one-question setup | D-100 |
| [0033](0033-amethyst-as-accent-and-swipe-to-transfer.md) | Amethyst as accent, swipe to transfer | D-102, D-103 |
| [0034](0034-setup-before-an-account-and-a-lighter-web-start.md) | Setup before an account, lighter web start | D-104 to D-106 |
| [0035](0035-metal-cards-and-a-voice-sheet-that-shows-the-words.md) | Metal cards, a voice sheet that shows the words | D-107 |
| [0036](0036-wallet-groups-one-open-at-a-time.md) | Wallet groups, one open at a time | D-108 |
| [0037](0037-welcome-ends-on-the-logo-and-budgets-take-an-icon.md) | Welcome ends on the logo, a Budget takes an icon | D-109 |
| [0038](0038-the-demo-is-a-lived-in-account.md) | The demo is a lived-in account | D-110 |
| [0039](0039-wallet-and-home-as-joined-cards.md) | Joined cards, details as sheets, asset swaps | D-111 |
| [0040](0040-selling-an-asset-into-a-wallet.md) | Selling an asset into a Wallet | D-112 |
| [0041](0041-goal-parts-tickets-and-quick-add.md) | A goal in parts, tickets, quick add by voice | D-113, D-114 |
| [0042](0042-home-tiles-interlocking-wallet-and-a-chart-per-account.md) | Home tiles, interlocking Wallet, a chart per account | D-115 |
| [0043](0043-spending-behind-a-category-and-bills-as-a-month.md) | The spending behind a category, bills as one month | D-116, D-117 |
| [0044](0044-one-way-to-add-one-filter-row-member-tickets.md) | One way to add, one filter row, member cards as tickets | D-118 |
| [0045](0045-member-cards-as-a-stack-with-optional-groups.md) | Member cards as a stack, groups if wanted | D-119 |
| [0046](0046-bills-calendar-report-sheets-space-menu-one-purple.md) | Bills as a calendar of marks, report sheets, a Space menu, one purple | D-120 |
| [0047](0047-hide-amounts.md) | Hide amounts | D-121 |
| [0048](0048-search-beyond-the-note.md) | Search beyond the note | D-123 |
| [0049](0049-phone-scale-clean-home-activity-by-period.md) | A phone's type scale, a clean Home, Activity by period | D-124 |
| [0050](0050-one-transaction-sheet-quiet-currency-switch-calmer-bill-form.md) | One sheet for a transaction, a quiet currency switch, a calmer bill form | D-125 |
| [0051](0051-a-day-or-days-filter-the-bills.md) | Days picked on the calendar filter the bills; paid is said in words | D-126 |
| [0052](0052-an-icon-for-every-bill.md) | An icon for every bill, brand marks included | D-127 |
| [0053](0053-the-bill-form-fills-the-screen.md) | The bill form fills the screen from the start | D-128 |
| [0054](0054-titles-beside-the-back-button.md) | Titles beside the back button, rounded boxes, an eye that stays put | D-129 |
| [0055](0055-a-flame-that-grows-with-the-streak.md) | A flame that grows with the streak | D-130 |
| [0056](0056-amounts-change-smoothly.md) | Amounts change smoothly | D-131 |
| [0057](0057-skeletons-and-a-way-out-after-seven-seconds.md) | Skeletons while loading, and a way out after seven seconds | D-132 |
| [0058](0058-the-streak-flame-is-the-knot-on-fire.md) | The streak flame is the knot on fire | D-133 |
| [0059](0059-a-wallet-is-picked-from-a-panel.md) | A Wallet is picked from a panel in the sheet | D-134 |
| [0060](0060-the-streak-is-a-sheet-in-two-sizes.md) | The streak is a sheet in two sizes | D-135 |
| [0061](0061-a-sample-space-and-spaces-in-a-demo.md) | A sample Space, Spaces in a demo, and a base currency asked only when needed | D-136 |
| [0062](0062-one-sheet-that-swaps-what-is-in-it.md) | One sheet that swaps what is in it | D-137 |
| [0063](0063-one-figure-left-in-budgets-and-a-fuller-entry-form.md) | One figure for what is left in Budgets, and a fuller entry form | D-138 |
| [0064](0064-undo-after-saving-and-covering-an-overspent-budget.md) | Undo after saving, and covering an overspent Budget | D-139 |
| [0065](0065-one-way-in-one-way-to-save-and-savings-that-count.md) | One way in, one way to save, and savings that count | D-140 |
| [0066](0066-a-native-iphone-build-for-the-owner.md) | A native iPhone build for the owner | D-141 |
| [0067](0067-calmer-home-endless-activity-one-entry-form.md) | A Home that does not jump, an endless Activity, one form to add and to change | D-142 |
| [0068](0068-the-splash-is-cards-that-become-the-knot.md) | The splash is cards that become the knot | D-143 |
| [0069](0069-setup-starts-with-a-choice.md) | Setup starts with a choice, and ends on one screen with three ways on | D-144 |
| [0070](0070-a-bar-that-fills-the-phone-and-a-menu-on-add.md) | A tab bar that fills the phone, and a menu on Add | D-145 |
| [0071](0071-one-form-again-menus-that-close-and-a-home-that-follows-its-card.md) | One form again, menus that close, and a Home that follows its card | D-146 |
| [0072](0072-what-is-made-without-an-account-can-be-kept.md) | What is made without an account can be kept, and one shape for every form about money | D-147 |
| [0073](0073-an-own-number-pad-categories-with-parts-and-prices-that-follow-the-market.md) | An own number pad, categories with parts, and prices that follow the market | D-148 |
| [0074](0074-the-name-says-what-it-is-and-the-splash-ends-in-welcome.md) | The name says what it is, and the splash ends in Welcome | D-149 |
| [0075](0075-a-line-fills-the-form-it-stands-under-and-pages-that-show-they-load.md) | A line fills the form it stands under, and pages that show they load | D-150 |
| [0076](0076-what-was-said-is-read-in-both-languages.md) | What was said is read in both languages | D-151 |
| [0077](0077-rclone-for-backup-upload.md) | rclone to upload database backups to R2 | D-152 |
| [0078](0078-a-member-card-opens-where-it-lies.md) | A member card opens where it lies and turns over to its code | D-153 |
| [0079](0079-member-cards-are-held-to-move-and-show-what-was-bought.md) | Member cards are held to move, and show what was bought there | D-154 |
| [0080](0080-add-follows-the-page-and-a-streak-can-be-shared.md) | Add follows the page, and a streak can be shared | D-155 |
| [0081](0081-a-bill-opens-in-its-stack.md) | A bill opens in its stack | D-156 |
| [0082](0082-messages-and-confirmations-in-simpuls-own-form.md) | Messages and confirmations in Simpul's own form | D-157 |
| [0083](0083-empty-failed-loading-and-small-parts-in-simpuls-own-form.md) | Empty, failed and loading, and the small parts, in Simpul's own form | D-158 |
