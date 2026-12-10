# ADR-0015: Google Sign-In libraries: go-oidc, google_sign_in, google_sign_in_web

Date: 2026-12-07. Status: Accepted.

## Context
TKT-04 adds Google Sign-In. The clients obtain a Google ID token and the API must verify its signature, issuer, audience and expiry. Each library is a new dependency.

## Decision
- API: `github.com/coreos/go-oidc/v3` verifies the ID token against Google's JWKS (`https://www.googleapis.com/oauth2/v3/certs`, cached remote key set). Client ID and issuer checks are done by Simpul after verification, because Android and web use different client IDs and Google issues both `accounts.google.com` and `https://accounts.google.com`. The token is accepted only with `email_verified` true and a non-empty email. `github.com/go-jose/go-jose/v4` (already pulled in by go-oidc) signs tokens in tests. `golang.org/x/oauth2` also arrives, as an indirect dependency of go-oidc.
- Mobile: `google_sign_in` on Android and `google_sign_in_web` for the PWA.

## Linking policy
A verified Google email that matches an existing account links automatically. Registration does not verify email (D-47), so whoever registered that email first may not be its owner. When linking an account that has a password, the API clears the password and revokes every refresh token of that user in the same transaction, then issues the Google session. An attacker who pre-registered the victim's email loses access; the real owner can set a new password afterwards. Refresh tokens are revoked on every link, whether or not the account had a password. An access token issued before the link stays valid until its 15-minute expiry; its refresh token is revoked, so it cannot be renewed. Accounts already linked by `google_sub` are not touched (decided 2026-12-08).

## Consequences
Two small API dependencies. Tests use a static key set, so no network is needed. The key set is injected, which keeps the verifier testable.

## Alternatives
`google.golang.org/api/idtoken` (rejected: large dependency tree for one function); hand-rolled JWKS fetch and RS256 verification (rejected: key rotation, caching and algorithm checks are easy to get wrong).
