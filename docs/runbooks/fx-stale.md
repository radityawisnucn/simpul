# Runbook: FX rate stale

The api stores the USD to IDR reference rate from Frankfurter (`https://api.frankfurter.dev/v1`, ECB rates). A rate dated more than 4 days ago is shown as stale (FR-FX-03). Reports keep working with the last stored rate.

The job runs when the api starts and daily at 00:30 WIB; after a failure it retries hourly, 6 times. Weekends and ECB holidays have no new rate, which is normal for up to 4 days.

1. Read the log. `class` is `unavailable` (provider or network), `unsupported` (provider no longer serves the pair) or `storage` (database).

   ```bash
   infra/deploy/compose.sh prod logs api | grep 'fx sync failed' | tail
   infra/deploy/compose.sh prod exec postgres psql -U simpul -d simpul -tAc \
     "SELECT max(rate_date), max(fetched_at) FROM fx_rates"
   ```

2. From the host: `curl -fsS 'https://api.frankfurter.dev/v1/latest?base=USD&symbols=IDR'`.
3. Provider answers: `infra/deploy/compose.sh prod restart api`. The job runs at once and fills the missing days.
4. Provider down: wait; nothing to do on our side. `storage`: [server unreachable](server-unreachable.md) or [database full](database-full.md).
5. `unsupported` or the provider is gone for good: the URL is fixed in the code (`internal/fx`), so it takes a code change and a release. Do not insert rates by hand.
