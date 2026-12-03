# ADR-0003: Contract-first OpenAPI with generated server and client

Date: 2026-12-03. Status: Accepted.

## Context
One API serves the Android app and the PWA from one Flutter codebase. Hand-written DTOs on both sides drift.

## Decision
`packages/contract/openapi.yaml` (OpenAPI 3.0) is written first. oapi-codegen generates the Go server interface and models (gin strict server); openapi-generator (dart-dio) generates `packages/api_client_dart`. Generated code is committed and never edited by hand. CI regenerates and diffs; oasdiff blocks unlabelled breaking changes. Errors follow RFC 9457 with stable codes.

## Consequences
- Contract changes come first in every PR and are reviewable on their own.
- The generators constrain some OpenAPI features (keep schemas simple, avoid exotic oneOf).
- Accepted with this decision, because generated code needs them: Go `oapi-codegen/runtime`, `getkin/kin-openapi` (embedded spec served at `/openapi.yaml`) and `google/uuid` (UUID type of the generated models, reused by sqlc); Dart `built_value`, `built_collection`, `one_of` and `build_runner` inside `packages/api_client_dart`. Tool versions are pinned: oapi-codegen, sqlc and goose through the `tool` block in `apps/api/go.mod`, openapi-generator through `packages/contract/openapitools.json`, Redocly CLI in `packages/contract/package.json`. (Added 2026-12-03, TKT-01.)

## Alternatives
Code-first with swaggo annotations (rejected: contract follows code); hand-written clients (rejected: drift).
