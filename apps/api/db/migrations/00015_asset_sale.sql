-- +goose Up
-- ADR-0040: money received for an asset is a journal of its own type, neither income nor a correction.
ALTER TABLE journal_entries DROP CONSTRAINT journal_entries_type_check;
ALTER TABLE journal_entries ADD CONSTRAINT journal_entries_type_check CHECK (type IN
  ('INCOME','EXPENSE','ENVELOPE_TRANSFER','ALLOCATION','ACCOUNT_TRANSFER','FX_TRANSFER','ADJUSTMENT','OPENING_BALANCE','REVERSAL','ASSET_SALE'));

-- +goose Down
-- NOT VALID: journals are append-only, so sales made meanwhile stay; new ones are refused.
ALTER TABLE journal_entries DROP CONSTRAINT journal_entries_type_check;
ALTER TABLE journal_entries ADD CONSTRAINT journal_entries_type_check CHECK (type IN
  ('INCOME','EXPENSE','ENVELOPE_TRANSFER','ALLOCATION','ACCOUNT_TRANSFER','FX_TRANSFER','ADJUSTMENT','OPENING_BALANCE','REVERSAL')) NOT VALID;
