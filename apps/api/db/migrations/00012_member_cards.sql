-- +goose Up
-- Spec 8.3: member cards. The number is AES-256-GCM sealed by internal/card; only the last four stay readable.
CREATE TABLE member_cards (
  id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id           uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name              varchar(60) NOT NULL,
  card_number_enc   bytea NOT NULL,
  card_number_last4 varchar(4) NOT NULL,
  code_format       text NOT NULL DEFAULT 'QR' CHECK (code_format IN ('QR','CODE128','EAN13','CODE39')),
  color             char(7) NOT NULL DEFAULT '#14160F' CHECK (color ~ '^#[0-9A-Fa-f]{6}$'),
  note              varchar(140),
  is_favorite       boolean NOT NULL DEFAULT false,
  sort_order        int NOT NULL DEFAULT 0,
  deleted_at        timestamptz,
  created_at        timestamptz NOT NULL DEFAULT now(),
  updated_at        timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_cards_user_order ON member_cards (user_id, is_favorite DESC, sort_order) WHERE deleted_at IS NULL;

-- +goose Down
DROP TABLE member_cards;
