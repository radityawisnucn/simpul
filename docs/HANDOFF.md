# Handoff: status proyek dan cara melanjutkan

Terakhir diperbarui: 2026-12-03.

## Status

| Bagian | Status |
| --- | --- |
| Spec v1.0 | Frozen. Sumber kebenaran: `docs/spec/`. Salinan satu file: `docs/SIMPUL-SPEC-v1.0.md` (generated). |
| ADR | 0001–0011 di `docs/adr/` (0003 mencatat dependency hasil generator). |
| Design system | **Dijeda** (D-51). Abaikan `docs/design/`. Yang tetap berlaku: font Plus Jakarta Sans, brand tenang/jujur/akrab, terang dan gelap dirancang bersama. |
| Kode | TKT-01 di-merge ke `main` (PR #1). TKT-02 lokal di branch `tkt-02-walking-skeleton`: image API, stack compose lokal (`make stack-up`), smoke test (`make infra-test`), CI image + APK. |
| Berikutnya | Review dan merge PR TKT-02, lalu TKT-03 (auth email). Hosting (domain, homelab/VPS, Cloudflare) ditunda ke TKT-02D sebelum beta (D-54). |

## Keputusan penting yang perlu diingat

- Backend Go saja (Gin + oapi-codegen, pgx + sqlc, goose). Tanpa ORM, tanpa service kedua.
- Flutter satu codebase: APK Android + PWA untuk iPhone dan desktop. Tanpa App Store.
- Model sel: amplop per user, saldo per (rekening, amplop), jurnal + posting append-only.
- IDR + USD, kurs ECB otomatis harian, laporan mengonversi per tanggal transaksi.
- Hosting (staging + production, Cloudflare Tunnel, deploy pull-based, backup ke R2) ditunda ke TKT-02D sebelum beta; host homelab atau VPS diputuskan di sana (D-54, ADR-0012).
- Migrasi inkremental per tiket (D-52).
- Jadwal: beta 2027-04-30, rilis publik 2027-06-30, 20 jam/minggu, cut list di spec 16.6.

## Hal terbuka yang menunggu kamu

1. ~~Docker dan gh~~ Selesai: OrbStack, gh, tool Go terpasang; lisensi Android diterima; runtime iOS Simulator terpasang.
2. ~~Arsip v0.1~~ Selesai 2026-12-03: arsip v0.1 dipindah ke `~/Coding/simpul-private/` (di luar repo), nama perusahaan dihapus dari spec dan ADR.
3. ~~Repo dan PR TKT-01~~ Selesai: PR #1 di-merge. Repo `simpul` sementara private atas permintaanmu; aturan repo publik (ADR-0009, CLAUDE.md: tanpa self-hosted runner) tetap berlaku karena repo akan dibuka lagi.
4. Domain dan host (homelab atau VPS): ditunda ke TKT-02D (D-54, ADR-0012).
5. Kumpulkan referensi visual atau design.md sebelum design system dilanjutkan (paling lambat sebelum TKT-07, D-51).

## Prompt untuk memulai sesi berikutnya

Buka sesi baru di folder `~/Coding/simpul`, lalu kirim:

```text
Baca docs/HANDOFF.md dan docs/ARCHITECTURE-GUIDE.md. Pandu saya step by step mulai Langkah A1, satu langkah per giliran: jelaskan tujuannya, tunjukkan perintahnya, tunggu saya selesai, lalu cek bersama sebelum lanjut. Jangan buat UI custom dulu.
```
