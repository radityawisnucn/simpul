<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 11. Security and Privacy

### 11.1 Threat model (STRIDE, condensed)

| Threat | Example | Mitigation |
| --- | --- | --- |
| Spoofing | stolen refresh token | rotation + family revocation on reuse; httpOnly SameSite=Strict cookie on web; secure storage on Android; logout everywhere on password reset |
| Spoofing | forged Google token | verify signature, issuer, audience (our client IDs), expiry, email_verified |
| Tampering | client sends another user's account id | every query scoped by user id; 404 on foreign ids |
| Tampering | edit ledger rows directly | append-only triggers; reconciliation job |
| Repudiation | "I never recorded that" | journals immutable; audit_log for auth and destructive actions with requestId |
| Information disclosure | card numbers in a database dump | AES-256-GCM at rest, key only in environment; backups encrypted with age |
| Information disclosure | XSS steals tokens in the PWA | no tokens in localStorage; access token in memory; strict CSP on the PWA host |
| Information disclosure | homelab owner reads data | disclosed in the privacy policy; disk encryption on the host recommended; card numbers encrypted regardless |
| Denial of service | brute force login or OTP | rate limits (FR-SYS-03), OTP attempts capped at 5, Cloudflare in front |
| Denial of service | demo abuse | 10 demos per hour per IP, quotas, 24 h purge |
| Elevation of privilege | user calls admin endpoint | role check middleware; ADMIN only via database seed |

### 11.2 Role matrix

| Capability | USER | DEMO | ADMIN |
| --- | --- | --- | --- |
| All own domain endpoints | yes | yes (with limits) | yes |
| Change or set password, delete account | yes | no | yes |
| Reconcile endpoint | no | no | yes |

### 11.3 Data classification

| Class | Data | Handling |
| --- | --- | --- |
| Secret | password hashes, refresh token hashes, OTP hashes, encryption keys, JWT secret | never logged, never returned |
| Confidential | balances, journals, assets, card numbers, email | owner only; card numbers encrypted; no emails in logs |
| Internal | request ids, audit actions | logs |
| Public | catalog, OpenAPI | open |

### 11.4 Configuration and headers

- Secrets only in environment, loaded from a `.env` file on the homelab that is not in git; each `.env.example` lists names, with values only for local development that are not secrets (the root file matches `infra/docker-compose.dev.yml`; `infra/.env.example` leaves the password empty).
- CORS: allow origin `https://app.simpul.my.id` (and `http://localhost:<port>` when `APP_ENV=local`) with credentials; the matched origin is echoed, never a wildcard.
- Headers on the API: `Strict-Transport-Security`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: no-referrer`, `Cache-Control: no-store` on authenticated responses (every bearer route, the 401 and the 400 of a bad parameter included, and the `/auth` routes). HSTS is sent when `APP_ENV` is not local.
- PWA host (Cloudflare Pages `_headers`, `apps/mobile/web/_headers`): CSP allowing self, the API origins, Google sign-in origins and Flutter's fallback font host; `frame-ancestors 'none'`. The web build uses `--no-web-resources-cdn`, so CanvasKit is served from the PWA host and no script origin beyond Google sign-in is allowed.
- Logs: never an email, token, OTP, card number or password. Request and panic text is not logged either (a rejected query value or a panic message can hold user data); the log gets the error type. `TestLogs_*` guard this.
- Gitleaks in CI; dependency scanning with govulncheck and `dart pub outdated` review per milestone.
