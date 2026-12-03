# Handoff: status proyek dan cara melanjutkan

Terakhir diperbarui: 2026-12-03.

## Status

| Bagian | Status |
| --- | --- |
| Spec v1.0 | Frozen. Sumber kebenaran: `docs/spec/`. Salinan satu file: `docs/SIMPUL-SPEC-v1.0.md` (generated). |
| ADR | 0001–0011 di `docs/adr/` (0003 mencatat dependency hasil generator). |
| Design system | **Dijeda** (D-51). Abaikan `docs/design/`. Yang tetap berlaku: font Plus Jakarta Sans, brand tenang/jujur/akrab, terang dan gelap dirancang bersama. |
| Kode | TKT-01 selesai di branch lokal `tkt-01-repo-tooling` (10 commit): API Go (health, demo), kontrak OpenAPI, app Flutter polos dengan tombol demo, client Dart hasil generate, CI. `make lint test` hijau. Repo GitHub belum dibuat, belum di-push. |
| Berikutnya | Buat repo publik + push + PR TKT-01 (CI pertama), cek Safari di iOS Simulator dan build APK staging, lalu TKT-02 (Fase C). Plan: `docs/superpowers/plans/2026-12-03-tkt-01-repo-tooling.md`. |

## Keputusan penting yang perlu diingat

- Backend Go saja (Gin + oapi-codegen, pgx + sqlc, goose). Tanpa ORM, tanpa service kedua.
- Flutter satu codebase: APK Android + PWA untuk iPhone dan desktop. Tanpa App Store.
- Model sel: amplop per user, saldo per (rekening, amplop), jurnal + posting append-only.
- IDR + USD, kurs ECB otomatis harian, laporan mengonversi per tanggal transaksi.
- Homelab teman: compose staging + production, Cloudflare Tunnel, deploy pull-based, backup ke R2.
- Migrasi inkremental per tiket (D-52).
- Jadwal: beta 2027-04-30, rilis publik 2027-06-30, 20 jam/minggu, cut list di spec 16.6.

## Hal terbuka yang menunggu kamu

1. ~~Docker dan gh~~ Selesai: OrbStack, gh, tool Go terpasang; lisensi Android diterima; runtime iOS Simulator sedang diunduh.
5. Setujui pembuatan repo publik `simpul` dan push branch TKT-01.
2. ~~Arsip v0.1~~ Selesai 2026-12-03: arsip v0.1 dipindah ke `~/Coding/simpul-private/` (di luar repo), nama perusahaan dihapus dari spec dan ADR.
3. Beli domain dan pastikan akses homelab sebelum Fase C.
4. Kumpulkan referensi visual sebelum design system dilanjutkan.

## Prompt untuk memulai sesi berikutnya

Buka sesi baru di folder `~/Coding/simpul`, lalu kirim:

```text
Baca docs/HANDOFF.md dan docs/ARCHITECTURE-GUIDE.md. Pandu saya step by step mulai Langkah A1, satu langkah per giliran: jelaskan tujuannya, tunjukkan perintahnya, tunggu saya selesai, lalu cek bersama sebelum lanjut. Jangan buat UI custom dulu.
```
