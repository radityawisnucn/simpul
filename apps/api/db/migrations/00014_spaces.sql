-- +goose Up
-- ADR-0030: a Space is a users row owned by the row that holds the login. Every table already keys on user_id, so
-- each Space has its own Wallets, Budgets and ledger with no other schema change. Deleting the owner deletes them.
ALTER TABLE users
  ADD COLUMN owner_user_id uuid REFERENCES users(id) ON DELETE CASCADE,
  ADD COLUMN space_name varchar(40),
  ADD CONSTRAINT users_space_named CHECK ((owner_user_id IS NULL) = (space_name IS NULL)),
  -- A Space has no login of its own, and is never a demo or an operator.
  ADD CONSTRAINT users_space_no_login CHECK (owner_user_id IS NULL
    OR (email IS NULL AND password_hash IS NULL AND google_sub IS NULL AND role = 'USER' AND NOT is_demo)),
  DROP CONSTRAINT users_check,
  DROP CONSTRAINT users_check1,
  ADD CONSTRAINT users_email_required CHECK (is_demo OR owner_user_id IS NOT NULL OR email IS NOT NULL),
  ADD CONSTRAINT users_login_required
    CHECK (is_demo OR owner_user_id IS NOT NULL OR password_hash IS NOT NULL OR google_sub IS NOT NULL);
CREATE INDEX ix_users_owner ON users (owner_user_id) WHERE owner_user_id IS NOT NULL;

-- +goose Down
-- Refuses while Spaces exist (the old CHECKs reject their rows) rather than deleting anyone's money.
ALTER TABLE users
  DROP CONSTRAINT users_email_required,
  DROP CONSTRAINT users_login_required,
  ADD CONSTRAINT users_check CHECK (is_demo OR email IS NOT NULL),
  ADD CONSTRAINT users_check1 CHECK (is_demo OR password_hash IS NOT NULL OR google_sub IS NOT NULL),
  DROP COLUMN owner_user_id,
  DROP COLUMN space_name;
