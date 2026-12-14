-- +goose Up
-- Spec 8.3: envelopes (Budget in the UI) and the cells (account, envelope).
-- default_category_id is added by the migration that creates categories.
CREATE TABLE envelopes (
  id                   uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id              uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name                 varchar(40) NOT NULL CHECK (length(trim(name)) >= 1),
  is_system            boolean NOT NULL DEFAULT false,
  kind                 text CHECK (kind IN ('NEEDS','WANTS','SAVINGS')),
  icon                 varchar(40) NOT NULL DEFAULT 'wallet',
  color                char(7) NOT NULL DEFAULT '#34C759' CHECK (color ~ '^#[0-9A-Fa-f]{6}$'),
  budget_period        text NOT NULL DEFAULT 'NONE' CHECK (budget_period IN ('NONE','DAILY','WEEKLY','MONTHLY')),
  budget_limit_minor   bigint CHECK (budget_limit_minor > 0),
  target_minor         bigint CHECK (target_minor > 0),
  target_date          date,
  sort_order           int NOT NULL DEFAULT 0,
  is_archived          boolean NOT NULL DEFAULT false,
  version              bigint NOT NULL DEFAULT 0,
  created_at           timestamptz NOT NULL DEFAULT now(),
  updated_at           timestamptz NOT NULL DEFAULT now(),
  CHECK (is_system = (kind IS NULL)),
  CHECK ((budget_period = 'NONE') = (budget_limit_minor IS NULL)),
  CHECK (NOT is_system OR (budget_period = 'NONE' AND target_minor IS NULL AND NOT is_archived)),
  CHECK (target_minor IS NULL OR kind = 'SAVINGS'),
  CHECK (target_date IS NULL OR target_minor IS NOT NULL)
);
CREATE UNIQUE INDEX ux_envelopes_user_name ON envelopes (user_id, lower(name)) WHERE NOT is_archived;
CREATE UNIQUE INDEX ux_envelopes_one_system ON envelopes (user_id) WHERE is_system;

-- Written by internal/ledger only (TKT-10), under the account's row lock (BR-02).
CREATE TABLE account_envelope_balances (
  account_id     uuid NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  envelope_id    uuid NOT NULL REFERENCES envelopes(id) ON DELETE CASCADE,
  user_id        uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  balance_minor  bigint NOT NULL DEFAULT 0,
  updated_at     timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (account_id, envelope_id)
);
CREATE INDEX ix_cells_envelope ON account_envelope_balances (envelope_id);

-- FR-ENV-01: in the database so that no way of creating a user can skip it.
-- +goose StatementBegin
CREATE FUNCTION create_free_funds() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO envelopes (user_id, name, is_system) VALUES (NEW.id, 'Dana Bebas', true);
  RETURN NULL;
END $$;
-- +goose StatementEnd
CREATE TRIGGER users_free_funds AFTER INSERT ON users
  FOR EACH ROW EXECUTE FUNCTION create_free_funds();

INSERT INTO envelopes (user_id, name, is_system) SELECT id, 'Dana Bebas', true FROM users;

-- +goose Down
DROP TRIGGER users_free_funds ON users;
DROP FUNCTION create_free_funds();
DROP TABLE account_envelope_balances;
DROP TABLE envelopes;
