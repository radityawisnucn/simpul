-- +goose Up
-- ADR-0045: what a member card is for, to group by.
ALTER TABLE member_cards ADD COLUMN category text NOT NULL DEFAULT 'OTHER'
  CHECK (category IN ('SHOPPING','FOOD','SPORT','FUN','TRAVEL','OTHER'));

-- +goose Down
ALTER TABLE member_cards DROP COLUMN category;
