-- +goose Up
-- ADR-0029: the card art the user picked for a Wallet; null shows the default of its institution. The value is
-- only a name: the art ships with the app, and a name the app does not know falls back to the default.
ALTER TABLE accounts ADD COLUMN card_design varchar(60) CHECK (card_design ~ '^[a-z0-9]+(-[a-z0-9]+)*$');

-- +goose Down
ALTER TABLE accounts DROP COLUMN card_design;
