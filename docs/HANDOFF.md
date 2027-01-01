# Handoff: status proyek dan cara melanjutkan

Status tiket dan PR ada di tabel di bawah dan di `docs/spec/16`; baris ini tidak diubah per PR supaya cabang yang jalan bersamaan tidak bentrok.

## Status

Dicek dengan `gh` dan git pada 2026-12-31. Rincian per tiket ada di spec 16, keputusan di spec 18.

| Bagian | Status |
| --- | --- |
| Spec | v1.0 frozen dengan update v1.1. Sumber kebenaran: `docs/spec/`. Salinan satu file: `docs/SIMPUL-SPEC-v1.0.md` (generated, `make spec`). |
| ADR | `docs/adr/`, nomor 0001 s.d. 0078 (tanpa 0014, yang hanya ada di branch `tkt-00-design-system`). 0023 masih Proposed. 0025 Accepted hanya untuk bagian PWA; bagian Android masih menunggu review. |
| Kode di `main` | (2026-12-31) Semua PR sampai #89 sudah di-merge (kecuali #4, ditutup tanpa merge): backend, layar mobile, TKT-02D bagian tanpa server, TKT-31 s.d. TKT-52. Migrasi terakhir 00019. Tumpukan TKT-52 (#73 s.d. #89) masuk sebelum direview baris demi baris: lihat "Review baris demi baris yang menunggu owner" di bawah. |
| PR terbuka | Tidak ada. Tidak ada issue terbuka. |
| Belum dikerjakan | TKT-22 sisa (ikon, uji iOS Safari), TKT-02D (deploy), TKT-25 (rilis APK; `build.gradle.kts` masih memakai signing `debug`), lalu TKT-26 s.d. TKT-30. |
| Design | UI Flutter mengikuti mockup FigCraft (ADR-0022, D-74). File mockup lokal dan di-gitignore. Gambar referensi di `docs/design/references/` tidak di-commit (hanya dua file teks yang ter-track). |
| Hosting | Ditunda ke TKT-02D sebelum beta (D-54). Jangan kerjakan homelab/VPS/Cloudflare/domain sampai owner membukanya. |
| Repo | Saat dicek berstatus **public** (sementara, untuk menit Actions gratis). |

## Sisa roadmap sampai beta (diperbarui 2026-12-22, malam)

Rencana yang berlaku: `docs/superpowers/plans/menuju-beta.md` (baca setelah dokumen ini). Rencana awal `sisa-roadmap.md` tinggal riwayat.

Semua pekerjaan fitur dari rencana awal sudah di-merge ke `main`:

| Kelompok | Tiket (PR) |
| --- | --- |
| Ubah data yang ada | TKT-35 ubah tanggal, akun, Budget transaksi (#55); TKT-36 kelola Pocket (#56); TKT-37 jenis, periode, tanggal target Budget (#57) |
| Daftar dan form | TKT-38 semua jenis jurnal di Aktivitas dan muat lebih banyak (#58); TKT-39 Budget apa pun, chip kategori, label periode Home (#59); TKT-40 ubah Tagihan, "Tandai diterima" ke Alokasi, hapus target (#60) |
| Home dan hardening | TKT-32 catat cepat (#62); TKT-41 net worth dan toggle IDR/USD (#63); TKT-42 pesan 429, refresh saat dibuka lagi, sheet demo (#64) |
| Laporan kurs | TKT-43 backend konversi per tanggal jurnal, D-95 (#61); TKT-45 catatan di mobile (#66) |
| Kartu | TKT-46 kode QR, ADR-0024 (#65); TKT-47 salinan offline PWA terenkripsi, ADR-0025 (#67) |
| Bersih-bersih | TKT-48 buang jalur contoh yang tak terjangkau dan 429 di Tagihan (#68); TKT-49 rapikan utang review (#69). Sudah di-merge. |

Yang tersisa sampai beta ada di `docs/superpowers/plans/menuju-beta.md`: input dari owner (hosting D-54, domain, akun Cloudflare, Resend, Google OAuth, logo, keystore), TKT-22 sisa (ikon), TKT-02D (deploy), TKT-25 (rilis APK), uji perangkat, dan housekeeping kecil. Bagian TKT-02D yang tidak butuh server ada di PR #70 dan #71 (terbuka). Repo dijadikan **public** sementara oleh owner pada 2026-12-22 untuk menit Actions gratis; kembalikan ke private sesudahnya. Gambar kartu bank (`apps/mobile/assets/cards/`, ADR-0021) tidak ter-track di commit mana pun di clone ini.

Utang yang masih ada (hasil review, sengaja tidak diperbaiki):

- Kunci `pocketAdd` terdefinisi dua kali di kedua `.arb` (yang kedua dipakai); kunci `fieldNewPassword` dan `journalNote` tidak dipakai.
- Alasan tombol ubah transaksi yang nonaktif menyebut "diarsipkan" walau penyebab lain mungkin; belum diikat ke tombol untuk pembaca layar.
- "Tanpa kategori" di layar catat tidak menghapus kategori bawaan Budget untuk pengeluaran (server memakai `defaultCategoryId` lagi); butuh null eksplisit di API.
- Budget sebuah Tagihan tidak bisa dikosongkan (klien Dart membuang `null`); butuh perubahan kontrak atau codegen.
- `displayCurrency` hanya di ringkasan laporan; arus kas dan rasio tetap mata uang dasar.
- Net worth dan Dana Bebas kini mengonversi akun mata uang asing dengan kurs terbaru (D-95 butir 6); owner perlu mengonfirmasi.
- Pesan 429 baru di formulir dan tindakan; layar muat (Aktivitas, Laporan, kartu rasio dan tren, tab shell) masih pesan umum.
- `SampleData`, `sampleDataProvider`, `sampleMoneyView` dan `SampleFxRepository` masih dipakai sekitar 25 tes sebagai seam; hapus bersama tesnya di perubahan terpisah.
- Belum ada yang dicoba di perangkat: kode QR dengan kamera HP, kecerahan dan Keystore di Android, lembar bagikan CSV, PWA di iOS Safari.

Cara kerja koordinator yang dipakai (ringkas; rinci di `docs/superpowers/plans/menuju-beta.md` bagian 3): koordinator hanya merencanakan, mengatur, dan mereview; subagent sonnet (effort high) menulis kode, maksimal tiga paralel, tiap satu di worktree dan branch sendiri dari `main`; review sekali per wave oleh dua reviewer sonnet; satu push per branch; PR bukan draft tanpa baris "Generated with Claude Code".

## Arsip (riwayat, bukan status terkini)

Semua bagian di bawah ini adalah catatan saat tiket dikerjakan. Kata "belum", "menunggu", "Proposed" atau "PR belum di-merge" di dalamnya bisa sudah basi; status terkini ada di "Status" dan "Sisa roadmap sampai beta" di atas, spec 16 dan spec 18.

## Masukan owner putaran 26 Desember: tumpukan PR di atas PR #74

Tumpukan PR kecil, masing-masing dengan PR sebelumnya sebagai base. Merge dari atas ke bawah. Tanpa migrasi, tanpa perubahan kontrak, tanpa paket baru. Rencana: `docs/superpowers/plans/2026-12-26-tkt-52-feedback-round.md`.

| # | Branch | ADR | Isi |
| --- | --- | --- | --- |
| 1 | `tkt-52-bills-day-select` | 0051 (D-126) | Ketuk tanggal atau geser beberapa tanggal menyaring daftar tagihan; "Dibayar 5 Des" menggantikan centang |
| 2 | `tkt-52-bill-icons` | 0052 (D-127) | Ikon tagihan dari namanya: 22 merek (`brand_marks.dart`), ikon benda, lalu huruf. Tambah layanan: satu baris di `bill_icon.dart`; path SVG diubah dengan `scripts/svg-to-mlcz.py` |
| 3 | `tkt-52-bill-form-full-height` | 0053 (D-128) | Form tagihan setinggi layar (`SheetPage.full`), Budget di atas jatuh tempo |
| 4 | `tkt-52-page-headers` | 0054 (D-129) | Judul di samping tombol kembali, kotak centang membulat, mata di ujung kanan |
| 5 | `tkt-52-streak-flame` | 0055 (D-130) | Api streak: hari ke-1, 7, 30, 100 (`StreakLevel`, `flame.dart`) |
| 6 | `tkt-52-rolling-amounts` | 0056 (D-131) | Nominal berganti halus (`SmoothChange`), angka lama bertahan sampai yang baru datang (`KeepsSummary`) |
| 7 | `tkt-52-skeletons` | 0057 (D-132) | Skeleton (`Loading`, `Bone`), "Coba lagi" setelah 7 detik |
| 8 | `tkt-52-review-fixes` | - | Perbaikan dari review: angka user sebelumnya tidak ikut terbawa, coba lagi di Ringkasan menampilkan skeleton |
| 9 | `tkt-52-knot-flame` | 0058 (D-133) | Api streak dari simpul logo (`knot_flame.dart`), naik level dengan getar dan suara (`core/sound.dart`, `scripts/make-streak-sound.py`), sakelar Suara di Pengaturan |
| 10 | `tkt-52-wallet-panel` | 0059 (D-134) | Wallet dipilih dari panel di dalam sheet (`PickPanel`, `WalletField` di `entry_parts.dart`), bukan dropdown; Home tetap |
| 11 | `tkt-52-streak-sheet` | 0060 (D-135) | Streak jadi sheet dua ukuran (`streak_sheet.dart`): ringkas, lalu penuh saat ditarik ke atas |
| 12 | `tkt-52-spaces-sample` | 0061 (D-136), 0062 (D-137), 0063 (D-138), 0064 (D-139), 0065 (D-140) | Space bisa dibuat juga dari demo, Space "Contoh" berisi data contoh yang bisa dihapus (migrasi 00018), mata uang Budget mengikuti Wallet, form kartu member jadi sheet; sheet yang dibuka dari sheet lain bertukar isi di tempat (`_SheetRoute` di `core/design/sheet.dart`); satu angka sisa Budget (`leftInBudgets`), tanggal di form catat, kategori memilih Budget; "Urungkan" setelah menyimpan (`saved_message.dart`), tutup Budget minus dari Dana Bebas; + langsung ke form, Simpan di kaki sheet (`SheetBody.foot`), menu avatar menggantikan Lainnya, Laporan hanya dari Ringkasan; audit UX di `docs/design/audit/audit-002-2026-12-28.md`, semua nomor selesai; aturan BR-39 dan BR-46 yang baru menunggu review baris per baris |
| 13 | `tkt-52-ios-app` | 0066 (D-141) | Folder `ios/` untuk iPhone owner: ikon simpul, izin jaringan lokal, iOS 15; `IosCapabilities` |
| 14 | `tkt-52-home-activity-entry` | 0067 (D-142), 0068 (D-143), 0069 (D-144), 0070 (D-145), 0071 (D-146), 0072 (D-147), 0073 (D-148), 0074 (D-149) | Home tidak melompat (`PressScale`, `motionTime` di `core/design/motion.dart`), filter periode Home terbawa ke Aktivitas (`activityPeriodProvider`), Aktivitas gulir tanpa tombol (50 per halaman), satu form untuk catat dan ubah (`EntryForm`, `entry_edit.dart`), kalkulator sebagai sheet bertumpuk (`showCalculator`), centang untuk menyimpan, layar kosong setelah pindah Space diperbaiki, `CrashView`, splash kartu berputar (`cards_art.dart` dan `web/index.html`, ubah keduanya bersama), setup dimulai dari pilihan (`setup_path.dart` memegang urutan langkah, `list_steps.dart` layar Target, Tagihan, Aset, Kartu member; `setup_extras.dart` mengirim tiga yang terakhir setelah setup tersimpan); keypad sendiri untuk semua nominal (`MoneyTextField` dan `MoneyPad` di `core/design/money_keys.dart`), kategori dengan sub (`categories.dart`, migrasi 00019), harga kripto dan emas (`internal/market`), pengenalan nama aset (`asset_catalog.dart`) dan tagihan (`bill_guess.dart`, `bill_finder.dart`); keypad kunci bulat, pil tengah (`IconPill`, `PillWrap`), logo splash mendarat di Welcome (`SplashKnot`, `KeepArt.logo`), tombol berpindah halaman (`ButtonFlight`), muncul bertahap (`Appear`), semua Space selain utama bisa dihapus |
| 15 | `tkt-52-entry-voice` | 0075 (D-150), 0076 (D-151) | Catat cepat dan suara jadi form catat yang sama (`quick_line.dart` di tempat keypad), parser dua bahasa dengan hitungan, tanggal, dan angka dalam kata (`quick_entry.dart`), tebakan kategori (`category_guess.dart`), suara dibaca dua kali di iOS (`SpeechChannel.swift`), 25 transaksi per halaman (`NextPage`), satu kalender dengan pilihan bulan, tinggi sheet mengikuti isi (`PullSheet`). Belum dicoba dengan suara sungguhan di HP |

Untuk tampilan baru: muat pertama memakai `Loading`, bukan spinner; nominal yang mengikuti sakelar IDR/USD memakai `AmountText(smooth: true)` atau `SmoothChange`.

Review bot (Sourcery) di PR #68 sampai #81 diperiksa pada 2026-12-31 terhadap `tkt-52-entry-voice`; yang nyata diperbaiki di sana. Sengaja tidak diubah:

- Tagihan yang dibayar dua kali dalam sebulan hanya menampilkan pembayaran terakhir di kalender, dengan nominal tagihan sekarang: server hanya menyimpan pembayaran terakhir (ADR-0074). Perlu perubahan API.
- Tile Tagihan di Home tetap teks, tanpa ikon layanan.
- Halaman tanpa tombol kembali memakai ukuran judul yang sama (ADR-0054).
- Nominal lama yang memudar boleh sesaat melewati tepi barisnya, juga saat pindah Space milik orang yang sama (ADR-0056).
- Form kartu yang masih terbuka setelah logout gagal menyimpan dan menampilkan galat; tidak ada data yang hilang.

Menunggu owner: risiko merek dagang ikon layanan (ADR-0052). Belum dicoba di HP sungguhan: geser tanggal, animasi, dan pembaca layar.

## UI baru ala Worthful, Space, suara, streak, ringkasan (2026-12-25)

Branch `tkt-52-worthful-ui` (dari `tkt-51-qa-fixes`). Keputusan: ADR-0028 s.d. 0050, D-96 s.d. D-125. Tab keempat kini Target; Tagihan dibuka dari Home, Ringkasan, dan Lainnya.

Review baris demi baris yang menunggu owner:

- Migrasi 00013 (`accounts.card_design`) dan 00014 (Space di tabel `users`, termasuk dua CHECK lama yang diganti).
- `internal/auth`: `POST /auth/space` memakai refresh token, `GET/POST /spaces`, reset password dan hapus akun menjangkau Space.
- `db/queries/reports.sql`: BR-49 (kategori) dan BR-50 (streak: hari input, bukan tanggal transaksi).
- `internal/ledger/open.go`: pemindahan saldo ke Pocket pertama ditandai `source = SYSTEM`; hasil edit (`amends_id`) tidak dihitung streak.
- `internal/wealth`: `CreateTx` dipisah dari `Create` supaya data contoh demo bisa menyimpan aset di transaksi yang sama.
- ADR-0034 (flow baru, setelah owner mencoba PWA di iPhone): Mulai langsung ke setup, akun dipilih di langkah terakhir (`/setup/keep`), isian disimpan di memori sampai saat itu. `cardDesign` di `POST /onboarding/complete`. Tanpa akun = demo yang dihapus setelah 24 jam; mengubah demo jadi akun permanen butuh endpoint baru.
- Web: splash digambar oleh `web/index.html` selama Flutter diunduh; pohon semantics hanya menyala dengan `?semantics` di alamat (untuk Playwright) atau saat pembaca layar memintanya.
- ADR-0035: kartu tanpa gambar digambar seperti logam; sheet suara menampilkan kata yang terdengar. Di Android dialog sistem menutupi sheet selama mendengarkan.
- ADR-0037: Welcome berakhir di logo, kartu bank asli di slide kedua, ikon Budget (`envelopes.icon`, daftar di `lib/core/design/budget_icons.dart`).
- ADR-0038: data contoh demo kini lima bulan riwayat (`internal/onboarding/sample.go`). Menunggu review baris demi baris: `ledger.AccountTransferTx` (isi `AccountTransfer` yang dipindah), `EnteredAt` dan `created_at` di `InsertJournal`, `clock_timestamp()` di insert Budget, akun, dan aset.
- ADR-0039: Wallet dan Home memakai kartu berlekuk (`core/design/joined_group.dart`), detail jadi sheet, tukar aset lewat `POST /assets/swap` (`internal/wealth/swap.go`, BR-51: menunggu review owner).
- ADR-0040: jual aset ke Wallet lewat `POST /assets/{id}/sell`. Menunggu review baris demi baris: migrasi 00015 (tipe jurnal `ASSET_SALE`), `internal/wealth/sell.go` (urutan kunci: idempotency, user demo, akun, baris aset), `EntryTx` dan `reversible` di `internal/ledger`. Beli aset dari Wallet belum ada.
- ADR-0041: target dibagi jadi rincian (`envelopes.target_parts`, migrasi 00016, menunggu review owner), tampilan tiket, bagikan sebagai gambar, dan tambah target dari satu kalimat atau suara (`lib/features/budgets/domain/quick_target.dart`). Rincian bisa ditandai sudah dibayar (D-114): dihitung selesai dan mengurangi kebutuhan per periode (`fillRequired`, menunggu review owner).
- ADR-0042: Home memakai kartu kotak yang bisa dipilih (`features/home/presentation/home_tiles.dart`), kartu Wallet saling mengunci, filter ringkas, kartu member di Wallet, dan chart per akun (`accountId` di `/reports/categories` dan `/reports/cashflow`).
- ADR-0043: halaman Tagihan satu bulan (`features/bills/presentation/{bills_screen,bill_thread,bill_calendar}.dart`; hitungan di `billsOfMonth`), kartu Tagihan di Home langsung membukanya, menu + bisa menambah tagihan, dan kategori di chart membuka transaksinya.
- ADR-0046: halaman Tagihan kini kalender dengan tanda per tagihan dan "+2" (`bill_calendar.dart`, `bill_mark.dart`, `bill_sheets.dart`), sakelar bulan atau tahun, daftar atau kartu; detail, form, dan `/report` jadi sheet. Avatar di Home menurunkan menu Space (`space_menu.dart`), grup Wallet satu warna, dan satu ungu per tema (token diekspor ulang dari FigCraft). S121 dan S130 s.d. S132 di FigCraft masih tampilan sebelum ADR ini.
- ADR-0047: sembunyikan nominal (`lib/app/hide_money.dart`, mata di samping total Home dan baris di Pengaturan). Nominal yang dimiliki dicetak lewat `formatMoney`, yang sedang diketik lewat `exactMoney`.
- D-122: saat menandai dibayar dengan nominal berbeda, ada saklar untuk memperbarui nominal tagihan (`mark_paid_sheet.dart`).
- ADR-0048: pencarian Aktivitas juga membaca institusi, Wallet, Pocket, Budget dan kategori (`ListJournals` di `ledger.sql`, parameter `qCategories`). Tanpa migrasi, tetapi API harus dinyalakan ulang supaya berlaku.
- ADR-0049: skala huruf baru (28/24/20/18/15/14/12), aplikasi jadi kolom 430 px di jendela yang lebih lebar, navbar tidak ikut membesar, mata di samping total, Dana Bebas pindah ke Ringkasan, dan filter periode di Aktivitas (`flowProvider`, `categoryReportProvider` kini per rentang hari, `report/domain/span.dart`). Text style `Simpul/...` di FigCraft masih ukuran lama.
- ADR-0050: detail dan ubah transaksi jadi satu sheet (`journal_detail_screen.dart`; `journal_edit_screen.dart` dihapus, `/journal/:id/edit` dialihkan), terkunci dulu lalu dibuka satu tombol; batalkan di bawah tanpa dialog. Catatan dan kategori saja: `updateJournal` (PATCH); selain itu amend yang membawa keduanya. Sakelar IDR/USD di baris atas Home tanpa efek tekan (`core/design/quiet_tap.dart`), nominal berubah tanpa menggeser kartu (`fit_line.dart`), kurs muncul saat total diketuk di USD. Tombol Ringkasan pindah ke kartu Kekayaan bersih. Kalender di dalam form: `DayRow` di `range_calendar.dart`; sheet tetap tinggi: `KeepHeightScroll`. Dialog tanggal tersisa di form aset; dialog konfirmasi hapus tersisa di tagihan, Budget, Wallet, aset dan kartu.
- Selisih spec dan kode: draft offline (FR-TXN-13) belum ada di aplikasi.
- FigCraft: halaman "15 Yang berubah (26 Des)" di `simpul-perbandingan.figcraft` (gitignored) menaruh layar lama di samping S118 s.d. S132, layar aplikasi per 26 Desember (hanya mode terang). Layar lama di halaman 1 tidak diubah.
- ADR-0044: satu tombol Tambah di Wallet, kartu member lewat menu judul (`features/cards/presentation/member_cards.dart`; tumpukan biasa, bisa dikelompokkan per kategori: ADR-0045, migrasi 00017 menunggu review), satu baris filter dan pencarian di Activity, chart pemasukan dan transfer, detail transaksi satu halaman penuh. ADR-0043 poin 3 s.d. 6 (halaman Tagihan) dan pembaruan FigCraft belum dikerjakan.
- Belum ada: ubah nama atau hapus Space, transfer antar Space, mata uang selain IDR dan USD (butuh sumber kurs dan ADR).

Coba di iPhone (PWA, Wi-Fi yang sama dengan Mac): `flutter build web --release --no-web-resources-cdn --dart-define=API_BASE_URL=/api/v1 -o build/web-hp`, lalu nyalakan `api-hp` (127.0.0.1:8090) dan `web-hp` (5070) dari `.claude/launch.json`. `.claude/phone_server.py` menjawab HTTP dan HTTPS di port yang sama dan meneruskan `/api/` ke API, dan mengompres JS serta WASM; sertifikat HTTPS-nya buatan sendiri, jadi browser memberi peringatan sekali. Hanya untuk development. Jangan pakai port 5060: browser memblokirnya.

Pasang di iPhone owner lewat kabel (ADR-0066), dari `apps/mobile`:

1. Sekali saja: `echo 'DEVELOPMENT_TEAM = <id tim>' > ios/Flutter/Signing.xcconfig` (di-gitignore; id tim ada di Xcode > Settings > Accounts).
2. `flutter run --release --dart-define=API_BASE_URL=http://<nama Mac>.local:5070/api/v1`, dengan `api-hp` dan `web-hp` menyala.
3. Di iPhone: percayai akunnya di General > VPN & Device Management, lalu izinkan Local Network. Tanpa izin itu app terbuka tetapi tidak tersambung ke API.

Dengan Apple ID gratis pasangannya habis setelah 7 hari. Saat memasang, Mac harus bisa menghubungi server Apple; kalau Xcode gagal login dengan kode -1001, coba jaringan lain (hotspot). Selama Xcode terbuka ia menyalin beberapa GB data debug dari iPhone ke `~/Library/Developer/Xcode/iOS DeviceSupport`.

Gambar kartu tidak ada di git (repo publik). Bangun ulang dengan `scripts/build-card-art.py`; tanpa itu kartu tampil polos.

## Belum selesai

1. ~~Merge PR #10 setelah dicek owner.~~ Sudah di-merge.
2. Review TKT-08 baris demi baris (daftar di bagian "TKT-08" di bawah) dan putuskan sisa field skema ADR-0020 (`accounts.card_skin`).
3. Gambar kartu bank (ADR-0021): sesi lokal di Mac mengumpulkannya ke FigCraft dan `docs/design/figcraft/card-art/`; menyalin ke `apps/mobile/assets/cards/` plus `SOURCES.md` menunggu review owner. Repo harus tetap private selama gambar ada di repo.
4. PR #4 design system ditutup tanpa merge (2026-12-15). Token Amethyst `#4A20D8` + netral Batu dari `docs/design/colors/` dibangun ulang saat design disetujui owner.
5. ~~Masih perlu ADR sebelum kode: input suara (voice entry).~~ ADR-0031.
6. Logo: splash mockup masih placeholder `[LOGO]`. Minta owner, jangan dibuat sendiri.
   Splash beranimasi (benang digambar, diikat jadi simpul, lalu wordmark) memakai simpul layar Welcome, bukan logo; keyframe di FigCraft (`S01a` s.d. `S01c`, kiri `S01 Splash`). Splash kini bertahan minimal 1,7 dtk walau sesi cepat siap (`splashDuration`); owner boleh memendekkannya.
   Welcome kini pager lima slide (simpul, kartu, Budget dan Dana Bebas, catat tiga langkah, bukan bank) di atas panel aksi tetap (ADR-0023, Proposed): Monveo untuk pola, Worthful untuk teks. Mockup FigCraft: `S02b` (Welcome baru) dan `S00a` s.d. `S00d` (isi slide). Belum ada: input suara (butuh ADR), progress bar dan layar "all set" ala Worthful untuk setup (catatan untuk TKT-07).
7. `docs/design/references/` belum di-commit atau dibackup. Putuskan: commit (berat), Git LFS, atau simpan di luar repo.
8. ~~Buka PR TKT-11 setelah PR #14 di-merge.~~ PR #15 sudah di-merge.
9. Owner mereview D-73 (default TKT-11) di PR TKT-11.
10. D-75 (default TKT-07) sudah disetujui owner 2026-12-16; yang tersisa hanya review kode baris demi baris di bagian "TKT-07 backend" dan "Sambungan API mobile" di bawah.
11. ~~Buka PR untuk branch `tkt-07-connect-api`.~~ PR #17 sudah di-merge.
12. Review baris demi baris yang masih menunggu owner: matematika budget TKT-14 (BR-29, BR-46), kunci dan idempotency TKT-12, urutan dan kursor riwayat TKT-13.
13. TKT-15 backend: review baris demi baris yang menunggu owner: migrasi 00008 (`journal_guard` kini juga mengizinkan `category_id`), `AllocateJournal` dan amend ALLOCATION (kunci akun, Free Funds pada net), tes balapan 20 goroutine. Default produk di D-85. Sisi mobile selesai di branch `tkt-15-mobile` (D-89, menunggu review owner): layar Alokasi (S36) dengan Repeat last dan Fill shortfalls, tombol Alokasikan di Home dan di snackbar setelah pemasukan. Belum: layar hasil S35, chip kategori di Add, penolong sel minus (FR-TRF-09).
14. ~~Sisi mobile TKT-14~~ Selesai di branch `tkt-14-mobile` (D-88, menunggu review owner): angka Home dari `/budget/current` dan `/reports/summary`, Activity dari `GET /journals` (halaman pertama). Review transfer sudah tersambung sejak TKT-07. `load()` tetap 2 + N request plus dua bacaan periode; satu bacaan butuh perubahan backend. Belum: muat lebih banyak di Activity, baris untuk alokasi, penyesuaian, transfer FX dan koreksi.
15. TKT-16 backend (PR #31): review baris demi baris yang menunggu owner: migrasi 00011 (`journal_guard` mengizinkan `recurring_item_id` berubah hanya ke null, karena `ON DELETE SET NULL` adalah UPDATE), `recurring.Service.Settle` (urutan kunci: idempotency, user demo, akun, lalu baris item; baris dibaca ulang dan `updated_at` dibandingkan, selisih berarti 409 `VERSION_CONFLICT`), `ledger.EntryTx` (jalur income dan expense di dalam transaksi pemanggil), `recurring.DueBy` dan `Occurrences` (BR-31, BR-46), `MonthlyEquivalent` (BR-34, kalikan dulu baru bagi). Default produk di D-86 (anchor boleh sampai 366 hari lalu, total bulanan hanya EXPENSE, item mata uang asing tidak masuk total sampai TKT-19, settle maju satu kemunculan). Sisi mobile selesai di branch `tkt-16-mobile` (D-90, menunggu review owner): daftar dan total bulanan, buat, tandai dibayar atau diterima dengan satu kunci per percobaan yang sama, jeda, lanjutkan, hapus, dan kartu 7 hari di Home. Belum: ubah jumlah, siklus atau tanggal item yang ada, "Tandai diterima" membuka Alokasi (menunggu TKT-15 mobile), chip kategori dan catatan di form, undo-settle (void jurnal tidak memundurkan tanggal jatuh tempo).
16. TKT-18 backend (PR #32): hanya audit BR-29 dan tes tambahan, tanpa perubahan kode produksi dan tanpa migrasi (D-82). Review: matematika BR-29 di `budget.Schedule.RequiredPerPeriod` dan `envelope.fillRequired`. Sisi mobile selesai di branch `tkt-18-mobile` (D-91, menunggu review owner): tile "Target baru" di daftar Budget (form membuat Budget SAVINGS lewat `POST /envelopes`, lalu mengalokasikan jumlah awal lewat `POST /allocations` dengan satu kunci per percobaan; Budget yang sudah terbuat dipakai lagi saat percobaan ulang), progres, tanggal dan "sisihkan tiap periode" dari server di detail Budget, dan langkah tur keempat untuk target. Belum: ubah atau hapus target, spotlight putih, tipe Saving di wizard O05, nilai per periode untuk target di data contoh. Review: `JournalAttempt` + `_created` di `target_form_screen.dart`, dan `limitMinor` 0 untuk SAVINGS tanpa target di `money_mapper.dart`.
17. TKT-17 backend (PR #36): review baris demi baris yang menunggu owner: `db/queries/reports.sql` (ListDailyFlow: reversal dihitung menurut tipe jurnal aslinya dan membawa tanggal aslinya, jadi void hilang dari periodenya sendiri, BR-24; amend dihitung sekali; hanya INCOME dan EXPENSE; jendela dibatasi pada `journal_entries.occurred_at` agar `ix_journal_user_time` terpakai), `report.ShareTenths` (bagi bulat dengan pembulatan half-even, BR-39), `report.Service.read` (satu transaksi read-only REPEATABLE READ per request). Tanpa migrasi. Default di D-81: jurnal mata uang asing dikeluarkan dan ditandai (`foreignCurrencyExcluded`, `excludedJournalCount`) karena `fx_rates` baru ada di TKT-19; `displayCurrency` selain mata uang dasar ditolak 400 `UNSUPPORTED`; nilai bersih = saldo akun aktif mata uang dasar (aset menyusul di TKT-20); share rasio dalam persepuluhan persen. Belum ada: konversi kurs per tanggal jurnal dan `approximated` (TKT-19), sisi mobile (layar Laporan masih data di memori). Laporan per Budget, per kategori dan kalender dipotong (D-66).

## UI mobile: Tagihan, Kekayaan, Kartu member, tur produk (2026-12-17)

Branch `claude/figcraft-dark-light-prototype-9ceb7a`. Rencana: `docs/superpowers/plans/2026-12-17-mobile-bills-wealth-cards-ui.md`. Layar mengikuti FigCraft (ADR-0022), terang dan gelap, data di memori sampai endpoint-nya ada (TKT-16, TKT-20, TKT-21): demo dengan data contoh melihat contoh, user lain mulai kosong.

- `/bills`, `/bills/new` (S57 sampai S59), `/wealth`, `/wealth/assets`, `/wealth/assets/new` (S50, S55, S56), `/cards`, `/cards/new`, `/cards/:id` (S60 sampai S62), tur produk (T01 sampai T06; seen flag di `flutter_secure_storage`, ulang dari Pengaturan).
- FigCraft: file `simpul-perbandingan.figcraft` (lokal) sudah punya halaman terang dan gelap lengkap dengan prototype per alur dan per tombol (Home, welcome, catat). Cadangan: `simpul-perbandingan.backup-sebelum-prototype.figcraft`.

Perlu keputusan owner atau ADR sebelum dibangun:

| Hal | Catatan |
| --- | --- |
| QR di kartu member | FR-CRD-01 menyebut QR; butuh encoder sendiri atau paket baru: ADR-0024 (Accepted 2026-12-22, sudah dibangun di TKT-46) |
| Pola desain kartu (Cincin, Gelombang, Kotak, Polos) | Ada di mockup, tidak ada di FR-CRD-01 atau API; dilepas dari form di TKT-21 mobile (D-84) |
| Welcome 4 slide (S02a sampai S02d) | Spec dan ADR-0022 menetapkan welcome satu layar |
| Spotlight putih di tur (T04, T05) | Tidak dibangun; tur punya langkah target (D-91) tetapi tetap kartu dengan scrim, tanpa lubang di sekeliling widget |
| Kecerahan layar saat kartu terbuka (FR-CRD-04) | Selesai di TKT-21 mobile lewat channel native, tanpa plugin |

Ditunda dengan sengaja (hasil review):

- FR-REC-04: kartu tagihan jatuh tempo 7 hari di Home belum ada. (Sejak ADR-0043 daftar Tagihan dibagi per bulan.)
- FR-REC-01: ubah, jeda, hapus, kategori dan catatan tagihan (endpoint sudah ada sejak TKT-16 backend, layar belum disambung); FR-REC-02 total ekuivalen bulanan; "Tandai diterima" belum membuka Alokasi pemasukan (TKT-15, TKT-16).
- BR-41: batas 50 tagihan belum dipasang (kartu dan 100 aset sudah).
- Aset: jenis Utang, mata uang kutipan, suku bunga dan tanggal jatuh tempo sudah tersambung di mobile (`tkt-20-wealth-mobile`).
- Kartu: ubah kartu dan urutan manual sudah ada di TKT-21 mobile.
- Tiga controller dalam memori mengulang pola reset sesi dan sampel; satukan saat endpoint pertama datang.

## TKT-21 mobile: kartu member (2026-12-18)

Branch `tkt-21-member-cards-mobile` (PR #34), dari `tkt-21-member-cards` (PR #33). Rencana: `docs/superpowers/plans/2026-12-18-tkt-21-member-cards-mobile.md`. Keputusan default: D-84 (menunggu review owner).

- Layar `/cards`, `/cards/new`, `/cards/:id`, `/cards/:id/edit` memakai `GET/POST/PATCH/DELETE /cards` lewat `CardsRepository` (`features/cards/data/`). Daftar, buat, ubah (halaman sendiri), favorit, geser urutan (menu detail, `sortOrder` dinomori ulang), hapus dengan konfirmasi. Loading, error dengan tombol coba lagi, kosong, dan banner "salinan tersimpan" saat offline. `LIMIT_REACHED`, `NOT_FOUND`, dan jaringan putus jadi pesan dengan langkah perbaikan; `VALIDATION_FAILED` tampil di bawah field-nya.
- Demo sample dan user yang belum onboarded di server memakai `InMemoryCardsRepository` (tanpa panggilan API); user nyata mulai kosong. Titik override tes: `apiCardsRepositoryProvider`, `cardsCacheProvider`, `screenBrightnessProvider`.
- Kode digambar lokal untuk CODE128, EAN13, CODE39. Kartu QR (dari klien lain) menampilkan nomor dan catatan; QR tidak ditawarkan di form.
- Salinan offline: `CardsCache`; Android = satu entri `flutter_secure_storage` (terenkripsi Keystore), PWA = tidak menyimpan apa pun. Dihapus saat logout dan hapus akun (`SessionController`). Nomor kartu tidak pernah ke log.
- Kecerahan (FR-CRD-04): channel `id.simpul.simpul/brightness` di `MainActivity.kt` (kecerahan jendela, tanpa izin, tanpa paket); PWA hanya petunjuk. Kotlin dikompilasi lewat `flutter build apk --debug`, belum dijalankan di perangkat.
- Pola desain kartu (Cincin, Gelombang, Kotak, Polos) dilepas dari form karena API tidak punya field-nya; pola kini diturunkan dari id kartu. Batas nama 60 dan catatan 140 (API), bukan 40.

Saat itu menunggu keputusan owner (sudah diputuskan 2026-12-22: ADR-0024 Accepted, ADR-0025 Accepted untuk PWA): ADR-0024 (encoder QR: paket `qr`, tulis sendiri, atau buang QR) dan ADR-0025 (salinan offline PWA: IndexedDB dengan kunci tak-ekstrak, terima tanpa enkripsi, atau tanpa offline PWA; apakah drift tetap dipakai di Android). Belum bisa dilihat berjalan: layar di perangkat atau emulator Android sungguhan (kecerahan, Keystore), dan PWA.

## MVP di HP (branch `mvp-phone-trial`, mulai 2026-12-22)

Tujuan: app Flutter tersambung ke API yang sudah ada dan bisa dicoba di HP. Tanpa fitur backend baru; endpoint yang belum ada atau kontraknya beda berarti berhenti dan tanya owner. Klien Dart (`packages/api_client_dart`) sudah sinkron dengan `packages/contract/openapi.yaml` (keduanya terakhir berubah di commit `ec2bbb5`), jadi tidak perlu generate ulang. Status di bawah dari membaca kode, belum dari mencoba di HP.

| # | Layar | Endpoint | Status sekarang | Yang dikerjakan |
| --- | --- | --- | --- | --- |
| 1 | Login/onboarding sampai Home | `/auth/login`, `/auth/register`, `/auth/demo`, `/onboarding/catalog`, `/onboarding/complete`, `/accounts`, `/envelopes` | **Selesai (2026-12-22).** Alur register, onboarding dan daftar akun dicek langsung ke API lokal lewat curl. Layar sudah punya state loading dan error (tes `login_screen_test`, `register_screen_test`, `setup`). Penghalang uji di HP ditutup: build debug dan profile boleh HTTP polos (`usesCleartextTraffic`), build release tidak (tes `android_manifest_test`). | Tidak ada lagi. Dicoba di HP: lihat "Cara coba di HP" di bawah. |
| 2 | Catat pemasukan dan pengeluaran | `POST /journals/income`, `POST /journals/expense` | **Selesai (2026-12-22), tanpa perubahan kode.** Expense dan income dicek ke API lokal (saldo akun dan sel berubah). Layar sudah punya state: tidak ada akun (kosong), mengirim (tombol berhenti), sukses, dan error per kode (dana kurang, Budget diarsipkan, validasi, umum) lewat `journal_attempt.dart`; 26 tes di `test/record` membahas key idempotency, kirim ulang, dan sample tanpa panggilan API. | Tidak ada. |
| 3 | Daftar transaksi dengan saldo berjalan | `GET /journals?accountId=&cursor=` (`runningBalanceMinor`, `nextCursor`) | **Selesai (2026-12-22).** Activity di mode server punya baris pilihan "Semua" dan tiap Wallet. Memilih Wallet memuat riwayatnya (Pocket ikut) dengan baris "Saldo ..." per transaksi, tombol "Muat lebih banyak" untuk halaman berikutnya, state loading, kosong, error dengan coba lagi, dan gagal muat halaman berikutnya yang menjaga baris lama. Dicek ke API lokal. Mode sample tidak punya pilihan Wallet (D-75). | Baris ALLOCATION, ADJUSTMENT, OPENING_BALANCE dan koreksi belum jadi baris (shortcut lama di `activityOf`), jadi saldo bisa melompat di antara dua baris yang terlihat. Masuk "Setelah MVP". |
| 4 | Saldo per Budget dan Pocket | `GET /accounts`, `GET /accounts/{id}`, `GET /envelopes`, `GET /budget/current` | **Selesai (2026-12-22).** `load()` dijalankan ke API lokal lewat klien Dart dan angkanya cocok (Wallet, Dana Bebas, Budget). Celah ditemukan dan ditutup: Budget yang belum berisi uang tidak muncul sama sekali, karena daftar dibentuk dari sel akun; kini tampil dengan sisa 0 dan limitnya (`_withEmpty` di `money_mapper.dart`, tes di `money_mapper_test`). State loading, error dan banner gagal muat ulang sudah ada (`server_money_view_test`). | Budget tanpa uang belum bisa dipilih di layar catat (daftar pilihan berasal dari sel akun); isi dulu lewat Alokasikan. Masuk "Setelah MVP". |
| 5 | Laporan: total masuk dan keluar bulan ini | `GET /reports/cashflow?granularity=month&from=<tgl 1>&to=<tgl terakhir>` | **Selesai (2026-12-22).** Layar `/report` (Lainnya > Laporan): bulan kalender, default bulan ini, panah ke bulan sebelumnya dan berikutnya (berikutnya mati di bulan ini), masuk, keluar dan selisih, state loading, error dengan coba lagi, kosong, dan catatan jurnal mata uang asing yang tidak dihitung. Dicek ke API lokal (Des 2026: masuk 3.000.000, keluar 150.000). Mode sample memakai angka Home dan tidak memanggil API (D-75). | Bulan mengikuti tanggal HP, bukan zona waktu profil (shortcut di `report_screen.dart`). |

### Cara coba di HP (Android)

1. Di Mac: `make dev-db`, lalu `cd apps/api && make run`. `.env` harus berisi `CARD_ENC_KEY` (nilai dev ada di `.env.example`). API mendengarkan di semua antarmuka pada port 8080.
2. HP dan Mac satu jaringan Wi-Fi. Cari IP Mac: `ipconfig getifaddr en0`.
3. `cd apps/mobile && flutter run -d <id-hp> --dart-define=API_BASE_URL=http://<ip-mac>:8080/api/v1`. Build debug dan profile boleh HTTP polos; build release tidak.
4. Alur: Welcome, Daftar, wizard setup (penghasilan, Wallet, Pocket, Budget, tinjau), Home. Lalu Catat pemasukan dan pengeluaran, Aktivitas (pilih Wallet untuk saldo berjalan), tab Wallet (Pocket dan Budget), Lainnya, Laporan.
5. Masuk dengan Google tidak tersedia tanpa `GOOGLE_WEB_CLIENT_ID`; pakai email dan kata sandi.

### Setelah MVP

Hal di luar scope (FX, Wealth, splash, gambar kartu bank, animasi) yang ketemu selama pengerjaan dicatat di sini, tanpa dikerjakan.

- Angka masuk dan keluar di Home berasal dari periode penghasilan (`/reports/summary`), sedangkan layar laporan memakai bulan kalender. Beri label periode di Home supaya dua angka itu tidak terbaca sebagai hal yang sama.
- Riwayat Wallet menyembunyikan baris ALLOCATION, ADJUSTMENT, OPENING_BALANCE dan koreksi; saldo berjalan dari server tetap benar, tapi dua baris yang terlihat bisa berselisih lebih dari jumlahnya. Tambahkan baris-baris itu bersama layar koreksi.
- Layar catat hanya menawarkan Budget yang punya sel di akun itu; Budget baru tanpa uang tidak bisa dipilih untuk pengeluaran sampai dialokasikan. Server mengizinkan pengeluaran dari sel kosong (BR-03).
- Dialog konfirmasi: `core/design/confirm_dialog.dart` dipakai batal transaksi, arsip Wallet dan arsip Budget; dialog hapus di Tagihan, Kekayaan dan Kartu masih salinan sendiri, pindahkan ke helper itu saat disentuh.
- Kelola Wallet dan Budget hanya di detail; Pocket belum bisa diubah nama, disesuaikan saldonya atau diarsipkan sendiri.
- TKT-19 mobile (FX, PR #47) sudah di-merge dan tidak bagian dari MVP; transfer antar mata uang tersedia di app tapi tidak diuji dalam MVP ini.

## Lanjutan MVP: fitur backend yang belum punya layar (branch `mvp-fitur-lanjutan`, 2026-12-22)

**Branch ini dibuat dari `mvp-phone-trial` (PR #48 belum di-merge). PR #48 harus di-merge dulu; PR ini baru bisa di-merge setelahnya.** Tanpa endpoint atau perubahan backend baru; kalau kontrak berbeda dari yang dibutuhkan, berhenti dan tanya owner.

Perbandingan OpenAPI dengan layar (dari panggilan klien Dart di `apps/mobile/lib`):

- Sudah punya layar, tidak dikerjakan ulang: alokasi pemasukan (PR #43), Tagihan dan recurring (PR #44), target tabungan (PR #46), transfer termasuk FX (PR #47), Kekayaan, Kartu member, ubah kata sandi dan hapus akun.
- Belum dipanggil dari app: `GET/PATCH /journals/{id}`, `POST /journals/{id}/reverse`, `POST /journals/{id}/amend`, `POST /accounts`, `PATCH /accounts/{id}`, `POST /accounts/{id}/adjust`, `POST /accounts/{id}/archive`, `GET/PATCH /envelopes/{id}`, `POST /envelopes/{id}/archive`, `GET /reports/ratio`.
- Kategori transaksi: tidak ada endpoint daftar kategori. Daftar sistemnya ada di `GET /onboarding/catalog` dan `categoryId` hanya dibaca di detail jurnal; laporan per kategori dipotong dari v1.0 (D-66). Nilainya rendah, tidak diusulkan.

| # | Fitur | Endpoint | Layar | Ukuran |
| --- | --- | --- | --- | --- |
| 1 | Koreksi transaksi: lihat detail, batalkan (void), ubah jumlah atau catatan | `GET /journals/{id}`, `POST /journals/{id}/reverse`, `POST /journals/{id}/amend`, `PATCH /journals/{id}` | Detail transaksi dari baris Aktivitas, konfirmasi batal, form ubah (memakai ulang layar catat) | L |
| 2 | Kelola Wallet: tambah Wallet atau Pocket, ubah nama, arsipkan, sesuaikan saldo | `POST /accounts`, `PATCH /accounts/{id}`, `POST /accounts/{id}/archive`, `POST /accounts/{id}/adjust` | Tombol tambah dan menu di tab Wallet dan detail Wallet, sheet sesuaikan saldo | M |
| 3 | Kelola Budget: ubah nama dan limit, arsipkan | `GET/PATCH /envelopes/{id}`, `POST /envelopes/{id}/archive` | Menu di detail Budget, form ubah | S |

Tidak dipilih: kartu rasio Budget (`GET /reports/ratio`, S), karena nilainya di bawah tiga di atas.

Status per fitur:

- 1. Koreksi transaksi: **selesai (2026-12-22).** Baris di Aktivitas dan Home membuka `/journal/:id`: detail, ubah catatan (`PATCH`), ubah jumlah untuk pemasukan dan pengeluaran (`POST .../amend`, akun, Budget, tanggal dan catatan tetap), batalkan dengan konfirmasi (`POST .../reverse`). Transaksi yang sudah dibatalkan atau diganti tidak menawarkan perubahan; transfer hanya bisa dibatalkan atau diberi catatan. State loading, error dengan coba lagi, kosong tidak berlaku, dan galat server (`ALREADY_REVERSED`, `NOT_REVERSIBLE`) punya pesan. Dicek ke API lokal. Belum: ubah tanggal, akun atau Budget (batalkan lalu catat ulang), ubah transfer, kategori.

- 2. Kelola Wallet: **selesai (2026-12-22).** Tab Wallet punya "Tambah wallet" (`/wallets/new`: pilih bank atau jenis, nama, saldo awal; mata uang dan boleh-tidaknya Budget ikut institusi) lewat `POST /accounts`. Detail Wallet punya Tambah Pocket, Ubah nama (membaca `version` lebih dulu, lalu `PATCH`), Sesuaikan saldo (`POST .../adjust`, hanya Wallet tanpa Pocket karena Wallet ber-Pocket tidak menyimpan uang, INV-9) dan Arsipkan dengan konfirmasi (`POST .../archive`; `ACCOUNT_NOT_EMPTY`, `LIMIT_REACHED`, `VERSION_CONFLICT` punya pesan). Hanya untuk user server, tidak untuk sample (D-75). Dicek ke API lokal. Belum: ubah nama, sesuaikan saldo dan arsip untuk Pocket sendiri, ubah institusi atau warna, ubah isBudgeted, urutan Wallet. Tombol sengaja di atas kartu, bukan di dasar halaman, karena bilah tab menutup dasar halaman tab (`extendBody`): jangan taruh kontrol di dasar halaman tab.

- 3. Kelola Budget: **selesai (2026-12-22).** Detail Budget (user server) punya Ubah nama, Ubah batas (Budget bertarget: Ubah target) dan Arsipkan dengan konfirmasi, di baris tombol paling atas. Ubah memakai `GET` lalu `PATCH /envelopes/{id}` dengan `version` yang baru dibaca; batas mempertahankan periodenya (bulanan bila belum punya), nol menghapus batas; `ENVELOPE_NOT_EMPTY` dan `NAME_TAKEN` punya pesan. Dicek ke API lokal. Belum: ubah jenis (Needs, Wants, Savings), ikon, warna, periode, tanggal target, urutan.

## TKT-19 mobile: transfer FX dan kurs (2026-12-22)

Branch `tkt-19-mobile`, dari `main`. Rencana: `docs/superpowers/plans/2026-12-22-tkt-19-mobile.md`. Keputusan default: D-92 (menunggu review owner). Tanpa perubahan backend.

- Transfer antar mata uang: bila dua akun beda mata uang, layar transfer (S37) menampilkan dua jumlah ("Kamu kirim" dan "Kamu terima"), kurs sendiri (kurs tersirat), kurs acuan dengan tanggalnya, dan peringatan 5% yang tidak memblokir. "Kamu terima" terisi dari kurs acuan sampai diketik sendiri; "Pakai kurs acuan" mengembalikannya. Tanpa kurs tersimpan atau pencarian gagal, jumlah diketik tangan. Panggilan lewat `MoneyRepository.transferFx` ke `POST /transfers/fx`, satu `Idempotency-Key` per percobaan yang sama (kunci ikut dua jumlah).
- Kurs: `features/fx/` (`fx_math.dart` BigInt: `convertMinor`, `impliedRate`, `deviates`; `FxRepository` API dan sampel; `fxLatestProvider`). Demo sampel dan user yang belum onboarded memakai kurs contoh Rp 16.250 (7 Des 2026) dan tidak memanggil server.
- Total: Home dan tab Wallet memakai `grandTotal` dari `GET /accounts` dengan keterangan "Kurs acuan <tanggal>" dan catatan kurs lama (lebih dari 4 hari) dalam kata-kata. Wallet asing tanpa kurs: total hanya menghitung Wallet mata uang utama dan menyebutnya. Home juga menyebut jumlah jurnal asing yang belum dihitung (`excludedJournalCount`) dan bila angka memakai kurs terdekat (`approximated`).
- Activity: `FX_TRANSFER` jadi satu baris ("A jadi B").
- Sampel: ada Wallet dolar tracking (Wise, US$250,00) agar demo bisa mencoba transfer; total sampel kini Rp 9.662.500 dan empat Wallet.
- Belum: Tagihan mata uang asing tetap di luar total bulanan (dihitung server, D-86), layar Laporan (TKT-17 mobile), toggle IDR/USD di Home dan tab Wallet, layar koreksi transfer FX, net worth di Home. Konversi laporan per tanggal jurnal (BR-35) menunggu backend.

## TKT-17 mobile: laporan lanjut (branch `tkt-17-mobile`, 2026-12-22)

**Branch ini dibuat dari `mvp-fitur-lanjutan`. Urutan merge: PR #48 dulu, lalu PR #49, baru PR ini (base tetap `main`).** Tanpa perubahan backend atau kontrak; endpoint yang kurang berarti berhenti dan tanya owner. Tanpa dependency chart baru (butuh ADR): batang digambar dengan widget sendiri.

Sudah ada, tidak dikerjakan ulang: layar Laporan bulan kalender dengan masuk, keluar, selisih, catatan jurnal asing (PR #48); jumlah jurnal asing dan `approximated` di Home (PR #47). Dipotong D-66: laporan kalender per hari, per Budget atau kategori, streak. `displayCurrency` selain mata uang dasar ditolak server (D-81), jadi tidak ada toggle mata uang di laporan; konversi per tanggal jurnal (BR-35) menunggu backend.

| # | Item | Endpoint | Layar | Ukuran |
| --- | --- | --- | --- | --- |
| 1 | Kartu rasio Budget: bagian Needs, Wants, Savings dari pengeluaran periode penghasilan, dibanding target, plus pengeluaran tanpa Budget | `GET /reports/ratio` | Kartu baru di layar Laporan (label periodenya, tidak ikut panah bulan); bar sendiri | M |
| 2 | Tren masuk dan keluar enam bulan terakhir | `GET /reports/cashflow` (`granularity=month`, satu panggilan) | Batang ganda per bulan di layar Laporan; ketuk batang memilih bulannya | M |
| 3 | Catatan jurnal asing menyebut jumlahnya (`excludedJournalCount`) di laporan bulan dan kartu rasio | sama, tanpa panggilan baru | Teks catatan yang ada | S |

Status:

- 1. Kartu rasio: **selesai (2026-12-22).** Di layar Laporan, di bawah kartu bulan: tiga baris (Kebutuhan, Keinginan, Tabungan) dengan jumlah, bagian dari total (satu desimal, hitung bulat dari `shareTenths`, tanpa float) dan "target N%", bar dengan tanda target, serta baris "Tanpa jenis Budget" bila ada. State: loading, kosong ("Belum ada pengeluaran di periode penghasilan ini."), error dengan coba lagi sendiri (bulan di atasnya tetap tampil). Tidak ikut panah bulan; dimuat ulang setelah jurnal baru. Dicek ke API lokal: 66,7%, 33,3%, 0% dan Rp 40.000 tanpa Budget cocok dengan fixture tes.
- 2. Tren: **selesai (2026-12-22).** Kartu "Enam bulan terakhir" di layar Laporan: satu panggilan `GET /reports/cashflow` (`granularity=month`, dari tanggal 1 lima bulan sebelum bulan ini sampai akhir bulan ini), batang ganda masuk dan keluar per bulan (tinggi piksel dari bilangan bulat, bulan yang ada uangnya tidak pernah hilang), bulan yang sedang dibuka disorot, ketuk bulan membuka bulan itu di kartu atas. State: loading, kosong (enam bulan nol), error dengan coba lagi sendiri. Enam bulan mengikuti tanggal HP dan tidak ikut panah (shortcut yang sama dengan bulan kalender). Dicek ke API lokal (deret enam bulan, Des 2026 keluar 940.000). Tanpa dependency chart.
- 3. Catatan asing: **selesai (2026-12-22).** Catatan di kartu bulan dan di kartu rasio menyebut jumlahnya ("3 transaksi mata uang asing belum dihitung di laporan ini.", dari `excludedJournalCount`; tanpa hitungan, teks lama). Kartu tren tidak punya catatan sendiri karena bulan yang dipilih sudah menunjukkannya. Belum: konversi per tanggal jurnal dan `approximated` di laporan (menunggu backend, BR-35).

Urutan: 1, 2, 3. Mode sample: tanpa panggilan API (D-75); kartu rasio dan tren disembunyikan di sample karena data contoh tidak punya jenis Budget per pengeluaran atau riwayat bulan lalu. Pengaturan `showRatioCard` belum ada di klien, jadi kartu selalu tampil untuk user server.

## TKT-31: data contoh demo (branch `tkt-31-demo-sample-data`, 2026-12-22)

Keputusan default: D-93 (menunggu review owner). Menyentuh backend (jalur tulis ledger lewat `ledger.EntryTx`) dan kontrak.

- Backend: `POST /onboarding/sample` (hanya user demo, `Idempotency-Key`, tanpa body, 201 `OnboardingResult`). Satu transaksi: jalur `complete` yang sama (profil, akun, Budget, alokasi), lalu satu pemasukan dan empat pengeluaran lewat `EntryTx`. Bukan demo 403 `DEMO_ONLY`, sudah onboarded 409, kunci yang sama mengulang 201 pertama. Kode: `internal/onboarding/sample.go`, tes di `service_test.go` dan `onboarding_http_test.go`. Dicek ke API nyata di port 8081 (Budget, akun, rasio, replay, 409, 403).
- Mobile: tombol Lanjut di layar mulai demo mengirim `POST /onboarding/sample` dengan satu kunci yang dipakai ulang sampai berhasil, menonaktifkan tombol selama mengirim, menganggap `ONBOARDING_ALREADY_COMPLETED` sebagai berhasil, dan menampilkan galat umum bila gagal. Setelah itu Home membaca server seperti user biasa; tidak ada lagi label "Data contoh".
- Yang perlu direview owner: `sample.go` (data dan urutan kunci), pemanggilan `EntryTx` dengan `ledger.NewService(nil, ...)` (EntryTx hanya memakai transaksi pemanggil), dan jalur tes `TestSample_*`.
- Belum: Tagihan di sampel (`recurring.Service` tidak punya varian dalam transaksi pemanggil, jadi langkah tur Tagihan dilewati), Wallet dolar (katalog tak punya bank USD, kurs perlu `fx_rates`), dan pembersihan jalur sampel dalam memori di mobile (`sampleDataProvider`, Wealth, Bills, Cards, Wallet dalam memori) yang kini tak terjangkau dari app dan hanya dipakai tes.

## TKT-33: ekspor CSV (branch `tkt-33-csv-export`, 2026-12-22)

Keputusan default: D-94 (menunggu review owner). Backend saja atas pilihan owner; tanpa migrasi.

- `GET /export/journals.csv` (user yang sudah onboarded, termasuk demo): satu baris per posting dengan kolom jurnal diulang, termasuk pembatalan dan perubahan; tanggal dalam zona waktu user; sel teks yang diawali `=`, `+`, `-`, `@`, tab atau CR diberi apostrof; `amount_minor` tetap angka bertanda. Respons `text/csv; charset=utf-8` dengan `Content-Disposition: attachment`. Kode: `internal/export`, query `db/queries/export.sql`, handler `internal/httpapi/export.go`.
- Dicek ke API nyata (port 8081): 401 tanpa token, 403 `ONBOARDING_REQUIRED` sebelum setup, file dengan header dan baris posting setelah setup.
- Perlu review owner: query `export.sql` (filter `user_id` di tiap join) dan keputusan D-94 (dibangun di memori dalam satu transaksi baca saja; tanpa BOM).
- Mobile (branch `tkt-33-mobile`, bertumpuk di PR backend): Pengaturan > Data > "Ekspor CSV" mengambil file lewat `ExportRepository` dan membukanya di lembar bagikan (`FileSharer` di `core/file_sharer.dart`). Pilihan owner: `share_plus ^13.3.1`, dicatat di ADR-0026 (ditulis dan di-commit sebelum dependency masuk; status Accepted atas pilihan owner di chat 2026-12-22). Di web desktop plugin mengunduh file; di ponsel memakai Web Share API. Hasil lembar bagikan tidak dilaporkan; gagal tampil sebagai snack bar galat umum. Baris tidak muncul untuk demo di data contoh dalam memori. Klien Dart dicek ke API nyata (nama file dan baris header benar).
- Belum: lembar bagikan dan unduhan web belum dicoba di perangkat atau peramban sungguhan (tes memakai `FileSharer` palsu).

## TKT-22: PWA polish (branch `tkt-22-pwa-polish`, 2026-12-22)

Tanpa perubahan backend atau kontrak. Hasil audit `apps/mobile/web` dan build web (`flutter build web --release --no-web-resources-cdn`, dicek di peramban pane pada 1280 dan 375 px):

| # | Item | Status | Ukuran |
| --- | --- | --- | --- |
| 1 | Manifest dan `index.html`: nama "Simpul", deskripsi, warna Amethyst (latar `#4A20D8` seperti penutup boot, tema `#F6F6F8`), `lang`, `id`, `scope`, kategori, `apple-mobile-web-app-capable` | **Selesai.** Tes `test/web/manifest_test.dart` | S |
| 2 | Bingkai ponsel di atas 600 px (spec 12.1) untuk seluruh app, termasuk bilah tab, sheet dan dialog; latar netral di sekelilingnya; app mengukur kolomnya, bukan jendela | **Selesai.** `core/design/phone_frame.dart`, dipasang di `MaterialApp.builder`; tes `test/design/phone_frame_test.dart`; dicek di peramban (kolom 430 px di tengah, 375 px penuh) | S |
| 3 | Lapisan kemampuan (`PlatformCapabilities`), petunjuk kecerahan di kartu untuk PWA | Sudah ada sejak TKT-21; tidak dikerjakan ulang | - |
| 4 | Prompt "Versi baru tersedia" dan cache | **Selesai (ADR-0027, diterima owner 2026-12-22).** Flutter 3.41 tidak lagi membuat service worker sungguhan (`flutter_service_worker.js` hanya stub yang mencabut dirinya), jadi `web/boot.js` memeriksa `version.json` (`no-store`) saat tab terlihat lagi dan tiap 30 menit, lalu menampilkan bar "Versi baru tersedia. Muat ulang" bila isinya berubah; `web/_headers` melarang cache untuk `/`, `/index.html` dan `/version.json`. Tes: `test/web/update_prompt_test.dart` (menjalankan `boot.js` di node; dilewati bila node tak ada). Dicek di peramban dengan build web nyata. **TKT-02D: pipeline deploy wajib memakai `flutter build web --build-number=<jumlah commit>`**, kalau tidak prompt tidak pernah muncul. Tanpa mulai offline untuk PWA | M |
| 5 | Ikon | **Menunggu logo owner** (butir 6 "Belum selesai"). Ikon PWA masih ikon Flutter bawaan; jangan dibuat sendiri | S |
| 6 | Lewat iOS Safari | Belum: perlu perangkat atau simulator iOS. Meta iOS sudah ditambah (butir 1); status bar `black` dan `apple-touch-icon` 192 px (iOS ingin 180) menunggu ikon baru | S |

Catatan: `flutter test` kini memakai kolom 430 px untuk layar lebih dari 600 px (tampilan uji bawaan 800 px); 805 tes tetap lulus. Seluruh hal di tabel yang belum selesai adalah keputusan atau bahan dari owner, bukan pekerjaan yang tertunda di kode.


## Tiket berikutnya (spec 16, `docs/spec/16-delivery-plan-tickets-risks.md`)

| Tiket | Isi | Ukuran |
| --- | --- | --- |
| TKT-09 | Envelopes (Budget) dan cells: Dana Bebas saat registrasi, CRUD, tabel cell, list dengan total. Di-merge lewat PR #13 | M |
| TKT-10 | Ledger dan jurnal. Di-merge lewat PR #14 | L |
| TKT-11 | Transfers: transfer Budget, transfer antar akun satu mata uang, tes konkurensi (100 goroutine) dan properti (1.000 operasi acak). Di-merge lewat PR #15 | L |
| TKT-07 | Onboarding: catalog endpoint, institution catalog JSON, wizard setup (urutan ADR-0020, tipe budget ADR-0018; tur produk di TKT-34), complete atomik, route guard, draft persistence; layar Flutter accounts ikut di sini. Di-merge lewat PR #17 (backend dan penyambungan Flutter) | L |
| TKT-12 | Koreksi jurnal: detail, void, amend (INCOME, EXPENSE, transfer Budget dan akun), adjust, edit catatan. Di-merge lewat PR #18; amend FX_TRANSFER (TKT-19) dan ALLOCATION (TKT-15) sudah didukung | M |
| TKT-13 | Riwayat: `GET /journals` dengan filter, kursor dan jumlah berjalan. Di-merge lewat PR #19; indeks dan jumlah berjalan: issue #23 | M |
| TKT-14 | Budget engine: fungsi periode, angka periode per Budget, `GET /budget/current`. Backend di-merge lewat PR #20; sisi mobile belum | L |
| TKT-15 | Alokasi pemasukan: `POST /allocations`, `GET /allocations/last` dan `/shortfalls`, amend ALLOCATION, tabel `categories` (migrasi 00008) dengan `categoryId` di income, expense, PATCH jurnal dan `defaultCategoryId` di Budget. Backend selesai di branch `tkt-15-allocate-income` (belum di-merge); kartu Dana Bebas dan layar Alokasi (sisi mobile) belum. Default di D-85 | M |
| TKT-16 | Tagihan dan berulang: `GET/POST /recurring-items`, `PATCH/DELETE /recurring-items/{id}`, `POST /recurring-items/{id}/settle`, tabel `recurring_items` (migrasi 00011), `projection.incomeDueMinor` dan `billsDueMinor` di `/budget/current` (BR-31, BR-46), D-86. Backend selesai di branch `tkt-16-bills-recurring`; sisi mobile belum | M |
| TKT-17 | Laporan: `GET /reports/summary`, `/reports/cashflow`, `/reports/ratio` (BR-35, BR-39), baca saja, tanpa migrasi, D-81. Backend selesai di branch `tkt-17-reports`; konversi kurs menunggu TKT-19 dan sisi mobile belum | M |

Jadwal: beta 2027-04-30, rilis publik 2027-06-30, 20 jam/minggu, cut list di spec 16.6.

## Keputusan penting yang perlu diingat

- Backend Go saja (Gin + oapi-codegen, pgx + sqlc, goose). Tanpa ORM, tanpa service kedua.
- Flutter satu codebase: APK Android + PWA untuk iPhone dan desktop. Tanpa App Store.
- Model sel: budget (envelope) per user, saldo per (wallet/pocket, budget), jurnal + posting append-only.
- Istilah UI = istilah kode (ADR-0020): account = Wallet, child account = Pocket, envelope = Budget, Free Funds = Dana Bebas. Hierarki: Total aset > Wallet > Pocket (opsional) > Budget.
- IDR + USD, kurs ECB otomatis harian, laporan mengonversi per tanggal transaksi.
- Migrasi inkremental per tiket (D-52).

## Keputusan desain (dari mockup, ringkas)

- Palet Amethyst `#4A20D8` (tint/shade/tone), netral Batu, tanpa kuning. Dark mode pakai tint (primary = amethyst/400). Merah hanya untuk aksi destruktif.
- Tipografi Plus Jakarta Sans, skala 4 px (12/16, 16/24, 20/28, 24/32, 28/36, 32/40, 40/48).
- Navbar pill gelap, ikon saja: Home, Wallet, + (tengah), Aktivitas, Kekayaan. Aktif = lingkaran ungu, ikon putih.
- Home: avatar + nama (buka Pindah Space), tombol api (Streak/Reminder/Badge), hero maks 3 baris (Total saldo, angka, kalimat Dana Bebas), kartu aktif, Terpakai/Masuk, Budget per kategori, transaksi terbaru.
- Tambah item = satu kartu putus-putus dengan + di tengah.
- Setup v4: welcome "Uangmu, diikat jadi satu simpul" (animasi garis), O02–O07 dengan back kiri atas dan progress ring kanan atas; O03a–O03d pilih wallet bergaya tumpukan kartu.
- Skin bank tanpa logo (warna brand, motif orisinal, monogram), lihat `docs/design/skins/README.md`. Gambar kartu asli hanya untuk mockup (gitignored).
- Audit slop: `docs/design/audit/audit-001-2026-12-10.md` (temuan 1–14 sudah diperbaiki di mockup).

## TKT-06: yang harus kamu jalankan sendiri, dan yang ditunda

Dijalankan di Mac kamu (container sesi tidak punya Flutter, Dart, Docker, atau golangci-lint yang cocok):

```bash
cd apps/mobile && flutter gen-l10n && flutter analyze && flutter test
make generate
make lint test
```

- `flutter gen-l10n` harus menghasilkan diff nol di `apps/mobile/lib/l10n/gen/` (file itu ditulis tangan meniru generator untuk key `demoRateLimited`).
- `make generate` membuat ulang klien Dart untuk header `Retry-After` yang baru di `openapi.yaml`; commit hasilnya jika ada diff.
- Review baris demi baris: transaksi purge (`apps/api/internal/demo/service.go`), aturan proxy tepercaya (`apps/api/internal/config/config.go`, `apps/api/internal/httpapi/router.go`).
- Staging dan production (TKT-02D): isi `TRUSTED_PROXY_CIDRS` dan `CLIENT_IP_HEADER=CF-Connecting-IP` bersamaan; kosong keduanya berarti semua pengunjung berbagi satu IP dan demo ke-11 dalam sejam ditolak untuk semua orang.

Ditunda dengan sengaja:

| Hal | Ditunda ke | Alasan |
| --- | --- | --- |
| Batas demo BR-41 (20 rekening, 15 amplop, 25 kartu, 50 aset, 25 recurring, 500 jurnal) | TKT-08, 09, 10, 16, 20, 21 | Tabelnya belum ada; tiap tiket memasang batasnya sendiri (tertulis di spec 16) |
| Free Funds untuk user demo baru | TKT-09 | Tabel amplop belum ada (`shortcut:` di `demo.StartDemo`) |
| Limiter di Redis atau DB untuk lebih dari satu instance API (kunci IPv6 per /64 sudah ada sejak TKT-24) | sebelum ada instance kedua | Satu proses API di homelab sudah cukup untuk beta |
| `platform.Every`: log error shutdown dan alasan kegagalan di log (panic sudah dipulihkan sejak TKT-10) | keputusan owner | Tes `ErrorIsLoggedNotFatal` sengaja menjaga detail error keluar dari log (data pengguna) |
| ~~Job bersih-bersih lain di spec 8.6 (OTP, refresh token, audit log)~~ | Selesai di TKT-24 (D-87 butir 14) | Job `otp-purge` per jam, `retention-purge` harian |

## TKT-08: yang harus kamu jalankan sendiri, dan yang ditunda

Sudah dijalankan di Mac pada 2026-12-11, setelah merge `main` (TKT-06): `make generate` (klien Dart ikut di-commit, `AccountUpdate.version` tetap `int` wajib) dan `make lint test` (golangci-lint, `go test -race`, `flutter analyze`, tes Flutter) lulus.

Review baris demi baris:

- `apps/api/db/migrations/00004_accounts.sql`: foreign key komposit (`parent_account_id`, `user_id`, `currency`, `is_budgeted`) dengan `ON UPDATE CASCADE`, dan partial unique index untuk nama Wallet per institusi dan nama Pocket per Wallet.
- `apps/api/internal/account/service.go`, `Create`: urutan kunci (baris user dulu, lalu pohon parent) dan pengecekan batas 40/20.
- `apps/api/internal/account/update.go` dan `archive.go`: `LockAccountTree` dan pengecekan saldo nol.
- `apps/api/internal/httpapi/authmw.go`, `requireOnboarded`: 401 lawan 500, dan ekstensi kontrak `x-requires-onboarded`.

Yang perlu kamu tahu soal verifikasi:

- Belum ada user nyata yang bisa memanggil endpoint ini sampai TKT-07 mengisi `is_onboarded`; tes mengisinya lewat SQL. Pemakaian nyata pertama adalah TKT-07.

Pilihan default yang saya ambil (koreksi kalau tidak cocok):

- Pocket ikut dihitung dalam batas 40/20 akun.
- Mengarsipkan Wallet ikut mengarsipkan Pocket-nya.
- Akun yang sudah diarsipkan tidak bisa diedit (409 `ARCHIVED`).
- `isBudgeted` pada Pocket ditolak (mengikuti Wallet-nya).
- Nama Wallet unik per institusi, nama Pocket unik per Wallet.
- `totals` per mata uang, tanpa konversi.
- ~~Membuat Pocket di Wallet yang sudah berisi saldo dijawab 409 `ACCOUNT_NOT_EMPTY`.~~ Digantikan TKT-10: Pocket baru mengambil alih isi Wallet dalam satu jurnal ACCOUNT_TRANSFER.

Catatan review kecil yang sengaja ditunda:

- `GET /accounts/{id}` pada Wallet yang diarsipkan tidak mengembalikan Pocket-nya.
- Baris Pocket berubah tanpa kenaikan `version` saat institusi atau flag Wallet-nya berubah.
- Belum ada tes HTTP untuk nama kosong pada `POST /accounts`.
- Asersi 200 ms pada tes kunci arsip lemah; subkasus commit-nya yang menjaga perilaku sebenarnya.

Catatan untuk TKT-10 (urutan kunci):

- Baris akun dikunci urut naik menurut id. Baris user tidak boleh dikunci setelah baris akun.
- Pembuatan akun mengunci baris user dengan `LockUserForAccountLimit` (`FOR NO KEY UPDATE`), supaya tidak bentrok dengan `FOR KEY SHARE` dari cek foreign key `user_id`. Sebelumnya `FOR UPDATE`, dan PATCH Wallet (institusi dan `isBudgeted` sekaligus) bisa deadlock dengan pembuatan Pocket. Jangan kembalikan ke `LockUserForUpdate`; kunci itu tetap dipakai auth.
- Penghapusan akun (`auth/delete.go`: user dulu, lalu cascade ke akun) punya inversi yang sama.
- Arsip akun dan PATCH yang membawa `isBudgeted` juga mengunci baris user lebih dulu (TKT-09), supaya Pocket yang sedang dibuat tidak lolos dari kunci pohon.

Ditunda dengan sengaja:

| Hal | Ditunda ke | Alasan |
| --- | --- | --- |
| `cells` di detail akun; arsip dan toggle juga mengecek setiap sel | TKT-09 | Tabel sel belum ada |
| Riwayat jurnal di detail | TKT-13 | Butuh posting |
| Total gabungan terkonversi (`totals` sekarang per mata uang) | TKT-19 (selesai, PR #28) | Butuh kurs |
| ~~Kode institusi dicek ke katalog~~ | TKT-07 | Sudah: `catalog.Known` dipakai saat create dan update akun (branch `tkt-07-connect-api`) |
| Angka periode akun di header detail (ADR-0018 R5) | tiket setelah TKT-33 (belum dijadwalkan) | ADR-0018 Accepted (D-71) |
| Layar Flutter accounts | Bersama TKT-07 | Tidak terjangkau sebelum onboarding; container tanpa Flutter dan Dart |

## TKT-09: yang perlu kamu review, dan yang ditunda

Branch `tkt-09-envelopes` (dari `main`), PR #13 (terbuka). `make lint test` lulus di Mac pada 2026-12-14.

Review baris demi baris:

- `apps/api/db/migrations/00005_envelopes.sql`: trigger `users_free_funds` (Dana Bebas untuk setiap user, jalur apa pun) dan backfill user lama.
- `apps/api/internal/envelope/update.go`, `Archive`: urutan kunci baris user, semua akun (urut id), lalu envelope.
- ~~`apps/api/internal/account/service.go`, `lockParent`: Wallet yang selnya belum nol tidak boleh diberi Pocket pertama (INV-9).~~ Digantikan TKT-10: Pocket baru mengambil alih saldo dan sel Wallet (`MoveToPocket`).
- `apps/api/internal/account/update.go`, `checkCellsEmpty`, dan pemakaiannya di `archive.go`.

Ledger (TKT-10) membaca ulang `envelopes.is_archived` setelah mengunci akun, dan ada tesnya.

Ditunda dengan sengaja:

| Hal | Ditunda ke | Alasan |
| --- | --- | --- |
| `default_category_id` | tiket yang membuat `categories` | Tabelnya belum ada |
| Terpakai per periode, kontribusi wajib (BR-29), ringkasan riwayat | TKT-13 | Butuh posting dan periode pemasukan |
| `POST /envelopes/reorder` (FR-ENV-07, prioritas C) | belum dijadwalkan | `sortOrder` sudah bisa di-PATCH |
| Foreign key komposit sel ke user (seperti di `accounts`) | keputusan review | Skema mengikuti spec 8.3; hanya ledger yang menulis sel |
| PATCH Wallet (`isBudgeted` + institusi) mengubah Pocket dua kali | belum dijadwalkan | Hanya efisiensi. Deadlock dengan hapus akun terbukti dan diperbaiki di TKT-10 (lihat di bawah) |
| Validator nama dan warna diduplikasi di `account` dan `envelope` | saat ada pemakai ketiga | Sepuluh baris |

## TKT-10: yang perlu kamu review, dan yang ditunda

Branch `tkt-10-ledger-core` (dari `tkt-09-envelopes`), PR #14 (terbuka). `make lint test` lulus di Mac pada 2026-12-15 (API dan Flutter). Rencana: `docs/superpowers/plans/2026-12-15-tkt-10-ledger-core.md`. Pilihan default ada di D-72 (koreksi kalau tidak cocok).

Yang berubah 2026-12-15 (follow-up review PR #13/#14):

- Pilihan default TKT-10 dinomori ulang menjadi D-72 setelah merge `main` (D-71 dipakai ADR-0018/0019).
- `Idempotency-Key` berisi UUID nol (`00000000-...`) ditolak 400 `VALIDATION_FAILED`; sebelumnya dianggap "tanpa kunci" sehingga replay tidak terlindungi.
- Validasi income, expense dan create akun pindah ke dalam `idempotency.Run`: kunci yang sudah tersimpan dijawab dulu (replay 201, atau 422 `IDEMPOTENCY_KEY_REUSED` untuk body lain walau tidak valid, TC-API-024).
- Hanya Pocket aktif yang membuat Wallet menjadi induk (keputusan owner, D-72 nomor 9, BR-48, INV-9). Wallet yang semua Pocket-nya diarsipkan kembali menerima posting dan menampilkan saldonya sendiri; Pocket baru di Wallet itu memindahkan isinya dalam satu jurnal ACCOUNT_TRANSFER. Belum ada unarchive; kalau nanti dibuat, unarchive Pocket di bawah Wallet berisi dijawab 409 `ACCOUNT_NOT_EMPTY`.

Review baris demi baris:

- `apps/api/db/migrations/00006_ledger.sql`: tabel jurnal dan posting, trigger append-only (`journal_guard`, `posting_guard`), tabel `idempotency_keys`.
- `apps/api/internal/ledger/` (`ledger.go`, `post.go`, `open.go`): urutan kunci (kunci idempotency, baris user untuk demo, akun urut id, baru baca Budget), pengecekan saldo di SQL (`AddAccountBalance` tidak mengembalikan baris bila saldo akan negatif), `MoveToPocket` (satu jurnal ACCOUNT_TRANSFER, satu pasang posting per sel bukan nol).
- `apps/api/internal/idempotency/idempotency.go`: `Run` (kunci advisory per `user:key`, kunci kedaluwarsa dianggap tidak ada, upsert saat menimpa).
- `apps/api/internal/account/service.go`, `create`: Pocket pertama memindahkan isi Wallet; saldo awal; keduanya satu transaksi dengan kunci idempotency.
- `apps/api/internal/auth/delete.go`: urutan kunci baru (user `NO KEY UPDATE`, semua akun, baru hapus). Sebelumnya `FOR UPDATE` pada user dan terbukti deadlock dengan posting yang sedang berjalan (tes `TestDelete_DoesNotDeadlockWithAPostingInFlight`).

Yang perlu kamu tahu:

- `POST /accounts` sekarang selalu butuh `Idempotency-Key` (428 tanpanya). Klien Dart sudah di-generate ulang; belum ada layar yang memanggilnya (layar accounts ikut TKT-07).
- Batas jumlah 1 sampai 999.999.999.999 (FR-ONB-13), `occurredAt` wajib.
- Purge demo (`DeleteExpiredDemoUsers`, hapus massal) punya inversi kunci yang sama dengan hapus akun terhadap posting yang sedang berjalan. Postgres menggagalkan salah satu (40P01); job purge mencatat gagal dan mengulang satu jam kemudian. Belum diperbaiki karena jarang terjadi (demo yang sudah kedaluwarsa).
- Tidak ada query verifikasi INV-5: toggle budgeted pada saldo nol meninggalkan riwayat dalam bentuk lama, jadi query akan menandai data yang sah. Penjaganya tes layanan.

Ditunda dengan sengaja:

| Hal | Ditunda ke | Alasan |
| --- | --- | --- |
| `categoryId` pada jurnal, `recurring_item_id` | tiket yang membuat `categories` dan `recurring_items` | Tabelnya belum ada |
| Daftar dan detail jurnal | TKT-13 dan TKT-12 | Di luar TKT-10 |
| Transfer, alokasi, void, amend, adjust | TKT-11, 12, 15 | Tiket sendiri; tes konkurensi 100 goroutine dan tes properti 1.000 operasi ikut TKT-11 |
| Batas saldo akun (overflow int64 setelah sekitar sembilan juta posting maksimal) | bila pemakaian mendekati | `shortcut:` di `ledger.go` |
| ~~Job rekonsiliasi harian~~ | Selesai di TKT-24 | `(*ledger.Service).Reconcile` (job `reconcile` dan `POST /admin/reconcile`) |

## TKT-11: yang perlu kamu review, dan yang ditunda

Branch `tkt-11-transfers` (dari `tkt-10-ledger-core`, bertumpu pada PR #14). Pilihan default ada di D-73 (koreksi kalau tidak cocok).

Review baris demi baris:

- `apps/api/internal/ledger/transfer.go`: urutan kunci (kunci idempotency, baris user demo lewat `begin`, akun urut id lewat `LockAccountsByID`, baru baca Budget) dan aturan Budget (sumber tanpa `fromEnvelopeId` = Dana Bebas, target tanpa `toEnvelopeId` mengikuti BR-14, `CELL_OVERSPENT`, `ACCOUNT_HAS_POCKETS`, `ARCHIVED`).
- `lockLeaves` di `apps/api/internal/ledger/ledger.go`: mengunci akun daun yang terlibat.
- Tes konkurensi (TC-API-040: 100 goroutine saling silang A ke B dan B ke A, tanpa deadlock, total tetap) dan tes properti (TC-API-041: 1.000 operasi acak, seed tetap dan seed acak).

Yang perlu kamu tahu:

- Kunci idempotency yang sudah tersimpan dijawab sebelum validasi, sama seperti TKT-10.
- Transfer antar mata uang berbeda dijawab 400 `CURRENCY_MISMATCH`; `POST /transfers/fx` melayaninya sejak TKT-19 (PR #28).

Ditunda dengan sengaja:

| Hal | Ditunda ke | Alasan |
| --- | --- | --- |
| Transfer FX (mata uang berbeda) | TKT-19 (selesai, PR #28) | Butuh kurs |
| Layar transfer beserta review sudah ada di PR #16 `tkt-14-home-ui` (data in-memory), belum terhubung ke API | TKT-14 | Klien Dart sudah di-generate; menyambungkannya ke `POST /transfers/*` ikut TKT-14 (D-73 butir 6) |
| Alokasi, reversal, amend, adjust di tes properti | TKT-12 dan 15 | Operasinya belum ada |

## TKT-07 backend: yang perlu kamu review, dan yang ditunda

Branch `tkt-07-connect-api` (dari `tkt-14-home-ui`, bertumpu pada PR #16; belum ada PR). Isinya: backend onboarding (`GET /onboarding/catalog`, `PATCH /me`, `POST /onboarding/complete`) dan, sebagai fase kedua di branch yang sama, penyambungan layar Flutter ke API. Pilihan default ada di D-75 (disetujui owner 2026-12-16). Kontraknya ada di `docs/spec/09-api-contract.md` bagian 9.3 ("TKT-07 builds"); rencananya di `docs/superpowers/plans/2026-12-15-connect-mobile-to-api.md`.

Review baris demi baris:

- `apps/api/internal/onboarding/service.go`: `Complete` berjalan di dalam `idempotency.Run`, jadi urutan kuncinya: kunci advisory idempotency, baris user (`LockUserForAccountLimit`, `NO KEY UPDATE`, sama dengan `PATCH /me` dan create akun), baru baris akun. Setelah kunci user: cek `is_onboarded` (409 `ONBOARDING_ALREADY_COMPLETED`), tulis profil, buat Wallet lalu Pocket, buat Budget, satu jurnal `ALLOCATION` per akun alokasi, lalu `MarkUserOnboarded`. Semuanya satu transaksi; error apa pun membatalkan semuanya.
- Perhatikan satu hal soal urutan kunci akun: akun yang dikunci untuk alokasi (`LockAccountTree`) dikunci menurut urutan pertama muncul di request, bukan urut id naik seperti di `ledger/transfer.go`. Alasannya baris-baris itu baru di-INSERT oleh transaksi ini sendiri, jadi tidak ada transaksi lain yang bisa memegang atau menunggunya. Kalau kamu tidak setuju, ubah jadi urut id.
- `validate` di file yang sama: semua referensi dan batas dicek sebelum ada penulisan (`parentRef` tidak dikenal, menunjuk Pocket, atau muncul belakangan; `clientRef` ganda; alokasi ke Wallet yang punya Pocket, ke akun tracking, atau ganda; Wallet yang dapat Pocket wajib `openingBalanceMinor` 0, D-75 nomor 9). Cek profil dipakai bersama dengan `PATCH /me` (`ProfileUpdate.Check` dan `auth.IncomeAnchor` di `auth/update_profile.go`).
- `apps/api/internal/ledger/allocate.go`: `Allocate` menulis satu jurnal `ALLOCATION` (satu posting negatif ke Dana Bebas untuk totalnya, satu posting positif per baris). Dana Bebas tidak boleh negatif di sini (409 `INSUFFICIENT_FUNDS`, ditemukan setelah jurnal ditulis, jadi pemanggil wajib rollback), akun yang diarsipkan ditolak, Wallet yang punya Pocket aktif ditolak (INV-9).
- `apps/api/internal/account/service.go` dan `apps/api/internal/envelope/service.go`: `CreateTx` (create di dalam transaksi pemanggil), `ValidateCreate` diekspor; cek `institutionCode` ke katalog di create dan update akun.
- `apps/api/internal/auth/update_profile.go`: `PATCH /me` (nama 1 sampai 60 rune, `null` dihitung tidak dikirim, DAILY menghapus anchor). Rasio dan "show ratio card" belum bisa di-patch.
- `apps/api/internal/catalog/` (`catalog.json`, 29 institusi; hanya kode, nama, tipe, mata uang, budgeted) dan `apps/api/internal/httpapi/onboarding.go`.
- Tes: `onboarding/service_test.go` (hasil, dua complete bersamaan, profil bersamaan) dan `httpapi/onboarding_http_test.go` (contoh spec, kunci idempotency, 25 kasus gagal yang masing-masing tidak menyimpan apa pun, demo).

Yang perlu kamu tahu:

- `POST /onboarding/complete` wajib `Idempotency-Key`. Kunci yang sudah tersimpan dijawab dulu (replay 201 walau user sudah onboarded); kunci baru setelah sukses adalah 409 `ONBOARDING_ALREADY_COMPLETED`.
- `assets` dan `recurringItems` harus kosong (400 `NOT_ALLOWED`): hari jatuh tempo Bill belum disimpan sampai TKT-16 (D-75 nomor 2).
- Wizard tidak mengirim `timezone`; server memakai `Asia/Jakarta` (D-75 nomor 5).
- Keypad nominal memperlakukan digit sebagai satuan minor; untuk USD "5" menjadi $0,05. Owner memutuskan 2026-12-16: dibiarkan, diperbaiki di tiket berikutnya (D-75 nomor 8).

Ditunda dengan sengaja:

| Hal | Ditunda ke | Alasan |
| --- | --- | --- |
| Hari jatuh tempo Bill dan `recurringItems` | TKT-16 | Tabel `recurring_items` belum ada (D-75 nomor 2) |
| `assets` di complete | TKT-20 | Tabel aset belum ada |
| Zona waktu dari wizard | ADR baru | Aplikasi belum punya sumber IANA tanpa dependensi baru (D-75 nomor 5) |
| Preset, kategori, dan kelas aset di catalog | tiket yang membuatnya | Catalog baru berisi institusi dan mata uang |
| Angka belanja dan pemasukan Home, Activity, daftar tiga terakhir dari server | TKT-13 dan TKT-14 | Sementara hanya sesi berjalan, tampilan saja (D-75 nomor 7) |
| Data contoh untuk user demo | TKT-31 | Sementara tetap in-memory tanpa panggilan server (D-75 nomor 6) |
| `PATCH /me` untuk rasio dan "show ratio card" | tiket yang membuat fiturnya | Belum ada kolom yang dipakai layar |

## Sambungan API mobile: yang perlu kamu review, dan yang ditunda

Branch `tkt-07-connect-api`, fase kedua (bertumpu pada PR #16). Rencana: `docs/superpowers/plans/2026-12-15-connect-mobile-to-api.md`. Pilihan default ada di D-75 (disetujui owner 2026-12-16).

Sudah tersambung:

- Wizard setup selesai lewat `POST /onboarding/complete` (satu `Idempotency-Key` per percobaan konfirmasi).
- Home, Wallet, dan Budget membaca server (daftar Wallet dan Pocket, Budget, sel).
- Catat dan Transfer menulis ke ledger (`POST /journals/income`, `/journals/expense`, `/transfers/envelope`, `/transfers/account`).
- Bahasa pilihan disimpan di akun (`PATCH /me`).
- Tes `apps/mobile/test/setup/catalog_parity_test.dart` gagal kalau daftar institusi di `institutions.dart` dan `apps/api/internal/catalog/catalog.json` berbeda (kode, nama, tipe, mata uang, budgeted, urutan) atau ada kode ganda. Daftar Flutter tetap lokal karena memuat gambar kartu dan warna (D-75 nomor 1).

Belum tersambung, dan alasannya:

| Hal | Menunggu | Alasan |
| --- | --- | --- |
| Activity dan daftar tiga terakhir | TKT-13 (sisi mobile) | `GET /journals` sudah di-merge (PR #19); layar belum memakainya, sementara hanya yang dicatat di sesi berjalan, tampilan saja (D-75 nomor 7) |
| Angka Spent dan Income di Home dari server | TKT-14 (backend) | Butuh budget engine; sementara dihitung dari catatan sesi berjalan dalam mata uang dasar (pengeluaran dan pemasukan, transfer tidak dihitung; D-75 nomor 7) |
| Data contoh untuk user demo | TKT-31 | Pilihan "data contoh" tetap in-memory tanpa panggilan server (D-75 nomor 6) |
| Hari jatuh tempo Bill | TKT-16 | Tabel `recurring_items` belum ada; `recurringItems` dikirim kosong (D-75 nomor 2) |
| Keypad USD | Backlog, tiket berikutnya (owner 2026-12-16) | Digit yang diketik adalah satuan minor, jadi "5" menjadi $0,05; FR-TXN-12 tidak mengaturnya; owner memutuskan membiarkannya dulu (D-75 nomor 8) |
| 2 + N request per load | `GET /budget/current` (TKT-14 backend) | `load()` meminta akun, Budget, lalu satu `GET /accounts/{id}` per Wallet utama yang di-budget, karena endpoint daftar tidak membawa sel (D-75 nomor 10) |
| Muat ulang uang saat aplikasi kembali aktif (lifecycle resume) | Backlog | Sekarang data uang hanya dimuat saat layar dibuka, login, atau setelah mencatat |
| `ListNetSince` (BR-29) tanpa filter `is_budgeted`/`is_archived` | Issue #22 | Total Budget (BR-26) hanya menghitung akun ter-budget, jadi akun yang keluar dari budget bisa membuat `requiredPerPeriodMinor` melenceng; tes yang gagal dulu belum ada |
| Riwayat (TKT-13): urutan BR-45 tanpa indeks, jumlah berjalan dihitung ulang tiap halaman | Issue #23 | Aman untuk data kecil; ukur dengan `EXPLAIN` pada user 10 ribu jurnal lebih sebelum menambah indeks (migrasi direview owner) |
| `ErrInvalidAllocation` dipetakan ke 400 | Saat ada pemanggil kedua `ledger.Allocate` | Sekarang hanya onboarding yang memanggilnya dan `validate` sudah menolak alokasi tidak sah lebih dulu |
| Nama institusi berbahasa lokal | Catalog dengan nama terlokalisasi | Nama kas "Tunai" sama di kedua sisi (daftar Flutter dan `catalog.json`), jadi masih teks tetap yang terlihat user; ditunda |

Review baris demi baris:

- `apps/mobile/lib/features/money/data/` (`money_repository.dart`, `money_mapper.dart`) dan `apps/mobile/lib/features/setup/data/` (`onboarding_repository.dart`): pemetaan DTO ke tampilan, aturan jumlah Budget gabungan (Limit dan target Saving adalah JUMLAH nominal tiap leaf, alokasi tetap per leaf; D-75 nomor 3), dan pemetaan draft wizard ke request complete.
- `JournalAttempt` (`apps/mobile/lib/features/record/presentation/journal_attempt.dart`): satu `Idempotency-Key` dan satu `occurredAt` per percobaan, dipakai ulang sampai berhasil atau request berubah, supaya retry setelah timeout (atau refresh token) di-replay server dan tidak mencatat dua kali.
- Perilaku idempotency dan replay: kunci yang sama dengan body sama menjawab 201 yang pertama; body lain 422 `IDEMPOTENCY_KEY_REUSED`; kunci baru setelah onboarding sukses 409 `ONBOARDING_ALREADY_COMPLETED`.
- `serverMoneyProvider` (`apps/mobile/lib/features/money_view/money_view_provider.dart`): family `autoDispose` per user id; nilai lama tetap terbaca saat reload dan saat gagal, tidak pernah data user lain, dan login ulang memuat baru.
- Aturan prioritas bahasa (`apps/mobile/lib/app/locale_controller.dart`): pilihan di perangkat, lalu bahasa akun setelah login, lalu bahasa perangkat. Bahasa akun tidak pernah ditulis ke perangkat. Memilih di Settings menyimpan ke perangkat dan ke akun; PATCH yang berhasil tidak dibatalkan oleh refresh sesi.

## TKT-24 hardening: yang perlu kamu review, dan yang ditunda

Branch `tkt-24-hardening` (dari `origin/main`), **belum ada PR** (menunggu TKT-23 dikerjakan). Tanpa migrasi (nomor 00013 masih bebas); keputusan D-87; rencana `docs/superpowers/plans/2026-12-20-tkt-24-hardening.md`.

Review baris demi baris:

- `apps/api/internal/httpapi/ratelimit.go`: rute mana yang dihitung (D-87 butir 1 dan 2) dan urutan middleware di `router.go` (limit per user berjalan setelah `requireUser`).
- `apps/api/internal/auth/purge.go` dan tiga query `Delete*` baru: umur yang dihapus (OTP 24 jam setelah kedaluwarsa, refresh token 7 hari setelah kedaluwarsa atau dicabut, audit 180 hari). Ini penghapusan data pengguna, jadi cek batasnya.
- `apps/api/internal/httpapi/authmw.go`, `requireAdmin`, dan `(*ledger.Service).Reconcile`: peran ADMIN hanya dari database; drift dicatat error, bukan error job.
- `apps/api/internal/platform/cors.go`, `isLocalhostOrigin`: pencocokan ketat supaya `http://localhost.evil.com` tidak lolos.
- `apps/mobile/web/_headers`: CSP. Build web wajib memakai `--no-web-resources-cdn` (sudah di `mobile.yml` dan `CLAUDE.md`). Diperiksa di browser pane terhadap build rilis: splash tampil, satu-satunya pelanggaran adalah API default `http://localhost:8080`, yang memang bukan host produksi. Jalur Google sign-in mengikuti panduan CSP Google dan belum dicoba tanpa client id; header di Cloudflare Pages baru bisa dicek di TKT-02D.
- `.github/workflows/security.yml` dan `.gitleaks.toml`: gitleaks belum pernah dijalankan (tidak terpasang di Mac ini); proses pertama di CI adalah uji pertamanya, dan allowlist-nya bisa perlu disetel.

Yang perlu kamu jalankan sendiri di Mac:

- `brew upgrade go` (toolchain lokal 1.27.4; govulncheck menandai empat temuan stdlib yang diperbaiki di 1.27.5). Modul `quic-go`, `x/net`, `x/crypto` sudah dinaikkan.
- Admin pertama: `UPDATE users SET role = 'ADMIN' WHERE email = '...';`, lalu `POST /api/v1/admin/reconcile` dengan token user itu. Runbook: `docs/runbooks/reconciliation-drift.md`.
- Sebelum PR dibuka: `make sync-main`, lalu `make lint test`, dan tulis `D-87` serta "tanpa migrasi" di deskripsi PR.

Ditunda: limiter bersama untuk lebih dari satu instance (D-87 butir 5), sisi mobile untuk 429 (pesan "terlalu banyak percobaan"), CSP untuk host API (hanya JSON).

## Lingkungan lokal (Mac owner)

- DB: `make dev-db` (Postgres 16 di localhost:5433). `infra/.env` butuh `JWT_SECRET` (`openssl rand -base64 48`) dan `POSTGRES_PASSWORD`.
- Email lokal ditulis ke `tmp/mail/*.eml` (ADR-0016). Google OAuth: `docs/runbooks/google-oauth.md`.
- MCP user-scope (ikut Mac, bukan akun Claude): `figcraft` lewat `~/.claude/mcp/figcraft-live.sh` (FigCraft 0.20.0, port 47821), `mirroir` untuk iPhone Mirroring (OCR Apple Vision sering hang: tap pakai `long_press` 100 ms + `screenshot`, jangan `swipe`).
- Memory Claude lokal ada di `~/.claude/projects/-Users-radityawisnu-Coding-simpul/memory/`; isinya sudah diringkas di dokumen ini.

## Cara kerja owner

- Balas dalam Bahasa Indonesia; kode dan docs dalam English.
- Keputusan diajukan sebagai ronde bernomor dengan rekomendasi (jawab "ya" = setuju).
- Tanya sebelum menginstal apa pun. Owner review ledger, locking, idempotency, migrasi, dan budget math baris demi baris.
- Skill wajib per jenis kerja ada di `CLAUDE.md`.

## Prompt untuk memulai sesi di akun Claude baru

Buka sesi baru di folder `~/Coding/simpul`, lalu kirim prompt di `docs/NEW-ACCOUNT-SETUP.md`.
