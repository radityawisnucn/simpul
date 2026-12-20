-- +goose Up
-- Spec 8.3: holdings (stocks, crypto, funds, gold, deposits) and debts, valued by hand-entered prices (FR-WLT-06).
-- Stocks are stored in shares (1 lot = 100 shares); lots exist only as a UI hint, so there is no lot column.
CREATE TABLE assets (
  id                 uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id            uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  asset_class        text NOT NULL CHECK (asset_class IN ('STOCK','CRYPTO','MUTUAL_FUND','GOLD','DEPOSIT','DEBT')),
  name               varchar(60) NOT NULL,
  symbol             varchar(20),
  quantity           numeric(24,8) NOT NULL CHECK (quantity > 0),
  avg_buy_price      numeric(20,4) CHECK (avg_buy_price >= 0),
  current_price      numeric(20,4) NOT NULL CHECK (current_price >= 0),
  quote_currency     char(3) NOT NULL CHECK (quote_currency IN ('IDR','USD')),
  maturity_date      date,
  interest_rate_pct  numeric(6,3),
  note               varchar(140),
  price_updated_at   timestamptz NOT NULL DEFAULT now(),
  is_archived        boolean NOT NULL DEFAULT false,
  version            bigint NOT NULL DEFAULT 0,
  created_at         timestamptz NOT NULL DEFAULT now(),
  updated_at         timestamptz NOT NULL DEFAULT now(),
  CHECK (asset_class NOT IN ('DEPOSIT','DEBT') OR quantity = 1),
  CHECK (asset_class = 'DEPOSIT' OR (maturity_date IS NULL AND interest_rate_pct IS NULL) OR asset_class = 'DEBT')
);
CREATE INDEX ix_assets_user ON assets (user_id, asset_class) WHERE NOT is_archived;

-- +goose Down
DROP TABLE assets;
