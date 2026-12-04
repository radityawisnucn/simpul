# ADR-0011: JWT access + rotating refresh, cookie on web

Date: 2026-12-03. Status: Accepted.

## Context
Real users on Android and on a PWA. Tokens in browser localStorage can be stolen through XSS. Google login is wanted; Apple login needs a paid developer account.

## Decision
- Access token: HS256 JWT, 15 minutes. Refresh token: 256-bit random, stored as SHA-256, 30 days, rotated on every use; reuse of a rotated token revokes the whole family.
- Android: both tokens in the response body, stored in flutter_secure_storage.
- Web/PWA: refresh token in an httpOnly, Secure, SameSite=Strict cookie scoped to `/api/v1/auth` on `api.simpul.my.id`; access token in memory only. Cookie endpoints require `X-Requested-With` and an allowed `Origin`. CORS allows only the app origin with credentials.
- Passwords: Argon2id (64 MiB, t=3, p=2). Google Sign-In with server-side ID token verification; automatic linking when `email_verified` is true. `users.google_sub` and `users.password_hash` are both nullable (at least one required). Apple is Won't for v1.0.
- Password reset by 6-digit email OTP (Resend), 10 minutes, 5 attempts.

## Consequences
No tokens readable by page scripts on web; simple user table; adding Apple later is one column.

## Alternatives
Long-lived JWT (rejected: not revocable); localStorage tokens (rejected: XSS); separate identities table (rejected: simplicity).

## Amendment (2026-12-04, TKT-03)
The web refresh cookie is named `simpul_refresh`, is host-only (no `Domain` attribute) and has Path `/api/v1/auth`. `Secure` is omitted only when `APP_ENV=local`, because local development runs over `http://localhost`. Local web must therefore call the API via `localhost`, not `127.0.0.1`, so the cookie host matches.
