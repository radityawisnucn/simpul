# ADR-0016: Mail delivery: Resend over HTTP, file mailer for local

Date: 2026-12-07. Status: Accepted.

## Context
TKT-05 sends a six-digit password-reset code by email (D-20). The API needs one outbound call and a way to run without a mail account on a developer machine.

## Decision
- `internal/mail` defines `Mailer` with one method, `Send(ctx, Message{To, Subject, Text})`.
- Production and staging use Resend through its HTTP API (`POST https://api.resend.com/emails`, bearer key, JSON body) with `net/http`. No SDK, so no new dependency. The caller supplies the `*http.Client`, which carries the timeout. Errors state the status code only, never the recipient.
- Local (`APP_ENV=local`) uses a file mailer that writes one `.eml` per message into `tmp/mail` (directory 0700, files 0600). It writes files and never logs content, because the code in the mail is a secret (NFR-OBS-01). `tmp/` is gitignored.
- `RESEND_API_KEY` and `MAIL_FROM` are required unless `APP_ENV=local`.

## Consequences
No dependency added. The Resend base URL is injectable inside the package, so tests run against `httptest` without network. A mail provider outage surfaces as a send error that the forgot-password flow hides from the caller by design.

## Alternatives
SMTP relay (rejected, the D-20 alternative: needs a relay account and TLS and auth handling that the HTTP API avoids); the Resend Go SDK (rejected: a dependency for one POST).
