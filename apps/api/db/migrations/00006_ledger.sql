-- +goose Up
-- Spec 8.3: the append-only journal, its postings and the idempotency keys (ADR-0004, ADR-0007).
-- category_id and recurring_item_id are added by the migrations that create their tables.
CREATE TABLE journal_entries (
  id                 uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id            uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  type               text NOT NULL CHECK (type IN ('INCOME','EXPENSE','ENVELOPE_TRANSFER','ALLOCATION','ACCOUNT_TRANSFER','FX_TRANSFER','ADJUSTMENT','OPENING_BALANCE','REVERSAL')),
  occurred_at        timestamptz NOT NULL,
  note               varchar(140),
  source             text NOT NULL DEFAULT 'MANUAL' CHECK (source IN ('MANUAL','SYSTEM','AI_TEXT','AI_RECEIPT')),
  fx_rate            numeric(20,10) CHECK (fx_rate > 0),
  reversal_of        uuid UNIQUE REFERENCES journal_entries(id),
  amends_id          uuid UNIQUE REFERENCES journal_entries(id),
  reversed_at        timestamptz,
  created_at         timestamptz NOT NULL DEFAULT now(),
  CHECK ((type = 'REVERSAL') = (reversal_of IS NOT NULL)),
  CHECK ((type = 'FX_TRANSFER') = (fx_rate IS NOT NULL)),
  CHECK (type <> 'REVERSAL' OR reversed_at IS NULL)
);
CREATE INDEX ix_journal_user_time ON journal_entries (user_id, occurred_at DESC, id DESC);
CREATE INDEX ix_journal_user_type ON journal_entries (user_id, type, occurred_at DESC);

CREATE TABLE postings (
  id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  journal_id    uuid NOT NULL REFERENCES journal_entries(id) ON DELETE CASCADE,
  user_id       uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  account_id    uuid NOT NULL REFERENCES accounts(id),
  envelope_id   uuid REFERENCES envelopes(id),
  amount_minor  bigint NOT NULL CHECK (amount_minor <> 0),
  currency      char(3) NOT NULL,
  occurred_at   timestamptz NOT NULL
);
CREATE INDEX ix_postings_account_time ON postings (account_id, occurred_at, id);
CREATE INDEX ix_postings_envelope_time ON postings (envelope_id, occurred_at) WHERE envelope_id IS NOT NULL;
CREATE INDEX ix_postings_journal ON postings (journal_id);

-- Append-only guards (INV-6). Deletion is allowed only in a purge transaction that ran
-- SELECT set_config('simpul.allow_purge', 'on', true) (user deletion, demo purge), so ON DELETE CASCADE still works.
-- +goose StatementBegin
CREATE FUNCTION journal_guard() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    IF current_setting('simpul.allow_purge', true) = 'on' THEN RETURN OLD; END IF;
    RAISE EXCEPTION 'journal_entries are append-only';
  END IF;
  IF NEW.user_id <> OLD.user_id OR NEW.type <> OLD.type OR NEW.occurred_at <> OLD.occurred_at
     OR NEW.fx_rate IS DISTINCT FROM OLD.fx_rate OR NEW.reversal_of IS DISTINCT FROM OLD.reversal_of
     OR NEW.amends_id IS DISTINCT FROM OLD.amends_id OR NEW.source <> OLD.source
     OR (OLD.reversed_at IS NOT NULL AND NEW.reversed_at IS DISTINCT FROM OLD.reversed_at) THEN
    RAISE EXCEPTION 'journal fields are immutable except note, category_id and a first reversed_at';
  END IF;
  RETURN NEW;
END $$;
-- +goose StatementEnd
CREATE TRIGGER trg_journal_guard BEFORE UPDATE OR DELETE ON journal_entries
  FOR EACH ROW EXECUTE FUNCTION journal_guard();

-- +goose StatementBegin
CREATE FUNCTION posting_guard() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP = 'DELETE' AND current_setting('simpul.allow_purge', true) = 'on' THEN RETURN OLD; END IF;
  RAISE EXCEPTION 'postings are immutable';
END $$;
-- +goose StatementEnd
CREATE TRIGGER trg_posting_guard BEFORE UPDATE OR DELETE ON postings
  FOR EACH ROW EXECUTE FUNCTION posting_guard();

CREATE TABLE idempotency_keys (
  user_id          uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  key              uuid NOT NULL,
  request_hash     char(64) NOT NULL,
  response_status  int NOT NULL,
  response_body    jsonb NOT NULL,
  created_at       timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, key)
);
CREATE INDEX ix_idem_created ON idempotency_keys (created_at);

-- +goose Down
DROP TABLE idempotency_keys;
DROP TABLE postings;
DROP TABLE journal_entries;
DROP FUNCTION posting_guard();
DROP FUNCTION journal_guard();
