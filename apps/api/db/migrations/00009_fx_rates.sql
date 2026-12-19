-- +goose Up
-- Spec 8.3: global reference rates, one row per (pair, rate date). USD to IDR is the only pair stored (D-18).
CREATE TABLE fx_rates (
  base_currency   char(3) NOT NULL,
  quote_currency  char(3) NOT NULL,
  rate_date       date NOT NULL,
  rate            numeric(20,10) NOT NULL CHECK (rate > 0),
  source          varchar(40) NOT NULL,
  fetched_at      timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (base_currency, quote_currency, rate_date)
);

-- +goose Down
DROP TABLE fx_rates;
