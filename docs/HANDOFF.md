# Handoff: status proyek dan cara melanjutkan

Terakhir diperbarui: 2026-12-10 (pindah akun Claude; repo GitHub sama).

## Status

| Bagian | Status |
| --- | --- |
| Spec v1.0 | Frozen, dengan update v1.1 dari ADR-0017 s.d. 0020. Sumber kebenaran: `docs/spec/`. Salinan satu file: `docs/SIMPUL-SPEC-v1.0.md` (generated). |
| ADR | 0001–0020 di `docs/adr/`. 0017 Accepted. **0018, 0019, 0020 masih Proposed** (lihat "Hal terbuka"). 0014 ada di branch `tkt-00-design-system` (PR #4). |
| Kode di `main` | TKT-01, 02, 03, 04 (PR #5), 05 (PR #6), fix auto-link Google (PR #7), docs product flow (PR #8), TKT-06 demo workspace (PR #9). Semua sudah di-merge. |
| Branch aktif | `docs-product-flow-v1.1` (jawaban readings ADR-0019, setup v4, skin wallet) digabung dengan `main` di branch sesi `claude/youthful-archimedes-4tdq7m` dan dibuka sebagai PR. `tkt-08-accounts` berisi implementasi TKT-08 (endpoint accounts, Pocket, archive) **tanpa PR**; Dart client digenerate owner di Mac (`make generate`). |
| PR terbuka | #4 `tkt-00-design-system` (tokens, gallery). Menunggu token disetujui; perlu diselaraskan dengan palet Amethyst ADR-0019. |
| Design | Dilanjutkan sebagai mockup + dokumen (ADR-0014). Mockup ada di file FigCraft yang di-gitignore (`docs/design/figcraft/`, 235 MB). Referensi screenshot `docs/design/references/` (94 MB) **untracked**, hanya ada di Mac ini. Layar produk tetap widget Flutter polos sampai token disetujui. |
| Hosting | Ditunda ke TKT-02D sebelum beta (D-54). Jangan kerjakan homelab/VPS/Cloudflare/domain. |

## Belum selesai

1. Buka PR untuk `docs-product-flow-v1.1` ke `main` dan merge setelah dicek owner.
2. Owner konfirmasi readings ADR-0018 (R1–R5), ADR-0019 (setujui), ADR-0020 (review bagian ledger/schema baris demi baris: `accounts.parent_account_id` untuk Pocket). Status ADR diubah ke Accepted di commit yang sama dengan update spec.
3. PR #4 design system: sesuaikan tokens ke Amethyst `#4A20D8` + netral Batu, lalu putuskan merge atau tutup.
4. Masih perlu ADR sebelum kode: input suara (voice entry), field desain kartu wallet, pocket (bagian dari ADR-0020).
5. Logo: splash mockup masih placeholder `[LOGO]`. Minta owner, jangan dibuat sendiri.
6. `docs/design/references/` belum di-commit atau dibackup. Putuskan: commit (berat), Git LFS, atau simpan di luar repo.

## Tiket berikutnya (spec 16, `docs/spec/16-delivery-plan-tickets-risks.md`)

| Tiket | Isi | Ukuran |
| --- | --- | --- |
| **TKT-07** (berikutnya) | Onboarding: catalog endpoint, institution catalog JSON, wizard setup (versi v4 dari ADR-0018 bila Accepted, kalau belum 7 langkah lama), complete atomik, route guard, draft persistence | L |
| TKT-08 | Accounts (Wallet/Pocket): create, list grouped, detail, update, budgeted toggle, archive | M |
| TKT-09 | Envelopes (Budget) dan cells: Dana Bebas saat registrasi, CRUD, tabel cell, list dengan total | M |

TKT-07 bergantung pada keputusan ADR-0018/0020 (urutan setup dan hierarki Wallet > Pocket > Budget). Selesaikan poin 2 di atas dulu. Jadwal: beta 2027-04-30, rilis publik 2027-06-30, 20 jam/minggu, cut list di spec 16.6.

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
| Tes TC-API-038 bagian "dengan jurnal" | TKT-10 | `journal_entries` belum ada |
| Free Funds untuk user demo baru | TKT-09 | Tabel amplop belum ada (`shortcut:` di `demo.StartDemo`) |
| Kunci rate limit IPv6 per /64, limiter di Redis atau DB untuk lebih dari satu instance API | TKT-24 atau sebelum TKT-02D publik | Satu proses API di homelab sudah cukup untuk beta |
| `platform.Every`: recover panic, log error shutdown, alasan kegagalan di log | Saat ada job kedua | Satu job sederhana sekarang |
| Job bersih-bersih lain di spec 8.6 (idempotency key, OTP, refresh token, audit log) | Tiket yang membuat tabelnya | Di luar TKT-06 |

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
