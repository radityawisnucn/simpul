-- Prices are global: no query here but the last touches a user's rows.
-- name: GetMarketPrice :one
SELECT asset_class, symbol, usd::text AS usd, idr::text AS idr, source, fetched_at FROM market_prices
WHERE asset_class = @asset_class AND symbol = @symbol;

-- name: UpsertMarketPrice :exec
INSERT INTO market_prices (asset_class, symbol, usd, idr, source, fetched_at)
VALUES (@asset_class, @symbol, sqlc.arg(usd)::text::numeric, sqlc.arg(idr)::text::numeric, @source, @fetched_at)
ON CONFLICT (asset_class, symbol) DO UPDATE SET usd = EXCLUDED.usd, idr = EXCLUDED.idr, source = EXCLUDED.source, fetched_at = EXCLUDED.fetched_at;

-- name: CountMarketFollowers :one
SELECT count(*) FROM assets WHERE follows_market AND NOT is_archived;

-- A deliberate cross-user write, like the purge jobs: every asset that follows a price takes the newest one. The version
-- stays, so a form that is open does not conflict. A price that would push the value past the ledger's ceiling is left out.
-- name: ApplyMarketPrices :execrows
UPDATE assets a SET current_price = CASE a.quote_currency WHEN 'USD' THEN m.usd ELSE m.idr END, price_updated_at = m.fetched_at, updated_at = now()
FROM market_prices m
WHERE a.follows_market AND NOT a.is_archived AND m.asset_class = a.asset_class AND m.symbol = a.symbol AND m.fetched_at > a.price_updated_at
  AND a.quantity * (CASE a.quote_currency WHEN 'USD' THEN m.usd * 100 ELSE m.idr END) <= 999999999999;
