# Panduan Arsitektur Awal (TKT-01 dan TKT-02)

Panduan step by step untuk membangun kerangka Simpul sampai "walking skeleton" jalan di Mac dan di CI (TKT-02), lalu nanti hidup di staging dan production (TKT-02D, ADR-0012). Ditulis untuk dikerjakan pelan-pelan bersama Claude: satu langkah per putaran, kamu menjalankan atau menyetujui, lalu kita cek hasilnya sebelum lanjut.

Sumber kebenaran tetap `docs/spec/` (terutama 6 Arsitektur, 8 Skema, 9 API, 15 DevOps, 16 Tiket) dan `docs/adr/`. Panduan ini hanya mengurutkan pekerjaannya.

## Cara kerja tiap langkah

1. Claude menjelaskan **tujuan** dan **kenapa** langkah itu ada (satu paragraf).
2. Claude menunjukkan perintah atau file yang akan dibuat; kamu menyetujui atau menjalankannya sendiri.
3. Kita cek **selesai jika** bersama. Baru lanjut ke langkah berikutnya.
4. Skill dipanggil sesuai tabel di `CLAUDE.md`. Di awal setiap tiket: `2-coding:writing-plans`. Selama coding: `2-coding:test-driven-development` + `2-coding:ponytail`. Kalau ada error: `2-coding:systematic-debugging`. Di akhir tiket: `3-code-audit:mp-code-review` + `antislop-code`.

UI pada tahap ini **sengaja polos** (widget bawaan Flutter tanpa warna atau komponen custom), sesuai D-51.

## Status mesin (dicek ulang 2026-12-03 setelah A1–A3)

| Alat | Status |
| --- | --- |
| Go | 1.27.4 aktif (Homebrew, ikut terpasang bersama golangci-lint); 1.25.6 lama masih ada di `/usr/local/go` |
| Flutter / Dart | 3.41.6 / 3.11.4 terpasang |
| Java | 24 terpasang (dipakai openapi-generator untuk client Dart) |
| Node / npm | 23.7 terpasang |
| git | terpasang |
| Docker | 29.8.2 via OrbStack (A1) |
| GitHub CLI (gh) | 2.106.0, login HTTPS (A2) |
| sqlc, goose, oapi-codegen, golangci-lint | v1.31.1, v3.30.2, v2.9.0, 2.15.0 (A3) |
| cloudflared | **belum** (baru perlu di TKT-02D, di host deploy) |

---

## Fase A: Persiapan mesin

### Langkah A1: Docker
- **Tujuan:** menjalankan PostgreSQL lokal dan testcontainers untuk integration test.
- **Kenapa:** ADR-0002 dan spec 14.2 mewajibkan tes terhadap Postgres sungguhan, bukan mock.
- **Pilihan:** Docker Desktop (gratis untuk penggunaan pribadi) atau OrbStack (lebih ringan di Mac). Rekomendasi: OrbStack.
- **Selesai jika:** `docker run --rm hello-world` berhasil.

### Langkah A2: GitHub CLI
- `brew install gh`, lalu `gh auth login` (kamu yang login, Claude tidak memegang kredensial).
- **Selesai jika:** `gh auth status` menunjukkan akunmu.

### Langkah A3: Tool Go
- `go install github.com/sqlc-dev/sqlc/cmd/sqlc@latest`
- `go install github.com/pressly/goose/v3/cmd/goose@latest`
- `go install github.com/oapi-codegen/oapi-codegen/v2/cmd/oapi-codegen@latest`
- `brew install golangci-lint`
- Pastikan `~/go/bin` ada di PATH.
- **Selesai jika:** keempat perintah menjawab `version`.

### Langkah A4: Flutter siap untuk Android dan web
- `flutter doctor` tanpa error untuk Android toolchain dan Chrome.
- Uji lokal memakai iOS Simulator (Safari, build web sebagai PWA) dan Chrome; tanpa emulator Android di Mac (D-53). APK tetap diuji oleh job CI Android.
- Lisensi Android SDK tetap diterima supaya `flutter build apk` bisa jalan.
- **Selesai jika:** build web dari `flutter create` contoh sementara terbuka di Chrome dan di Safari pada iOS Simulator.

---

## Fase B: TKT-01 Repository dan tooling

Mulai fase ini dengan `2-coding:writing-plans` untuk TKT-01.

### Langkah B1: Git dan repo GitHub
- `git init`, `.gitignore` (Go, Flutter, macOS, `.env`, `.antislop-pixel/`), `LICENSE` (MIT).
- Arsip v0.1 sudah dipindah ke `~/Coding/simpul-private/` dan nama perusahaan dihapus (2026-12-03), jadi commit pertama aman untuk repo publik.
- Commit pertama berisi `docs/`, `CLAUDE.md`, `README.md`. Buat repo publik `simpul` dengan `gh repo create`.
- Mulai branch `tkt-01-repo-tooling`.
- **Selesai jika:** repo ada di GitHub, branch kerja aktif.

### Langkah B2: Kerangka folder monorepo
- Buat folder sesuai spec 6.4: `apps/api`, `apps/mobile`, `packages/contract`, `packages/api_client_dart`, `infra/`, `docs/`, `qa/` (kosong dulu).
- Root `Makefile` dengan target: `generate`, `test`, `lint`, `dev-db`.
- **Selesai jika:** `make` menampilkan daftar target.

### Langkah B3: Kontrak OpenAPI pertama
- `packages/contract/openapi.yaml` (OpenAPI 3.0) berisi **hanya** yang dibutuhkan skeleton: `GET /health/live`, `GET /health/ready`, `POST /auth/demo` (mengembalikan profil sederhana), skema `Problem` (RFC 9457).
- Lint dengan `npx @redocly/cli lint`.
- **Kenapa sekecil ini:** contract-first (ADR-0003) berarti setiap endpoint baru masuk kontrak di tiketnya sendiri.
- **Selesai jika:** lint bersih.

### Langkah B4: Modul Go dan kerangka server
- `go mod init github.com/<akun-github>/simpul/apps/api`.
- Dependensi awal: Gin, pgx/v5, goose (library), oapi-codegen runtime.
- Struktur sesuai spec 6.4 dan 6.5: `cmd/api/main.go`, `internal/config`, `internal/platform` (pool database, `WithTx`, logger slog JSON, request id, error problem+json), `internal/httpapi` (kode hasil generate + adapter).
- `main.go`: baca config → buka pool → jalankan migrasi goose (embedded) → pasang router Gin → graceful shutdown lewat context.
- Skill: `golang-database`, `golang-concurrency` (shutdown dan goroutine), `2-coding:ponytail`.
- **Selesai jika:** `go build ./...` sukses dan server menjawab `/health/live`.

### Langkah B5: Generate server dari kontrak
- Konfigurasi oapi-codegen untuk gin strict server. Output masuk `internal/httpapi`, di-commit, tidak pernah diedit manual.
- **Selesai jika:** `make generate` menghasilkan kode tanpa diff kedua kalinya.

### Langkah B6: Migrasi dan query pertama
- Migrasi inkremental (D-52): `00001_users.sql` hanya membuat tabel `users` sesuai spec 8.3 (kolom lengkap, supaya tiket berikutnya tidak perlu mengubahnya).
- sqlc: query `CreateDemoUser` dan `GetUserByID`.
- **Selesai jika:** migrasi naik di Postgres lokal (`make dev-db`) dan sqlc generate bersih.

### Langkah B7: Tes pertama (TDD)
- Tulis dulu integration test dengan testcontainers: `GET /health/ready` = 200, `POST /auth/demo` = 201 dengan profil demo yang `isDemo = true` dan `demoExpiresAt` ±24 jam.
- Lihat tesnya gagal, baru implementasikan handler dan service demo.
- Skill: `2-coding:test-driven-development`, `golang-testing`.
- **Selesai jika:** `make test` hijau.

### Langkah B8: Aplikasi Flutter
- `flutter create apps/mobile --org id.simpul --project-name simpul --platforms android,web`.
- Konfigurasi lewat `--dart-define` (`APP_ENV`, `API_BASE_URL`), flavor Android `staging` dan `prod` (spec 15.1).
- Paket awal: Riverpod, go_router, dio, intl (ARB `id` dan `en`).
- File `lib/core/semantics_ids.dart` dan aturan `Semantics(identifier: ...)` dipakai sejak widget pertama (spec 12.6).
- Lapisan `PlatformCapabilities` versi kosong (spec 12.7).
- Skill: `flutter-apply-architecture-best-practices`, `flutter-setup-declarative-routing`.
- **Selesai jika:** app jalan di Chrome dan di Safari iOS Simulator, menampilkan satu layar polos.

### Langkah B9: Client Dart dari kontrak
- openapi-generator (dart-dio) → `packages/api_client_dart`, dijalankan dari `make generate`.
- Satu tombol "Coba tanpa akun" memanggil `POST /auth/demo` lalu menampilkan nama demo.
- **Selesai jika:** dari app di Safari iOS Simulator, tombol itu menampilkan profil dari API lokal.

### Langkah B10: CI GitHub Actions
- Workflow `api`: golangci-lint, cek diff generate, `go test` (dengan testcontainers).
- Workflow `mobile`: format, analyze, `flutter test`, build web.
- Workflow `contract`: lint OpenAPI (oasdiff ditambah setelah kontrak punya versi di main).
- Skill: `golang-continuous-integration`.
- **Selesai jika:** PR TKT-01 hijau di GitHub.

### Langkah B11: Tutup TKT-01
- Review dengan `3-code-audit:mp-code-review` + `antislop-code`, kamu review sendiri bagian migrasi dan `WithTx`.
- Merge ke `main`.

---

## Fase C: TKT-02 Walking skeleton lokal (D-54)

Hosting ditunda (D-54). TKT-02 hanya berisi hal yang jalan di Mac dan di CI GitHub. Plan: `docs/superpowers/plans/2026-12-03-tkt-02-walking-skeleton.md`.

### Langkah C1: Image API dan stack lokal
- `make stack-up` membangun image `simpul-api:local` dan menjalankan API + Postgres dari `infra/docker-compose.yml` (API di `127.0.0.1:18080`). `make stack-down` menghentikannya.
- **Selesai jika:** `make infra-test` lulus dan tombol "Coba tanpa akun" di Safari iOS Simulator menampilkan "Demo" lewat stack ini.

### Langkah C2: CI
- Job `image` membangun dan smoke-test image; job `apk` membangun APK flavor staging.
- **Selesai jika:** kedua job hijau di PR TKT-02.

---

## Fase Deploy: TKT-02D (nanti, sebelum beta)

Langkah di bawah menunggu keputusan host (homelab atau VPS) dan domain. Beberapa langkah butuh tindakanmu sendiri: Claude memandu, kamu yang mengeksekusi di akun milikmu.

### Langkah D1: Domain
- Beli `simpul.my.id` (atau alternatif terdekat), arahkan nameserver ke Cloudflare.
- **Selesai jika:** domain aktif di dashboard Cloudflare.

### Langkah D2: Akses homelab
- Tanyakan ke temanmu: akses SSH, Docker terpasang, spesifikasi (CPU, RAM, disk), apakah disk terenkripsi.
- **Selesai jika:** kamu bisa `ssh` dan `docker ps` di homelab.

### Langkah D3: Image API
- `Dockerfile` multi-stage (build Go → image minimal).
- CI di `main`: build `sha-<commit>`, tag `:staging`, push ke GHCR. Tag versi: retag digest yang sama ke `:prod` (ADR-0009).
- **Selesai jika:** image muncul di GHCR.

### Langkah D4: Compose staging dan production
- Di homelab: proyek `simpul-staging` dan `simpul-prod`, masing-masing dengan Postgres sendiri dan `.env` sendiri (secret berbeda).
- `cloudflared` menghubungkan `api-staging.simpul.my.id` dan `api.simpul.my.id`.
- **Selesai jika:** `https://api-staging.simpul.my.id/api/v1/health/ready` menjawab 200 dari internet.

### Langkah D5: Deployer pull-based
- Skrip + systemd timer tiap 2 menit: bandingkan digest GHCR, pull, restart, cek `/api/v1/health/ready`, rollback kalau gagal.
- **Selesai jika:** merge kecil ke `main` muncul di staging dalam ±5 menit tanpa kamu menyentuh homelab.

### Langkah D6: PWA di Cloudflare Pages
- Build web di CI: `main` → branch `staging` (`staging.simpul.my.id`), tag → production (`app.simpul.my.id`).
- Manifest PWA dan ikon sementara.
- **Selesai jika:** di iPhone, buka `staging.simpul.my.id`, Add to Home Screen, tombol "Coba tanpa akun" menampilkan profil.

### Langkah D7: APK staging
- CI membuat APK flavor `staging` (`id.simpul.simpul.staging`) sebagai artifact.
- **Selesai jika:** APK terpasang di HP Android dan menampilkan profil dari staging.

### Langkah D8: Backup
- `pg_dump` malam hari per environment, dienkripsi dengan age, upload ke Cloudflare R2.
- Uji restore sekali ke database kosong.
- **Selesai jika:** ada file backup di R2 dan restore berhasil.

### Langkah D9: Rilis production pertama
- Tag `v0.1.0` → image dipromosikan ke `:prod`, PWA ke `app.simpul.my.id`.
- **Selesai jika:** walking skeleton jalan di production. TKT-02D selesai (M6).

---

## Setelah skeleton

TKT-03 (auth email) selesai di branch `tkt-03-email-auth`; berikutnya TKT-04 (Google Sign-In). Sebelum tiket dengan UI berat (paling lambat TKT-07 onboarding), design system dilanjutkan dengan referensi visual dari kamu (D-51).
