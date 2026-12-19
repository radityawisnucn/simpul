# Handoff: status proyek dan cara melanjutkan

Terakhir diperbarui: 2026-12-18 (TKT-19, TKT-15 dan TKT-16 backend sudah di-merge lewat PR #28, #29 dan #31; TKT-21 sisi backend di PR #33; PR #13 sampai #20 di-merge: TKT-09 sampai TKT-14 sisi backend, UI mobile dan penyambungan API).

## Status

| Bagian | Status |
| --- | --- |
| Spec v1.0 | Frozen, dengan update v1.1 dari ADR-0017 s.d. 0021. Sumber kebenaran: `docs/spec/`. Salinan satu file: `docs/SIMPUL-SPEC-v1.0.md` (generated). |
| ADR | 0001–0021 di `docs/adr/`. Accepted: 0017, 0020 (D-69, owner 2026-12-10), 0021 (D-70, gambar kartu bank di app, risiko di owner). 0018 dan 0019 Accepted (D-71, owner 2026-12-11; di-merge lewat PR #12 pada 2026-12-15). 0014 tetap ada di branch `tkt-00-design-system`; PR #4 ditutup tanpa merge pada 2026-12-15. |
| Kode di `main` | TKT-01 sampai TKT-14 (sisi backend). PR #11 (accounts), #13 (envelopes), #14 (ledger), #15 (transfers), #16 (UI mobile, data in-memory), #17 (penyambungan mobile ke API, TKT-07), #18 (TKT-12 koreksi jurnal), #19 (TKT-13 riwayat), #20 (TKT-14 budget engine), plus fix auto-link Google (#7) dan docs (#8, #10, #12). Semua sudah di-merge. |
| PR terbuka | #21 `claude/splash-screen-money-tracker-17cf27` (splash beranimasi dan pager Welcome). #24 `claude/figcraft-dark-light-prototype-9ceb7a` (UI tagihan, kekayaan, kartu member dan tur produk; data in-memory, tanpa perubahan backend). PR #4 `tkt-00-design-system` ditutup tanpa merge (2026-12-15). Issue terbuka: #22 (`ListNetSince` BR-29) dan #23 (indeks riwayat dan jumlah berjalan). |
| Design | Dilanjutkan sebagai mockup + dokumen (ADR-0014). Mockup ada di file FigCraft yang di-gitignore (`docs/design/figcraft/`, 235 MB). Referensi screenshot `docs/design/references/` (94 MB) **untracked**, hanya ada di Mac ini. Layar produk tetap widget Flutter polos sampai token disetujui. |
| Hosting | Ditunda ke TKT-02D sebelum beta (D-54). Jangan kerjakan homelab/VPS/Cloudflare/domain. |
| TKT-19 FX (backend) | Di-merge lewat PR #28: tabel `fx_rates` (migrasi 00009; 00008 dipakai TKT-15 s.d. 18), `internal/fx` (konversi BR-28 dengan `math/big`, klien Frankfurter, job 00:30 WIB dengan retry tiap jam maksimal 6 kali dan backfill 5 tahun yang bisa dilanjutkan), `GET /fx/latest`, `POST /transfers/fx` (peringatan `FX_RATE_DEVIATION`), amend FX_TRANSFER, `grandTotal` dan `fx` di `GET /accounts`. Keputusan: D-79 (menunggu review owner). Belum: sisi mobile (form transfer FX, label "kurs per tanggal", total gabungan, toggle tampilan IDR/USD), konversi kekayaan (TKT-20), setting `FX_SOURCE_URL`. |

## Belum selesai

1. ~~Merge PR #10 setelah dicek owner.~~ Sudah di-merge.
2. Review TKT-08 baris demi baris (daftar di bagian "TKT-08" di bawah) dan putuskan sisa field skema ADR-0020 (`accounts.card_skin`).
3. Gambar kartu bank (ADR-0021): sesi lokal di Mac mengumpulkannya ke FigCraft dan `docs/design/figcraft/card-art/`; menyalin ke `apps/mobile/assets/cards/` plus `SOURCES.md` menunggu review owner. Repo harus tetap private selama gambar ada di repo.
4. PR #4 design system ditutup tanpa merge (2026-12-15). Token Amethyst `#4A20D8` + netral Batu dari `docs/design/colors/` dibangun ulang saat design disetujui owner.
5. Masih perlu ADR sebelum kode: input suara (voice entry).
6. Logo: splash mockup masih placeholder `[LOGO]`. Minta owner, jangan dibuat sendiri.
   Splash beranimasi (benang digambar, diikat jadi simpul, lalu wordmark) memakai simpul layar Welcome, bukan logo; keyframe di FigCraft (`S01a` s.d. `S01c`, kiri `S01 Splash`). Splash kini bertahan minimal 1,7 dtk walau sesi cepat siap (`splashDuration`); owner boleh memendekkannya.
   Welcome kini pager lima slide (simpul, kartu, Budget dan Dana Bebas, catat tiga langkah, bukan bank) di atas panel aksi tetap (ADR-0023, Proposed): Monveo untuk pola, Worthful untuk teks. Mockup FigCraft: `S02b` (Welcome baru) dan `S00a` s.d. `S00d` (isi slide). Belum ada: input suara (butuh ADR), progress bar dan layar "all set" ala Worthful untuk setup (catatan untuk TKT-07).
7. `docs/design/references/` belum di-commit atau dibackup. Putuskan: commit (berat), Git LFS, atau simpan di luar repo.
8. ~~Buka PR TKT-11 setelah PR #14 di-merge.~~ PR #15 sudah di-merge.
9. Owner mereview D-73 (default TKT-11) di PR TKT-11.
10. D-75 (default TKT-07) sudah disetujui owner 2026-12-16; yang tersisa hanya review kode baris demi baris di bagian "TKT-07 backend" dan "Sambungan API mobile" di bawah.
11. ~~Buka PR untuk branch `tkt-07-connect-api`.~~ PR #17 sudah di-merge.
12. Review baris demi baris yang masih menunggu owner: matematika budget TKT-14 (BR-29, BR-46), kunci dan idempotency TKT-12, urutan dan kursor riwayat TKT-13.
13. TKT-15 backend: review baris demi baris yang menunggu owner: migrasi 00008 (`journal_guard` kini juga mengizinkan `category_id`), `AllocateJournal` dan amend ALLOCATION (kunci akun, Free Funds pada net), tes balapan 20 goroutine. Default produk di D-85. Sisi mobile (kartu Dana Bebas, layar Alokasi dengan Repeat last dan Fill shortfalls, pilih kategori) belum.
14. Sisi mobile TKT-14: `load()` dari `GET /budget/current`, angka Home dari server, review transfer ke `POST /transfers/*`; riwayat (`GET /journals`) ke layar Activity.
15. TKT-16 backend (PR #31): review baris demi baris yang menunggu owner: migrasi 00011 (`journal_guard` mengizinkan `recurring_item_id` berubah hanya ke null, karena `ON DELETE SET NULL` adalah UPDATE), `recurring.Service.Settle` (urutan kunci: idempotency, user demo, akun, lalu baris item; baris dibaca ulang dan `updated_at` dibandingkan, selisih berarti 409 `VERSION_CONFLICT`), `ledger.EntryTx` (jalur income dan expense di dalam transaksi pemanggil), `recurring.DueBy` dan `Occurrences` (BR-31, BR-46), `MonthlyEquivalent` (BR-34, kalikan dulu baru bagi). Default produk di D-86 (anchor boleh sampai 366 hari lalu, total bulanan hanya EXPENSE, item mata uang asing tidak masuk total sampai TKT-19, settle maju satu kemunculan). Belum ada: sisi mobile (layar Tagihan masih data di memori; kartu 7 hari di Home adalah filter klien atas `GET /recurring-items`), undo-settle (void jurnal tidak memundurkan tanggal jatuh tempo).

## UI mobile: Tagihan, Kekayaan, Kartu member, tur produk (2026-12-17)

Branch `claude/figcraft-dark-light-prototype-9ceb7a`. Rencana: `docs/superpowers/plans/2026-12-17-mobile-bills-wealth-cards-ui.md`. Layar mengikuti FigCraft (ADR-0022), terang dan gelap, data di memori sampai endpoint-nya ada (TKT-16, TKT-20, TKT-21): demo dengan data contoh melihat contoh, user lain mulai kosong.

- `/bills`, `/bills/new` (S57 sampai S59), `/wealth`, `/wealth/assets`, `/wealth/assets/new` (S50, S55, S56), `/cards`, `/cards/new`, `/cards/:id` (S60 sampai S62), tur produk (T01 sampai T06; seen flag di `flutter_secure_storage`, ulang dari Pengaturan).
- FigCraft: file `simpul-perbandingan.figcraft` (lokal) sudah punya halaman terang dan gelap lengkap dengan prototype per alur dan per tombol (Home, welcome, catat). Cadangan: `simpul-perbandingan.backup-sebelum-prototype.figcraft`.

Perlu keputusan owner atau ADR sebelum dibangun:

| Hal | Catatan |
| --- | --- |
| QR di kartu member | FR-CRD-01 menyebut QR; butuh encoder sendiri atau paket baru: ADR-0024 (Proposed) |
| Pola desain kartu (Cincin, Gelombang, Kotak, Polos) | Ada di mockup, tidak ada di FR-CRD-01 atau API; dilepas dari form di TKT-21 mobile (D-84) |
| Welcome 4 slide (S02a sampai S02d) | Spec dan ADR-0022 menetapkan welcome satu layar |
| Spotlight putih di tur (T04, T05) dan tile "Target baru" | Tidak dibangun; target tabungan ikut TKT-18 |
| Kecerahan layar saat kartu terbuka (FR-CRD-04) | Selesai di TKT-21 mobile lewat channel native, tanpa plugin |

Ditunda dengan sengaja (hasil review):

- FR-REC-04: kartu tagihan jatuh tempo 7 hari di Home belum ada. Di daftar Tagihan, "Segera" memakai jendela 30 hari seperti mockup.
- FR-REC-01: ubah, jeda, hapus, kategori dan catatan tagihan (endpoint sudah ada sejak TKT-16 backend, layar belum disambung); FR-REC-02 total ekuivalen bulanan; "Tandai diterima" belum membuka Alokasi pemasukan (TKT-15, TKT-16).
- BR-41: batas 50 tagihan dan 100 aset belum dipasang (kartu sudah).
- Aset: belum ada jenis Utang, kurs mata uang kutipan, suku bunga dan tanggal jatuh tempo deposito (TKT-20).
- Kartu: ubah kartu dan urutan manual sudah ada di TKT-21 mobile.
- Tiga controller dalam memori mengulang pola reset sesi dan sampel; satukan saat endpoint pertama datang.

## TKT-21 backend: kartu member (2026-12-18)

Branch `tkt-21-member-cards` (belum di-push, belum ada PR). Rencana: `docs/superpowers/plans/2026-12-18-tkt-21-member-cards.md`. Keputusan default: D-83 (menunggu review owner).

- Kontrak (`packages/contract/openapi.yaml`, klien Dart sudah di-generate, commit terpisah di awal branch): `GET /cards` (200 `{items: MemberCard[]}`), `POST /cards` (201 `MemberCard`), `PATCH /cards/{id}` (200 `MemberCard`), `DELETE /cards/{id}` (204). Semuanya Bearer, onboarded (403 `ONBOARDING_REQUIRED`). `MemberCard`: `id, name, cardNumber, cardNumberLast4, codeFormat (QR|CODE128|EAN13|CODE39), color, note (nullable), isFavorite, sortOrder, createdAt, updatedAt`. Create: `name` dan `cardNumber` wajib, `codeFormat` default `QR`, `color` default `#14160F`. Update: semua opsional, `note: ""` menghapus catatan, tanpa `version`.
- Error: 400 `VALIDATION_FAILED` (field `cardNumber`, `name`, `codeFormat`, `color`, `note`; kode `REQUIRED`, `INVALID`, `TOO_LONG`), 404 `NOT_FOUND` (id milik user lain, tidak ada, atau sudah dihapus), 409 `LIMIT_REACHED` (50 kartu aktif, 25 untuk demo).
- Kode: paket `apps/api/internal/card` (`validate.go` BR-40, `cipher.go` AES-256-GCM, `service.go`), `apps/api/internal/httpapi/cards.go`, migrasi `00012_member_cards.sql`, kueri `db/queries/cards.sql`.
- Konfigurasi baru: `CARD_ENC_KEY` (32 byte, base64) wajib di semua environment; API menolak start bila kosong atau salah. `.env.example` punya nilai lokal; `infra/.env.example` meminta nilai sendiri; staging dan produksi memakai kunci berbeda. Kunci hilang = nomor kartu tersimpan tidak bisa dibuka lagi.
- Migrasi bernomor 00012 karena 00008 sampai 00010 dipakai branch lain yang belum di-merge. Saat rebase, ganti nomor bila salah satunya masuk lebih dulu.
- Review baris demi baris oleh owner: `cipher.go` (nonce, AAD), `service.go` (kunci baris user untuk batas BR-41, `LockCard`), `cards.sql`, dan pemetaan error di `httpapi/errors.go`.
- Sisi mobile: lihat bagian berikutnya. Belum dikerjakan: rotasi kunci dan `GET /cards/{id}` bila owner memilih daftar tanpa nomor (D-83 butir 1).

## TKT-21 mobile: kartu member (2026-12-18)

Branch `tkt-21-member-cards-mobile` (PR #34), dari `tkt-21-member-cards` (PR #33). Rencana: `docs/superpowers/plans/2026-12-18-tkt-21-member-cards-mobile.md`. Keputusan default: D-84 (menunggu review owner).

- Layar `/cards`, `/cards/new`, `/cards/:id`, `/cards/:id/edit` memakai `GET/POST/PATCH/DELETE /cards` lewat `CardsRepository` (`features/cards/data/`). Daftar, buat, ubah (halaman sendiri), favorit, geser urutan (menu detail, `sortOrder` dinomori ulang), hapus dengan konfirmasi. Loading, error dengan tombol coba lagi, kosong, dan banner "salinan tersimpan" saat offline. `LIMIT_REACHED`, `NOT_FOUND`, dan jaringan putus jadi pesan dengan langkah perbaikan; `VALIDATION_FAILED` tampil di bawah field-nya.
- Demo sample dan user yang belum onboarded di server memakai `InMemoryCardsRepository` (tanpa panggilan API); user nyata mulai kosong. Titik override tes: `apiCardsRepositoryProvider`, `cardsCacheProvider`, `screenBrightnessProvider`.
- Kode digambar lokal untuk CODE128, EAN13, CODE39. Kartu QR (dari klien lain) menampilkan nomor dan catatan; QR tidak ditawarkan di form.
- Salinan offline: `CardsCache`; Android = satu entri `flutter_secure_storage` (terenkripsi Keystore), PWA = tidak menyimpan apa pun. Dihapus saat logout dan hapus akun (`SessionController`). Nomor kartu tidak pernah ke log.
- Kecerahan (FR-CRD-04): channel `id.simpul.simpul/brightness` di `MainActivity.kt` (kecerahan jendela, tanpa izin, tanpa paket); PWA hanya petunjuk. Kotlin dikompilasi lewat `flutter build apk --debug`, belum dijalankan di perangkat.
- Pola desain kartu (Cincin, Gelombang, Kotak, Polos) dilepas dari form karena API tidak punya field-nya; pola kini diturunkan dari id kartu. Batas nama 60 dan catatan 140 (API), bukan 40.

Menunggu keputusan owner: ADR-0024 (encoder QR: paket `qr`, tulis sendiri, atau buang QR) dan ADR-0025 (salinan offline PWA: IndexedDB dengan kunci tak-ekstrak, terima tanpa enkripsi, atau tanpa offline PWA; apakah drift tetap dipakai di Android). Belum bisa dilihat berjalan: layar di perangkat atau emulator Android sungguhan (kecerahan, Keystore), dan PWA.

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
| Kunci rate limit IPv6 per /64, limiter di Redis atau DB untuk lebih dari satu instance API | TKT-24 atau sebelum TKT-02D publik | Satu proses API di homelab sudah cukup untuk beta |
| `platform.Every`: log error shutdown dan alasan kegagalan di log (panic sudah dipulihkan sejak TKT-10) | keputusan owner | Tes `ErrorIsLoggedNotFatal` sengaja menjaga detail error keluar dari log (data pengguna) |
| Job bersih-bersih lain di spec 8.6 (OTP, refresh token, audit log) | Tiket yang membuat tabelnya, atau TKT-24 | Kunci idempotency sudah dibersihkan per jam sejak TKT-10 |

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
| Job rekonsiliasi harian | TKT-24 | `ledger.Reconcile` sudah ada dan dipakai tes |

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
