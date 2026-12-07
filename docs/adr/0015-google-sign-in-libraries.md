# ADR-0015: Google Sign-In libraries: go-oidc, google_sign_in, google_sign_in_web

Date: 2026-12-07. Status: Accepted.

## Context
TKT-04 adds Google Sign-In. The clients obtain a Google ID token and the API must verify its signature, issuer, audience and expiry. Each library is a new dependency.

## Decision
- API: `github.com/coreos/go-oidc/v3` verifies the ID token against Google's JWKS (`https://www.googleapis.com/oauth2/v3/certs`, cached remote key set). Client ID and issuer checks are done by Simpul after verification, because Android and web use different client IDs and Google issues both `accounts.google.com` and `https://accounts.google.com`. The token is accepted only with `email_verified` true and a non-empty email. `github.com/go-jose/go-jose/v4` (already pulled in by go-oidc) signs tokens in tests. `golang.org/x/oauth2` also arrives, as an indirect dependency of go-oidc.
- Mobile: `google_sign_in` on Android and `google_sign_in_web` for the PWA.

## Consequences
Two small API dependencies. Tests use a static key set, so no network is needed. The key set is injected, which keeps the verifier testable.

## Alternatives
`google.golang.org/api/idtoken` (rejected: large dependency tree for one function); hand-rolled JWKS fetch and RS256 verification (rejected: key rotation, caching and algorithm checks are easy to get wrong).
