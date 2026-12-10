# Handoff: status proyek dan cara melanjutkan

Terakhir diperbarui: 2026-12-10.

## Status

| Bagian | Status |
| --- | --- |
| Spec v1.0 | Frozen. Sumber kebenaran: `docs/spec/`. Salinan satu file: `docs/SIMPUL-SPEC-v1.0.md` (generated). |
| ADR | 0001–0016 di `docs/adr/` (0014 ada di branch `tkt-00-design-system`) (0003 mencatat dependency hasil generator). |
| Design system | **Dijeda** (D-51). Abaikan `docs/design/`. Yang tetap berlaku: font Plus Jakarta Sans, brand tenang/jujur/akrab, terang dan gelap dirancang bersama. |
| Kode | TKT-01 (PR #1) dan TKT-02 (PR #2: image API, stack compose lokal `make stack-up`, smoke test `make infra-test`, CI image + APK) sudah di-merge ke `main`. TKT-03 (auth email) sudah di-merge. TKT-04 (Google Sign-In, ganti password) ada di PR #5 (branch `tkt-04-google-sign-in`), masih terbuka. TKT-05 (lupa/reset password lewat OTP email, ganti password, hapus akun) sudah diimplementasi di branch `tkt-05-password-reset`, ditumpuk di atas TKT-04; PR dibuat setelah PR #5 di-merge. Email lokal ditulis ke `tmp/mail/*.eml` (ADR-0016, `docs/runbooks/resend.md`). Uji manual Google menunggu web client ID dari kamu (langkah: `docs/runbooks/google-oauth.md`). TKT-08 (accounts dengan Wallet dan Pocket) sudah diimplementasi di branch `tkt-08-accounts`, belum ada PR; ADR-0020 Accepted, D-69. |
| Berikutnya | Review linking logic TKT-04, buat web client ID, jalankan uji manual, lalu merge PR #5. Review transaksi purge dan logika OTP TKT-05 baris demi baris, lalu merge. Setelah itu TKT-06. Hosting (domain, homelab/VPS, Cloudflare) ditunda ke TKT-02D sebelum beta (D-54); origin staging/prod dan client Android ditambahkan ke Google Cloud saat itu. |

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

## TKT-08: yang harus kamu jalankan sendiri, dan yang ditunda

Dijalankan di Mac kamu (container sesi tidak punya Flutter, Dart, atau golangci-lint yang cocok):

```bash
make generate
```

- `make generate` membuat ulang klien Dart untuk endpoint accounts yang baru; commit hasilnya jika ada diff. Pastikan `AccountUpdate.version` tetap `int` wajib di model Dart: kontrak membawa petunjuk khusus Go `x-go-type: "*int64"` supaya server bisa membedakan `version` hilang dari `version: 0`. Klien Dart di branch ini sengaja belum dibuat ulang (build_runner butuh Dart, tidak ada di container), jadi job CI `contract` akan merah sampai kamu menjalankan perintah ini dan meng-commit hasilnya.

```bash
make lint test
```

```bash
cd apps/mobile && flutter analyze && flutter test
```

Review baris demi baris:

- `apps/api/db/migrations/00004_accounts.sql`: foreign key komposit (`parent_account_id`, `user_id`, `currency`, `is_budgeted`) dengan `ON UPDATE CASCADE`, dan partial unique index untuk nama Wallet per institusi dan nama Pocket per Wallet.
- `apps/api/internal/account/service.go`, `Create`: urutan kunci (baris user dulu, lalu pohon parent) dan pengecekan batas 40/20.
- `apps/api/internal/account/update.go` dan `archive.go`: `LockAccountTree` dan pengecekan saldo nol.
- `apps/api/internal/httpapi/authmw.go`, `requireOnboarded`: 401 lawan 500, dan ekstensi kontrak `x-requires-onboarded`.

Yang perlu kamu tahu soal verifikasi:

- Belum ada user nyata yang bisa memanggil endpoint ini sampai TKT-07 mengisi `is_onboarded`; tes mengisinya lewat SQL. Pemakaian nyata pertama adalah TKT-07.
- Tes database di sini dijalankan ke Postgres lokal lewat patch `SIMPUL_TEST_PG_URL` dari PR #9 (`apps/api/Makefile` dan `apps/api/internal/testdb/testdb.go`, tidak di-commit di branch ini). CI memakai Docker.
- `golangci-lint` tidak bisa dijalankan di container: versi 2.5.0 dibangun dengan go1.25 dan menolak `go.mod` (`can't load config: the Go language version (go1.25) used to build golangci-lint is lower than the targeted Go version (1.27)`). Yang berjalan: `go build`, `go vet`, `gofmt -l` (kosong), dan `go test -race -count=1 ./...` (lulus), plus `make -C apps/api generate` tanpa diff.

Pilihan default yang saya ambil (koreksi kalau tidak cocok):

- Pocket ikut dihitung dalam batas 40/20 akun.
- Mengarsipkan Wallet ikut mengarsipkan Pocket-nya.
- Akun yang sudah diarsipkan tidak bisa diedit (409 `ARCHIVED`).
- `isBudgeted` pada Pocket ditolak (mengikuti Wallet-nya).
- Nama Wallet unik per institusi, nama Pocket unik per Wallet.
- `totals` per mata uang, tanpa konversi.
- Membuat Pocket di Wallet yang sudah berisi saldo dijawab 409 `ACCOUNT_NOT_EMPTY`.

Catatan review kecil yang sengaja ditunda:

- `GET /accounts/{id}` pada Wallet yang diarsipkan tidak mengembalikan Pocket-nya.
- Baris Pocket berubah tanpa kenaikan `version` saat institusi atau flag Wallet-nya berubah.
- Belum ada tes HTTP untuk nama kosong pada `POST /accounts`.
- Asersi 200 ms pada tes kunci arsip lemah; subkasus commit-nya yang menjaga perilaku sebenarnya.

Catatan untuk TKT-10 (urutan kunci):

- Baris akun dikunci urut naik menurut id. Baris user tidak boleh dikunci setelah baris akun.
- `LockUserForUpdate` (`FOR UPDATE` biasa, dipakai pembuatan akun untuk cek batas dan oleh reset password) bentrok dengan `FOR KEY SHARE` yang diambil setiap insert dengan foreign key `user_id`. Saat ledger masuk, pakai varian `FOR NO KEY UPDATE` untuk kunci batas (`TestCreate_WaitsForUserLock` sudah menahan `NO KEY UPDATE`). Kalau tidak, `Create` (kunci user, lalu pohon parent) dan ledger (kunci akun, lalu insert jurnal) bisa deadlock (40P01, muncul sebagai 500 yang jarang).
- Penghapusan akun (`auth/delete.go`: user dulu, lalu cascade ke akun) punya inversi yang sama.

Ditunda dengan sengaja:

| Hal | Ditunda ke | Alasan |
| --- | --- | --- |
| Saldo awal saat membuat akun, dan keputusan `Idempotency-Key`-nya | TKT-10 | Butuh jurnal |
| `cells` di detail akun; arsip dan toggle juga mengecek setiap sel | TKT-09 | Tabel sel belum ada |
| Riwayat jurnal di detail | TKT-13 | Butuh posting |
| Total gabungan terkonversi (`totals` sekarang per mata uang) | TKT-19 | Butuh kurs |
| Kode institusi dicek ke katalog | TKT-07 | Katalog belum ada |
| Mengubah Wallet berisi saldo menjadi Wallet dengan Pocket (saldo pindah dalam satu jurnal) | TKT-10 | Butuh ledger; sementara membuat Pocket di Wallet berisi dijawab 409 |
| Angka periode akun di header detail (ADR-0018 R5) | tiket setelah TKT-33 (belum dijadwalkan) | ADR-0018 masih Proposed |
| Layar Flutter accounts | Bersama TKT-07 | Tidak terjangkau sebelum onboarding; container tanpa Flutter dan Dart |

## Prompt untuk memulai sesi berikutnya

Buka sesi baru di folder `~/Coding/simpul`, lalu kirim:

```text
Baca docs/HANDOFF.md dan docs/ARCHITECTURE-GUIDE.md. Pandu saya step by step mulai Langkah A1, satu langkah per giliran: jelaskan tujuannya, tunjukkan perintahnya, tunggu saya selesai, lalu cek bersama sebelum lanjut. Jangan buat UI custom dulu.
```
