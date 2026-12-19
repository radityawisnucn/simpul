-- +goose Up
-- TKT-16: recurring items (spec 8.3) and the journal link to the item that produced it.
CREATE TABLE recurring_items (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  kind            text NOT NULL CHECK (kind IN ('EXPENSE','INCOME')),
  name            varchar(60) NOT NULL,
  amount_minor    bigint NOT NULL CHECK (amount_minor > 0),
  currency        char(3) NOT NULL,
  account_id      uuid NOT NULL REFERENCES accounts(id),
  envelope_id     uuid REFERENCES envelopes(id),
  category_id     uuid REFERENCES categories(id),
  cycle           text NOT NULL CHECK (cycle IN ('WEEKLY','BIWEEKLY','MONTHLY','QUARTERLY','YEARLY')),
  anchor_date     date NOT NULL,
  next_due_date   date NOT NULL,
  is_active       boolean NOT NULL DEFAULT true,
  note            varchar(140),
  last_settled_at timestamptz,
  created_at      timestamptz NOT NULL DEFAULT now(),
  updated_at      timestamptz NOT NULL DEFAULT now(),
  CHECK (kind = 'EXPENSE' OR envelope_id IS NULL)
);
CREATE INDEX ix_recurring_due ON recurring_items (user_id, next_due_date) WHERE is_active;

ALTER TABLE journal_entries
  ADD COLUMN recurring_item_id uuid REFERENCES recurring_items(id) ON DELETE SET NULL;
-- ON DELETE SET NULL looks journals up by this column; without the index every item delete scans the table.
CREATE INDEX ix_journal_recurring_item ON journal_entries (recurring_item_id) WHERE recurring_item_id IS NOT NULL;

-- ON DELETE SET NULL is an UPDATE of journal_entries, so the guard must let recurring_item_id change, and
-- only to null: a journal is never linked to an item after it was written.
-- +goose StatementBegin
CREATE OR REPLACE FUNCTION journal_guard() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    IF current_setting('simpul.allow_purge', true) = 'on' THEN RETURN OLD; END IF;
    RAISE EXCEPTION 'journal_entries are append-only';
  END IF;
  IF to_jsonb(NEW) - '{note,reversed_at,category_id,recurring_item_id}'::text[]
       <> to_jsonb(OLD) - '{note,reversed_at,category_id,recurring_item_id}'::text[]
     OR (OLD.reversed_at IS NOT NULL AND NEW.reversed_at IS DISTINCT FROM OLD.reversed_at)
     OR (NEW.recurring_item_id IS NOT NULL AND NEW.recurring_item_id IS DISTINCT FROM OLD.recurring_item_id) THEN
    RAISE EXCEPTION 'journal fields are immutable except note, category_id and a first reversed_at';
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
  IF to_jsonb(NEW) - '{note,reversed_at,category_id}'::text[] <> to_jsonb(OLD) - '{note,reversed_at,category_id}'::text[]
     OR (OLD.reversed_at IS NOT NULL AND NEW.reversed_at IS DISTINCT FROM OLD.reversed_at) THEN
    RAISE EXCEPTION 'journal fields are immutable except note, category_id and a first reversed_at';
  END IF;
  RETURN NEW;
END $$;
-- +goose StatementEnd
DROP INDEX ix_journal_recurring_item;
ALTER TABLE journal_entries DROP COLUMN recurring_item_id;
DROP TABLE recurring_items;
