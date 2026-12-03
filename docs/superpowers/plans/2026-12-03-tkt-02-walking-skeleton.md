# TKT-02 Walking Skeleton (local) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use subagent-driven-development (recommended) or executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The TKT-01 skeleton runs as a production-like stack on the laptop: the API image, PostgreSQL, and the release web build. CI proves the image and the Android build on every PR. Anything that needs a host (homelab, VPS or Cloudflare) is deferred to a later deploy ticket.

**Architecture:**
- One distroless API image built from `apps/api/Dockerfile`.
- One compose file, `infra/docker-compose.yml`, that will later run unchanged on whatever host is chosen. Today it runs locally as project `simpul-local`.
- CI builds the image without pushing it, and builds the staging-flavor APK as a check.
- No registry push, no tunnel, no Pages and no backup upload in this ticket.

**Tech Stack:**
- Docker multi-stage build (`golang:1.27-alpine` to `gcr.io/distroless/static-debian12:nonroot`) and Docker Compose.
- GitHub Actions with `docker/build-push-action` (`push: false`).
- Flutter APK build.

**Spec:**
- `docs/spec/15-devops-environments-release.md` (15.1 local, 15.3 pipelines)
- `docs/spec/06-architecture-and-decisions.md` 6.4 and 6.6
- `docs/spec/16-delivery-plan-tickets-risks.md` (TKT-02 row)
- `docs/adr/0009-homelab-staging-pull-deploy.md`

**Branch:** `tkt-02-walking-skeleton`, cut from `main` after the owner merges PR #1.

## Owner decision (2026-12-03)

Hosting work is deferred: homelab or VPS, Cloudflare Tunnel, Pages, R2, the domain, the deployer, and the staging and production environments. These move to a new ticket, **TKT-02D Deploy pipeline**, scheduled before the beta (M7). The host choice reopens there (ADR-0009 stays the default candidate). Task 3 records this as D-54.

## Global Constraints

- Money and ledger rules are untouched. This ticket adds no business logic.
- Secrets never go in git. `infra/.env.example` lists names only (spec 11).
- The compose file must run unchanged on a future host. Host-specific values come only from `.env`.
- The api publishes only on `127.0.0.1` (no public bind).
- Never add an application dependency without an ADR. The CI actions and base images are listed in ADR-0009 (Task 3).
- Plain widgets only; design system paused (D-51). This ticket has no UI change.

## Review Focus

1. **The API starts before PostgreSQL accepts connections.** Expect compose to wait for the `pg_isready` healthcheck, so the first `/api/v1/health/ready` succeeds without restarts. Test: smoke step 3 in Task 1.
2. **Port exposure.** Expect `docker compose port api 8080` to show `127.0.0.1`, never `0.0.0.0`. Test: smoke step 5 in Task 1.
3. **The image runs as root, or contains secrets.** Expect the image to run as user `nonroot` and contain no `.env` or coverage files. Test: smoke step 6 in Task 1.
4. **A stack restart loses data.** Expect a demo user created before `docker compose restart` to still exist afterwards, because the data is in a named volume. Test: smoke step 7 in Task 1.
5. **The Android flavor build breaks unnoticed.** Expect CI to fail the PR if `flutter build apk --flavor staging` fails (D-53). Test: Task 2 job `apk`.

---

### Task 1: API image and local production-like compose

**Files:**
- Create: `apps/api/Dockerfile`, `apps/api/.dockerignore`
- Create: `infra/docker-compose.yml`, `infra/.env.example`
- Create: `infra/test/compose_smoke.sh`, `infra/test/smoke.env`
- Modify: `Makefile` (targets `stack-up`, `stack-down`, `infra-test`)

**Interfaces:**
- Produces:
  - Image `simpul-api:<tag>`. The binary is `/api`, it listens on `:8080`, and it runs as user `nonroot`.
  - Compose services `postgres` and `api`.
  - Compose variables `API_IMAGE`, `API_TAG`, `API_HOST_PORT`, `POSTGRES_PASSWORD`, `APP_ENV`, `APP_ORIGIN`, `LOG_LEVEL`.
  - `make stack-up`: builds `simpul-api:local` and starts project `simpul-local` with `infra/.env` (copied from `.env.example` if missing). The API is on `127.0.0.1:18080`.

- [ ] **Step 1: Write the failing smoke test `infra/test/compose_smoke.sh`** (`set -euo pipefail`, `trap 'compose down -v' EXIT`). In order, it:
  1. Builds `simpul-api:smoke` from `apps/api`.
  2. Runs `docker compose -f infra/docker-compose.yml -p simpul-smoke --env-file infra/test/smoke.env up -d --wait`.
  3. Retries `curl -fsS 127.0.0.1:18090/api/v1/health/ready` every second for up to 30 seconds. The body must equal `{"status":"ok"}`, and `docker inspect` must show the api container's restart count is 0.
  4. Checks that `POST 127.0.0.1:18090/api/v1/auth/demo` returns status `201`.
  5. Checks that `docker compose ... port api 8080` starts with `127.0.0.1:`.
  6. Checks that `docker image inspect -f '{{.Config.User}}' simpul-api:smoke` equals `nonroot`.
  7. Restarts the stack, waits for ready again, then checks that `SELECT count(*) FROM users` (run via `docker compose exec postgres psql`) is ≥ 1.

  `smoke.env` sets `API_IMAGE=simpul-api`, `API_TAG=smoke`, `API_HOST_PORT=18090`, `APP_ENV=staging`, `APP_ORIGIN=http://localhost:5050`, `POSTGRES_PASSWORD=smoke-only` and `LOG_LEVEL=info`.
- [ ] **Step 2: Run `make infra-test` and confirm it FAILS** because the Dockerfile is missing.
- [ ] **Step 3: Write the Dockerfile and `.dockerignore`.**
  - Build stage: `golang:1.27-alpine`. Copy `go.mod` and `go.sum` and run `go mod download` as their own layer, then copy the source and run `CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /api ./cmd/api`.
  - Final stage: `gcr.io/distroless/static-debian12:nonroot`, with `USER nonroot:nonroot`, `EXPOSE 8080` and `ENTRYPOINT ["/api"]`.
  - `.dockerignore` excludes `.env*`, `*.out`, `coverage*` and `tmp/`.
- [ ] **Step 4: Write `infra/docker-compose.yml` and `infra/.env.example`.**
  - `postgres`: `postgres:16-alpine`, `POSTGRES_USER=simpul`, `POSTGRES_DB=simpul`, `POSTGRES_PASSWORD`, named volume `pgdata`, and a healthcheck running `pg_isready -U simpul` every 2 seconds.
  - `api`: `${API_IMAGE}:${API_TAG}`, `pull_policy: missing`, `restart: unless-stopped`, ports `127.0.0.1:${API_HOST_PORT}:8080`, and `depends_on: postgres: condition: service_healthy`.
    - Environment: `DATABASE_URL=postgres://simpul:${POSTGRES_PASSWORD}@postgres:5432/simpul?sslmode=disable`, `HTTP_ADDR=:8080`, plus `APP_ENV`, `APP_ORIGIN` and `LOG_LEVEL`.
  - `.env.example`: every variable name, with local defaults only (`API_HOST_PORT=18080`, `APP_ENV=local`). `POSTGRES_PASSWORD` stays empty, with a comment saying to set it.
- [ ] **Step 5: Add the Makefile targets.**
  - `infra-test` runs `bash infra/test/compose_smoke.sh`, plus shellcheck via `docker run --rm -v "$PWD":/mnt -w /mnt koalaman/shellcheck:v0.10.0 infra/test/*.sh`.
  - `stack-up` and `stack-down` run the `simpul-local` project.
- [ ] **Step 6: Run `make infra-test` and confirm it PASSES.** Report the image size from `docker image ls simpul-api:smoke`; expect it under 30 MB.
- [ ] **Step 7: Manual check in the iOS Simulator.**
  1. Run `make stack-up`.
  2. Serve `apps/mobile/build/web` on 5050, built with `--dart-define=API_BASE_URL=http://localhost:18080/api/v1`.
  3. In Safari, "Coba tanpa akun" should show "Demo".
  4. Run `make stack-down`.
- [ ] **Step 8: Commit** with `feat(infra): api image and production-like local compose stack`.

### Task 2: CI checks the image and the Android build

**Files:**
- Modify: `.github/workflows/api.yml` (new job `image`)
- Modify: `.github/workflows/mobile.yml` (new job `apk`)

**Interfaces:**
- Consumes: the Dockerfile and the smoke script from Task 1, and the `staging` Android flavor from TKT-01.
- Produces: two required-looking checks on PRs, `image` and `apk`. Neither pushes or uploads anything.

- [ ] **Step 1: Add job `image` to `api.yml`.**
  - Settings: `needs: api`, `permissions: contents: read`.
  - Steps: checkout, `docker/setup-buildx-action@v3`, `docker/build-push-action@v6` (`context: apps/api`, `push: false`, `load: true`, `tags: simpul-api:smoke`, `cache-from/to: type=gha`), then `bash infra/test/compose_smoke.sh` with `SKIP_BUILD=1`. The script skips its own build step when `SKIP_BUILD=1`; add that branch in Task 1's script.
  - Add `infra/**` to the workflow's path filters.
- [ ] **Step 2: Add job `apk` to `mobile.yml`.**
  - Settings: `needs: mobile`.
  - Steps: `actions/setup-java@v4` (`temurin`, `17`), the same flutter setup as the existing job, then `flutter build apk --flavor staging --debug`. There is no artifact upload, because there is no staging API to point at yet (D-54).
- [ ] **Step 3: Lint the workflows** with `docker run --rm -v "$PWD":/repo -w /repo rhysd/actionlint:1.7.7`. Expected: no output, exit 0.
- [ ] **Step 4: Commit** with `ci: build and smoke-test the api image, build the staging apk`. The real check is the PR run.

### Task 3: Record the deferral and sync docs

**Files:**
- Modify: `docs/spec/18-decision-log-assumptions-backlog.md`. Add row **D-54**: hosting work is deferred to TKT-02D before beta. That covers homelab or VPS, tunnel, Pages, R2, domain, deployer, staging and prod. The host choice reopens there. Mark assumption A-11 as "Deferred (D-54)".
- Modify: `docs/spec/16-delivery-plan-tickets-risks.md`.
  - The TKT-02 row becomes: "api image, production-like local compose, CI image smoke and APK build".
  - New row **TKT-02D Deploy pipeline**, depending on 02 and scheduled before TKT-25. It takes over every removed item from the old TKT-02 row.
  - Move the domain purchase into TKT-02D.
- Modify: `docs/spec/15-devops-environments-release.md`: add one line under 15.1 noting that staging and production are not provisioned until TKT-02D (D-54).
- Modify: `docs/adr/0009-homelab-staging-pull-deploy.md`. Add "Status note 2026-12-03: implementation deferred to TKT-02D, host (homelab or VPS) to be confirmed then (D-54)". Add a Consequences line listing the CI images and actions: `docker/*`, distroless, `koalaman/shellcheck`, `rhysd/actionlint`.
- Modify: `docs/ARCHITECTURE-GUIDE.md`. Fase C becomes the local skeleton (Tasks 1–2). The old C1–C9 move to a new section "Fase Deploy (TKT-02D, later)" with the text kept.
- Modify: `docs/HANDOFF.md`, `CLAUDE.md` (status line, plus the `make stack-up` and `make infra-test` commands).
- Regenerate `docs/SIMPUL-SPEC-v1.0.md` with its header command.

- [ ] **Step 1: Write the edits above.**
- [ ] **Step 2: Run `make lint test infra-test` from the root.** Expect everything green.
- [ ] **Step 3: Commit** with `docs: defer hosting to TKT-02D (D-54) and sync spec`.
- [ ] **Step 4: Finish the ticket.** Push, open a PR with the template (TKT-02), let CI go green, then review with `3-code-audit:mp-code-review` + `antislop-code`.
