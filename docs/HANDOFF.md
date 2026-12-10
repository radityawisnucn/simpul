# Handoff: status proyek dan cara melanjutkan

Terakhir diperbarui: 2026-12-10.

## Status

| Bagian | Status |
| --- | --- |
| Spec v1.0 | Frozen. Sumber kebenaran: `docs/spec/`. Salinan satu file: `docs/SIMPUL-SPEC-v1.0.md` (generated). |
| ADR | 0001–0016 di `docs/adr/` (0014 ada di branch `tkt-00-design-system`, 0017 di PR #8) (0003 mencatat dependency hasil generator). |
| Design system | **Dijeda** (D-51). Abaikan `docs/design/`. Yang tetap berlaku: font Plus Jakarta Sans, brand tenang/jujur/akrab, terang dan gelap dirancang bersama. |
| Kode | TKT-01 sampai TKT-05 sudah di-merge ke `main`: repo dan tooling (PR #1), walking skeleton lokal (PR #2), auth email (PR #3), Google Sign-In (PR #5), lupa/reset password lewat OTP, ganti password dan hapus akun (PR #6, masuk lewat PR #5). Email lokal ditulis ke `tmp/mail/*.eml` (ADR-0016, `docs/runbooks/resend.md`). Uji manual Google menunggu web client ID dari kamu (`docs/runbooks/google-oauth.md`). TKT-06 (demo workspace) sudah diimplementasi di branch `tkt-06-demo-workspace`, belum di-merge: batas 10 start demo per jam per IP (`POST /auth/demo` menjawab 429 `RATE_LIMITED` dengan `Retry-After` dalam detik), purge demo tiap jam, dan pesan 429 di layar welcome. Env baru `TRUSTED_PROXY_CIDRS` dan `CLIENT_IP_HEADER` (isi keduanya atau kosongkan keduanya); tanpa itu IP klien adalah alamat koneksi. Limiter ada di memori, jadi hanya akurat untuk satu proses API; tinjau ulang kalau instance kedua dijalankan (komentar `shortcut:` pada `RateLimiter`). File l10n hasil generate untuk `demoRateLimited` ditulis tangan: jalankan `cd apps/mobile && flutter gen-l10n && flutter analyze && flutter test` dan pastikan file di `lib/l10n/gen/` tidak berubah. |
| PR terbuka | #7 `fix-google-autolink` (hapus password dan cabut sesi saat auto-link Google), #8 `docs-product-flow-v1.1` (ADR-0017: alur produk, scope, jadwal baru), #4 `tkt-00-design-system` (dijeda, D-51). |
| Berikutnya | Review dan merge PR #7 dan #8, lalu review dan merge TKT-06 (demo workspace) di branch `tkt-06-demo-workspace`. Review transaksi purge dan logika OTP TKT-05 baris demi baris. Hosting (domain, homelab/VPS, Cloudflare) ditunda ke TKT-02D sebelum beta (D-54); origin staging/prod dan client Android ditambahkan ke Google Cloud saat itu. |

## Keputusan penting yang perlu diingat

- Backend Go saja (Gin + oapi-codegen, pgx + sqlc, goose). Tanpa ORM, tanpa service kedua.
- Flutter satu codebase: APK Android + PWA untuk iPhone dan desktop. Tanpa App Store.
- Model sel: budget (envelope) per user, saldo per (wallet/pocket, budget), jurnal + posting append-only.
- IDR + USD, kurs ECB otomatis harian, laporan mengonversi per tanggal transaksi.
- Hosting (staging + production, Cloudflare Tunnel, deploy pull-based, backup ke R2) ditunda ke TKT-02D sebelum beta; host homelab atau VPS diputuskan di sana (D-54, ADR-0012).
- Migrasi inkremental per tiket (D-52).
- Jadwal: beta 2027-04-30, rilis publik 2027-06-30, 20 jam/minggu, cut list di spec 16.6.

## Hal terbuka yang menunggu kamu

1. ~~Docker dan gh~~ Selesai: OrbStack, gh, tool Go terpasang; lisensi Android diterima; runtime iOS Simulator terpasang.
2. ~~Arsip v0.1~~ Selesai 2026-12-03: arsip v0.1 dipindah ke `~/Coding/simpul-private/` (di luar repo), nama perusahaan dihapus dari spec dan ADR.
3. ~~Repo dan PR TKT-01~~ Selesai: PR #1 di-merge. Repo `simpul` sementara private atas permintaanmu; aturan repo publik (ADR-0009, CLAUDE.md: tanpa self-hosted runner) tetap berlaku karena repo akan dibuka lagi.
4. Domain dan host (homelab atau VPS): ditunda ke TKT-02D (D-54, ADR-0012).
5. `infra/.env` harus berisi `JWT_SECRET` (minimal 32 byte, buat dengan `openssl rand -base64 48`) sebelum `make stack-up`; tanpa itu API menolak start.
6. Kumpulkan referensi visual atau design.md sebelum design system dilanjutkan (paling lambat sebelum TKT-07, D-51).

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

## Prompt untuk memulai sesi berikutnya

Buka sesi baru di folder `~/Coding/simpul`, lalu kirim:

```text
Baca docs/HANDOFF.md dan docs/ARCHITECTURE-GUIDE.md. Pandu saya step by step mulai Langkah A1, satu langkah per giliran: jelaskan tujuannya, tunjukkan perintahnya, tunggu saya selesai, lalu cek bersama sebelum lanjut. Jangan buat UI custom dulu.
```
