# Handoff: status proyek dan cara melanjutkan

Terakhir diperbarui: 2026-12-05. Ditulis untuk akun Claude baru yang melanjutkan proyek ini.

## Status

| Bagian | Status |
| --- | --- |
| Spec v1.0 | Frozen. Sumber kebenaran: `docs/spec/`. Salinan satu file: `docs/SIMPUL-SPEC-v1.0.md` (generated, perintah regenerasi ada di header file itu). |
| ADR | 0001–0014 di `docs/adr/` (0003 mencatat dependency hasil generator). |
| Kode | TKT-01, TKT-02 dan TKT-03 (auth email: register, login, refresh, logout, demo, sesi di app) sudah di-merge ke `main`. |
| Design system | **Dilanjutkan** (D-55, ADR-0014) di branch `tkt-00-design-system`. Arah visual disetujui: palet lima warna (D-60) dan navigasi pil mengambang (D-61). Komponen tahap 1 dan 2 serta mockup Onboarding dan Home sudah ada di galeri. Layar produk tetap widget polos sampai owner menyetujui komponen dan mockup. |
| Berikutnya | Owner akan melakukan banyak perubahan desain. Lalu: komponen tahap 3 (review sheet, layar hasil, ring target, badge overspent, toggle IDR/USD, grafik), merge `tkt-00-design-system`, TKT-04 (Google Sign-In; butuh web client ID Google Cloud), kemudian TKT-07 (onboarding) memakai komponen yang disetujui. |

## Design: di mana semuanya

- `docs/design/DESIGN.md`: arah visual, palet, tipografi, komponen, aturan onboarding. Baca ini sebelum mengubah UI.
- `docs/design/tokens.json`: satu-satunya sumber nilai desain. Setelah mengedit, jalankan `make generate` (menulis `apps/mobile/lib/core/design/tokens.g.dart`). Test kontras dan test drift gagal kalau lupa.
- `docs/design/README.md`: urutan langkah design system dan statusnya.
- `docs/design-research/reports/Riset design system Simpul.md`: riset HIG, Dribbble/Behance, aplikasi Indonesia dan global.
- `docs/design/references/`: catatan analisis referensi (`analysis/`). **Gambarnya tidak ada di git** (lihat "Pindah manual").
- Komponen: `apps/mobile/lib/core/design/widgets/`. Galeri dan mockup: `apps/mobile/lib/features/gallery/`.
- Rencana implementasi: `docs/superpowers/plans/2026-12-05-design-*.md`.

### Melihat galeri

```bash
make gallery
```

Lalu buka http://localhost:5050/#/dev/gallery. Bagian paling atas berisi mockup Onboarding dan Home. Ada tombol mode gelap, teks 2×, dan bahasa Inggris. Galeri hanya ada di build debug atau build dengan `--dart-define=SIMPUL_GALLERY=true`.

Tombol "Coba tanpa akun" di Welcome butuh API lokal:

```bash
make dev-db
```

```bash
cd apps/api && make run
```

API hanya menerima origin `http://localhost:5050`, jadi untuk mode debug pakai `flutter run -d chrome --web-port 5050`.

### Golden test

Golden dibuat di macOS dan dikecualikan di CI (`flutter test --exclude-tags golden`). Jalankan `flutter test --tags golden` di Mac. Setelah perubahan visual yang disengaja, perbarui dengan `--update-goldens`, lalu lihat PNG di `apps/mobile/test/golden/goldens/` sebelum commit.

## Keputusan design yang berlaku (detail di `docs/spec/18` dan DESIGN.md)

- D-55: design dilanjutkan sebagai dokumen dan galeri; layar produk polos sampai token, komponen, dan mockup disetujui.
- D-56: Dana Bebas adalah satu-satunya angka utama di Home.
- D-57: setelah simpan transaksi, SnackBar "Batalkan" 5 detik yang membuat jurnal reversal.
- D-58: tanpa Liquid Glass dan blur.
- D-60: lima warna: tinta `#0A0B12`, kertas `#F6F6F6`/putih, indigo `#3020F2`, kuning `#FAFF01` (hanya di atas indigo atau tinta), lavender `#F2EAFF`. Merah dan hijau ditahan owner: token tetap ada tapi tampil sesedikit mungkin. **Belum ada gradasi**; owner akan memberi referensi atau design.md dulu.
- D-61: navigasi bawah pil gelap mengambang, empat tab berlabel, tab aktif pil kuning, tombol tambah lingkaran indigo.
- Tetap: font Plus Jakarta Sans (dibundel), "kamu" tanpa nickname, format `Rp1.240.000`, 8 warna Amplop sebagai data pilihan pengguna, logo belum dibuat (pakai teks "Simpul").

## Cara kerja owner (dari memori Claude akun lama)

- Owner menulis dalam bahasa Indonesia dan ingin jawaban dalam bahasa Indonesia; kode dan dokumen teknis tetap bahasa Inggris.
- Keputusan diajukan sebagai ronde bernomor dengan rekomendasi; "ya" berarti menerima rekomendasi. Owner menjawab singkat per nomor.
- Tanya dulu sebelum menginstal tool atau dependency apa pun.
- Owner menolak tampilan yang terasa "AI slop". Jangan buat preview HTML; tunjukkan arah desain sebagai layar Flutter di galeri. Jangan menata layar produk sebelum token dan komponen disetujui.
- Hosting (homelab, VPS, Cloudflare) ditunda sampai TKT-02D; jangan dikerjakan sebelum owner membukanya.
- Gambar referensi desain hanya boleh dibaca dari disk lokal: jangan di-commit, di-upload, atau dipublikasikan.

## Pindah manual ke mesin atau akun baru

Hal berikut tidak ada di git:

1. **Gambar referensi** `docs/design/references/*.png` dan `docs/design/references/monveo/` (sekitar 39 MB, gitignored). Salin sendiri, bukan lewat chat atau layanan upload.
2. **Rahasia** `.env` dan `infra/.env`. Salin manual; contoh ada di `.env.example` dan `infra/.env.example`.
3. **Aturan global Claude**: `~/.claude/CLAUDE.md` (routing skill per fase) dan `~/.claude/RTK.md`.
4. **Skill** yang diwajibkan `CLAUDE.md` proyek:
   - di `~/.claude/skills/`: `antislop-pixel`, `documentation-and-adrs`, `flutter-add-integration-test`, `flutter-apply-architecture-best-practices`, `flutter-setup-declarative-routing`, `golang-concurrency`, `golang-continuous-integration`, `golang-database`, `golang-testing`;
   - plugin: antislop (antislop, -ui, -code, -copywriting, -human, -layoutmobile), ui-ux-pro-max, paket 2-coding (writing-plans, executing-plans, subagent-driven-development, test-driven-development, systematic-debugging, ponytail), 3-code-audit (mp-code-review), 1-ide-spec (grilling), caveman, humanizer.
5. **Preferensi antislop**: `~/.config/antislop/settings.json` berisi `{"mode":"during"}`.
6. **Akses GitHub**: akun baru perlu akses ke repo private `radityawisnucn/simpul`.
7. **Tool mesin**: Flutter, Go, Docker (OrbStack), `gh`, Node (lint kontrak), Python 3.

## Sisa tugas owner

4. Domain dan host (homelab atau VPS): ditunda ke TKT-02D (D-54, ADR-0012).
5. `infra/.env` harus berisi `JWT_SECRET` (minimal 32 byte, buat dengan `openssl rand -base64 48`) sebelum `make stack-up`; tanpa itu API menolak start.
6. Kumpulkan referensi visual atau design.md sebelum design system dilanjutkan (paling lambat sebelum TKT-07, D-51).

## Prompt untuk memulai sesi berikutnya

Buka sesi baru di folder `~/Coding/simpul`, checkout `tkt-00-design-system`, lalu kirim:

```text
Baca docs/HANDOFF.md, CLAUDE.md, dan docs/design/DESIGN.md. Saya akan mengubah desain Simpul. Jalankan `make gallery` supaya saya bisa melihat galeri, lalu tunggu instruksi desain saya. Ikuti aturan di CLAUDE.md (skill per tugas, TDD, golden test) dan ajukan keputusan sebagai ronde bernomor dengan rekomendasi.
```
