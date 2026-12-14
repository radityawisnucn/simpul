-- +goose Up
-- Spec 8.3 accounts table (ADR-0020 Pockets: a child row shares owner, currency and budgeted flag with its Wallet).
CREATE TABLE accounts (
  id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id           uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  parent_account_id uuid,  -- ADR-0020 / D-69: set on a Pocket, null on a Wallet; one level only
  name              varchar(40) NOT NULL CHECK (length(trim(name)) >= 1),
  type              text NOT NULL CHECK (type IN ('BANK','EWALLET','CASH')),
  institution_code  varchar(40),
  institution_name  varchar(60) NOT NULL,
  currency          char(3) NOT NULL CHECK (currency IN ('IDR','USD')),
  is_budgeted       boolean NOT NULL,
  balance_minor     bigint NOT NULL DEFAULT 0 CHECK (balance_minor >= 0),
  color             char(7) NOT NULL DEFAULT '#1F6FEB' CHECK (color ~ '^#[0-9A-Fa-f]{6}$'),
  sort_order        int NOT NULL DEFAULT 0,
  is_archived       boolean NOT NULL DEFAULT false,
  version           bigint NOT NULL DEFAULT 0,
  created_at        timestamptz NOT NULL DEFAULT now(),
  updated_at        timestamptz NOT NULL DEFAULT now(),
  CHECK (NOT is_archived OR balance_minor = 0),
  CHECK (parent_account_id IS NULL OR parent_account_id <> id),
  UNIQUE (id, user_id, currency, is_budgeted),
  -- a Pocket has the same owner, currency and budgeted flag as its Wallet; a Wallet's flag change cascades to its Pockets
  FOREIGN KEY (parent_account_id, user_id, currency, is_budgeted)
    REFERENCES accounts (id, user_id, currency, is_budgeted) ON UPDATE CASCADE
);
CREATE UNIQUE INDEX ux_accounts_user_name ON accounts (user_id, lower(institution_name), lower(name)) WHERE NOT is_archived AND parent_account_id IS NULL;
CREATE UNIQUE INDEX ux_accounts_pocket_name ON accounts (parent_account_id, lower(name)) WHERE NOT is_archived AND parent_account_id IS NOT NULL;
CREATE INDEX ix_accounts_user ON accounts (user_id, sort_order) WHERE NOT is_archived;
CREATE INDEX ix_accounts_parent ON accounts (parent_account_id) WHERE parent_account_id IS NOT NULL;

-- +goose Down
DROP TABLE accounts;
