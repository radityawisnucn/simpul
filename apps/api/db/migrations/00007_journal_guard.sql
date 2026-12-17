-- +goose Up
-- Spec 8.3, INV-6: an UPDATE may change only note and a first reversed_at. The whole row is compared,
-- so a column added later stays immutable until a migration exempts it here (category_id, for one).
-- +goose StatementBegin
CREATE OR REPLACE FUNCTION journal_guard() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    IF current_setting('simpul.allow_purge', true) = 'on' THEN RETURN OLD; END IF;
    RAISE EXCEPTION 'journal_entries are append-only';
  END IF;
  IF to_jsonb(NEW) - '{note,reversed_at}'::text[] <> to_jsonb(OLD) - '{note,reversed_at}'::text[]
     OR (OLD.reversed_at IS NOT NULL AND NEW.reversed_at IS DISTINCT FROM OLD.reversed_at) THEN
    RAISE EXCEPTION 'journal fields are immutable except note and a first reversed_at';
  END IF;
  RETURN NEW;
END $$;
-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin
CREATE OR REPLACE FUNCTION journal_guard() RETURNS trigger LANGUAGE plpgsql AS $$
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
