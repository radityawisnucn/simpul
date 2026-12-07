# Runbook: Resend (password-reset mail)

Owner steps to send real mail. The API sends the reset code through Resend over HTTP (ADR-0016). Keys are secrets: they live in `.env` (ignored) or the environment's secret store, never in git.

## Local (TKT-05): no Resend needed

1. In `.env` leave `RESEND_API_KEY` and `MAIL_FROM` empty (the defaults in `.env.example`) and keep `APP_ENV=local`.
2. Request a code with `POST /auth/password/forgot`. The API writes the message to `tmp/mail/<unix-nanos>.eml`, relative to the directory the API runs in (`apps/api/tmp/mail` with `make run`). The newest file has the 6-digit code.
3. The folder is local scratch. Delete the files when done.

## Real sending (later, TKT-02D: staging and production)

1. Create a Resend account at resend.com.
2. Domains > Add domain: the sender domain from TKT-02D (D-54). Add the DNS records Resend shows (SPF, DKIM) and wait for "Verified". Until then Resend only sends from its test sender to your own account address.
3. API Keys > Create API key with the "Sending access" permission, restricted to that domain.
4. Put it in the environment's secrets as `RESEND_API_KEY`, and set `MAIL_FROM` to an address on the verified domain (for example `Simpul <no-reply@yourdomain>`; staging uses its own `staging@` sender, spec 15.1).
5. Restart the API. Outside local it refuses to start without both values.

Never log or paste the key. If it leaks, delete it in the Resend dashboard and create a new one.
