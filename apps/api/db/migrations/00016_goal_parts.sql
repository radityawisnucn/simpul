-- +goose Up
-- ADR-0041: the plan of a goal, [{name, amountMinor}] in order. It holds no money (BR-53).
ALTER TABLE envelopes ADD COLUMN target_parts jsonb NOT NULL DEFAULT '[]';
ALTER TABLE envelopes ADD CONSTRAINT envelopes_target_parts_check
  CHECK (jsonb_typeof(target_parts) = 'array' AND (target_parts = '[]' OR target_minor IS NOT NULL));

-- +goose Down
ALTER TABLE envelopes DROP COLUMN target_parts;
