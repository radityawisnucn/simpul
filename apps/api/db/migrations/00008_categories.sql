-- +goose Up
-- TKT-15: system categories (spec 8.3), the Budget default category and journal_entries.category_id (BR-09, BR-10).
CREATE TABLE categories (
  id    uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code  varchar(40) NOT NULL UNIQUE,
  type  text NOT NULL CHECK (type IN ('INCOME','EXPENSE')),
  icon  varchar(40) NOT NULL,
  sort  smallint NOT NULL DEFAULT 0
);

INSERT INTO categories (code, type, icon, sort) VALUES
  ('food_drinks',   'EXPENSE', 'restaurant',      1),
  ('groceries',     'EXPENSE', 'shopping_basket', 2),
  ('transport',     'EXPENSE', 'directions_car',  3),
  ('shopping',      'EXPENSE', 'shopping_bag',    4),
  ('bills_utilities', 'EXPENSE', 'receipt_long',  5),
  ('housing',       'EXPENSE', 'home',            6),
  ('health',        'EXPENSE', 'favorite',        7),
  ('entertainment', 'EXPENSE', 'movie',           8),
  ('education',     'EXPENSE', 'school',          9),
  ('subscriptions', 'EXPENSE', 'subscriptions',  10),
  ('family_gifts',  'EXPENSE', 'card_giftcard',  11),
  ('fees_admin',    'EXPENSE', 'account_balance', 12),
  ('other_expense', 'EXPENSE', 'more_horiz',     13),
  ('salary',        'INCOME',  'payments',        1),
  ('freelance',     'INCOME',  'work',            2),
  ('bonus',         'INCOME',  'star',            3),
  ('gift_income',   'INCOME',  'redeem',          4),
  ('interest',      'INCOME',  'savings',         5),
  ('refund',        'INCOME',  'undo',            6),
  ('other_income',  'INCOME',  'more_horiz',      7);

-- The service checks that a default category is of type EXPENSE; the schema cannot (BR-10).
ALTER TABLE envelopes ADD COLUMN default_category_id uuid REFERENCES categories(id);

ALTER TABLE journal_entries
  ADD COLUMN category_id uuid REFERENCES categories(id),
  ADD CONSTRAINT journal_entries_category_type CHECK (category_id IS NULL OR type IN ('INCOME','EXPENSE','REVERSAL'));

-- BR-09: an UPDATE may change note, category_id and a first reversed_at; the rest of the row stays immutable.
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

-- +goose Down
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
ALTER TABLE journal_entries DROP CONSTRAINT journal_entries_category_type, DROP COLUMN category_id;
ALTER TABLE envelopes DROP COLUMN default_category_id;
DROP TABLE categories;
