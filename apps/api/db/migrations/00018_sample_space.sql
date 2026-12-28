-- +goose Up
-- ADR-0061: one Space of a login may hold sample data, and a demo user has Spaces, which are demos too so that the
-- demo limits, the expiry check and the purge apply to them.
ALTER TABLE users
  ADD COLUMN is_sample boolean NOT NULL DEFAULT false,
  ADD CONSTRAINT users_sample_is_space CHECK (NOT is_sample OR owner_user_id IS NOT NULL),
  DROP CONSTRAINT users_space_no_login,
  ADD CONSTRAINT users_space_no_login CHECK (owner_user_id IS NULL
    OR (email IS NULL AND password_hash IS NULL AND google_sub IS NULL AND role = 'USER'));
CREATE UNIQUE INDEX uq_users_sample ON users (owner_user_id) WHERE is_sample;

-- +goose Down
-- Refuses while a demo has Spaces, like 00014. A sample Space stays, as an ordinary one.
DROP INDEX uq_users_sample;
ALTER TABLE users
  DROP CONSTRAINT users_space_no_login,
  ADD CONSTRAINT users_space_no_login CHECK (owner_user_id IS NULL
    OR (email IS NULL AND password_hash IS NULL AND google_sub IS NULL AND role = 'USER' AND NOT is_demo)),
  DROP CONSTRAINT users_sample_is_space,
  DROP COLUMN is_sample;
