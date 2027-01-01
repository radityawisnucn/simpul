-- A NULL avg_buy_price or interest_rate_pct reads back as '' (sqlc cannot type a nullable cast).
-- Decimals travel as text so no float and no pgtype.Numeric reaches the Go code. Every query filters by user_id.

-- name: CountActiveAssets :one
SELECT count(*) FROM assets WHERE user_id = $1 AND NOT is_archived;

-- clock_timestamp(): rows made in one transaction (onboarding) keep their order.
-- name: InsertAsset :one
INSERT INTO assets (user_id, asset_class, name, symbol, quantity, avg_buy_price, current_price, quote_currency,
                    maturity_date, interest_rate_pct, note, follows_market, created_at)
VALUES (@user_id, @asset_class, @name, @symbol, sqlc.arg(quantity)::text::numeric, sqlc.narg(avg_buy_price)::text::numeric,
        sqlc.arg(current_price)::text::numeric, @quote_currency, @maturity_date, sqlc.narg(interest_rate_pct)::text::numeric, @note, @follows_market, clock_timestamp())
RETURNING id, user_id, asset_class, name, symbol, quantity::text AS quantity, COALESCE(avg_buy_price::text, '')::text AS avg_buy_price,
          current_price::text AS current_price, quote_currency, maturity_date, COALESCE(interest_rate_pct::text, '')::text AS interest_rate_pct,
          note, price_updated_at, is_archived, version, created_at, updated_at, follows_market;

-- Active assets first by class, then oldest first; the class filter is optional.
-- name: ListAssets :many
SELECT id, user_id, asset_class, name, symbol, quantity::text AS quantity, COALESCE(avg_buy_price::text, '')::text AS avg_buy_price,
       current_price::text AS current_price, quote_currency, maturity_date, COALESCE(interest_rate_pct::text, '')::text AS interest_rate_pct,
       note, price_updated_at, is_archived, version, created_at, updated_at, follows_market
FROM assets
WHERE user_id = @user_id AND (@include_archived::boolean OR NOT is_archived)
  AND (sqlc.narg(asset_class)::text IS NULL OR asset_class = sqlc.narg(asset_class)::text)
ORDER BY is_archived, asset_class, created_at, id;

-- name: LockAsset :one
SELECT id, user_id, asset_class, name, symbol, quantity::text AS quantity, COALESCE(avg_buy_price::text, '')::text AS avg_buy_price,
       current_price::text AS current_price, quote_currency, maturity_date, COALESCE(interest_rate_pct::text, '')::text AS interest_rate_pct,
       note, price_updated_at, is_archived, version, created_at, updated_at, follows_market
FROM assets WHERE id = @id AND user_id = @user_id FOR UPDATE;

-- The service merges the patch over the locked row and writes every editable column.
-- name: UpdateAsset :one
UPDATE assets SET name = @name, symbol = @symbol, quantity = sqlc.arg(quantity)::text::numeric,
  avg_buy_price = sqlc.narg(avg_buy_price)::text::numeric, current_price = sqlc.arg(current_price)::text::numeric,
  maturity_date = @maturity_date, interest_rate_pct = sqlc.narg(interest_rate_pct)::text::numeric, note = @note,
  price_updated_at = @price_updated_at, version = version + 1, updated_at = now()
WHERE id = @id AND user_id = @user_id AND version = @version AND NOT is_archived
RETURNING id, user_id, asset_class, name, symbol, quantity::text AS quantity, COALESCE(avg_buy_price::text, '')::text AS avg_buy_price,
          current_price::text AS current_price, quote_currency, maturity_date, COALESCE(interest_rate_pct::text, '')::text AS interest_rate_pct,
          note, price_updated_at, is_archived, version, created_at, updated_at, follows_market;

-- name: ArchiveAsset :exec
UPDATE assets SET is_archived = true, version = version + 1, updated_at = now() WHERE id = @id AND user_id = @user_id;

-- name: GetAssetLabel :one
SELECT name, symbol FROM assets WHERE id = $1 AND user_id = $2;

-- Before UpdateAsset in the same transaction, which checks the version.
-- name: SetAssetFollowsMarket :exec
UPDATE assets SET follows_market = @follows_market, symbol = @symbol WHERE id = @id AND user_id = @user_id;
