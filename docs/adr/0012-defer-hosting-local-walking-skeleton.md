# ADR-0012: Defer hosting; the walking skeleton runs locally until TKT-02D

Date: 2026-12-03. Status: Accepted. Amends ADR-0009 (when it is implemented and which host).

## Context
ADR-0009 planned staging and production on a friend's homelab from milestone M1. The domain is not bought and there is no homelab access yet. The owner wants product work to continue without waiting on hosting, and wants to keep the option of a VPS instead of the homelab.

## Decision
- TKT-02 ships only what runs on the laptop and in GitHub CI: the api image (`apps/api/Dockerfile`), one production-like compose file (`infra/docker-compose.yml`) run locally with `make stack-up`, an image smoke test (`make infra-test`) and a staging APK build check.
- Everything that needs a host moves to TKT-02D in M6, before the beta: domain, host, tunnel, Pages, R2 backups, the pull-based deployer, staging and production, and the image push to GHCR.
- The host choice is reopened in TKT-02D: the homelab of ADR-0009 stays the default candidate; a VPS is the alternative. ADR-0009's promotion model and pull-based deploy stay the plan for whichever host is chosen.
- Spec record: D-54 (Part 18); A-11 is deferred.

## Consequences
- The same compose file must run unchanged on the future host; host-specific values come only from `.env`.
- Until TKT-02D, "deployed and demonstrated" in the Definition of Done (16.4) means demonstrated locally: iOS Simulator Safari against the local stack, and the APK build in CI.
- Images and CI actions added by TKT-02: `golang:1.27-alpine` (build stage), `gcr.io/distroless/static-debian12:nonroot` (runtime), `postgres:16-alpine`, `docker/setup-buildx-action`, `docker/build-push-action`, `actions/setup-java`; local lint images `koalaman/shellcheck:v0.10.0` and `rhysd/actionlint:1.7.7`. Base images are pinned by tag; TKT-02D pins them by digest when images start being pushed.
- TKT-02D will add `docker/login-action`, `docker/metadata-action`, `cloudflare/wrangler-action` and `cloudflare/cloudflared`.
- Milestone hours move from M1 (30 h) to M6 (70 h); the total is unchanged.

## Alternatives
Keep TKT-02 as planned and wait for the domain and homelab (rejected: blocks all product work); deploy to a free PaaS meanwhile (rejected in ADR-0009: sleeps, and it would be throwaway work).
