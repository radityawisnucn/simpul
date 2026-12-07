-- +goose Up
CREATE TABLE password_reset_otps (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  code_hash   char(64) NOT NULL,
  attempts    smallint NOT NULL DEFAULT 0,
  expires_at  timestamptz NOT NULL,
  used_at     timestamptz,
  created_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_otp_user ON password_reset_otps (user_id, created_at DESC);

CREATE TABLE audit_log (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id     uuid REFERENCES users(id) ON DELETE CASCADE,
  action      varchar(60) NOT NULL,
  entity      varchar(40),
  entity_id   uuid,
  meta        jsonb,
  request_id  varchar(64),
  created_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_audit_user_time ON audit_log (user_id, created_at DESC);

-- +goose Down
DROP TABLE audit_log;
DROP TABLE password_reset_otps;
