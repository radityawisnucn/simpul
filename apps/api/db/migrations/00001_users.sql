-- +goose Up
-- Spec 8.3 users table, complete so later tickets never alter it (D-52).
CREATE EXTENSION IF NOT EXISTS citext;

CREATE TABLE users (
  id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email             citext UNIQUE,
  password_hash     text,
  google_sub        text UNIQUE,
  display_name      varchar(60) NOT NULL,
  role              text NOT NULL DEFAULT 'USER' CHECK (role IN ('USER','DEMO','ADMIN')),
  locale            text NOT NULL DEFAULT 'id' CHECK (locale IN ('id','en')),
  base_currency     char(3) NOT NULL DEFAULT 'IDR' CHECK (base_currency IN ('IDR','USD')),
  timezone          text NOT NULL DEFAULT 'Asia/Jakarta',
  income_frequency  text CHECK (income_frequency IN ('DAILY','WEEKLY','BIWEEKLY','MONTHLY')),
  income_anchor     date,
  ratio_needs       smallint NOT NULL DEFAULT 50,
  ratio_wants       smallint NOT NULL DEFAULT 30,
  ratio_savings     smallint NOT NULL DEFAULT 20,
  show_ratio_card   boolean NOT NULL DEFAULT true,
  is_onboarded      boolean NOT NULL DEFAULT false,
  is_demo           boolean NOT NULL DEFAULT false,
  demo_expires_at   timestamptz,
  created_at        timestamptz NOT NULL DEFAULT now(),
  updated_at        timestamptz NOT NULL DEFAULT now(),
  CHECK (is_demo OR email IS NOT NULL),
  CHECK (is_demo OR password_hash IS NOT NULL OR google_sub IS NOT NULL),
  CHECK ((is_demo AND demo_expires_at IS NOT NULL) OR (NOT is_demo AND demo_expires_at IS NULL)),
  CHECK (ratio_needs + ratio_wants + ratio_savings = 100),
  CHECK (ratio_needs % 5 = 0 AND ratio_wants % 5 = 0 AND ratio_savings % 5 = 0),
  CHECK (NOT is_onboarded OR income_frequency IS NOT NULL),
  CHECK (income_frequency IS NULL OR income_frequency = 'DAILY' OR income_anchor IS NOT NULL)
);
CREATE INDEX ix_users_demo_expiry ON users (demo_expires_at) WHERE is_demo;

-- +goose Down
DROP TABLE users;
