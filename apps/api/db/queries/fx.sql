-- fx_rates is global (no user_id). Rates travel as text so no float and no pgtype.Numeric reaches the Go code.

-- A re-run for the same rate date keeps the last rate (FR-FX-01).
-- name: UpsertFxRate :exec
INSERT INTO fx_rates (base_currency, quote_currency, rate_date, rate, source)
VALUES (@base_currency, @quote_currency, @rate_date, sqlc.arg(rate)::text::numeric, @source)
ON CONFLICT (base_currency, quote_currency, rate_date)
DO UPDATE SET rate = EXCLUDED.rate, source = EXCLUDED.source, fetched_at = now();

-- name: LatestFxRate :one
SELECT rate_date, rate::text AS rate, source, fetched_at FROM fx_rates
WHERE base_currency = @base_currency AND quote_currency = @quote_currency
ORDER BY rate_date DESC LIMIT 1;

-- The latest rate on or before a date (BR-35).
-- name: FxRateOnOrBefore :one
SELECT rate_date, rate::text AS rate, source, fetched_at FROM fx_rates
WHERE base_currency = @base_currency AND quote_currency = @quote_currency AND rate_date <= @on_or_before
ORDER BY rate_date DESC LIMIT 1;

-- name: OldestFxRate :one
SELECT rate_date, rate::text AS rate, source, fetched_at FROM fx_rates
WHERE base_currency = @base_currency AND quote_currency = @quote_currency
ORDER BY rate_date LIMIT 1;

-- Every stored rate, oldest first: one read answers the per-journal lookups of a report (BR-35).
-- name: ListFxRates :many
SELECT rate_date, rate::text AS rate FROM fx_rates
WHERE base_currency = @base_currency AND quote_currency = @quote_currency
ORDER BY rate_date;
