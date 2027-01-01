-- +goose Up
-- ADR-0073: a category may be part of another; reports add the parts up under the whole (BR-49).
ALTER TABLE categories ADD COLUMN parent_id uuid REFERENCES categories(id);

INSERT INTO categories (code, type, icon, sort) VALUES
  ('internet',      'EXPENSE', 'wifi',           14),
  ('travel',        'EXPENSE', 'flight',         15),
  ('technology',    'EXPENSE', 'devices',        16),
  ('personal_care', 'EXPENSE', 'spa',            17),
  ('kids',          'EXPENSE', 'child_care',     18),
  ('social_life',   'EXPENSE', 'groups',         19),
  ('pets',          'EXPENSE', 'pets',           20),
  ('installments',  'EXPENSE', 'credit_card',    21);
-- What is left over stays last.
UPDATE categories SET sort = 99 WHERE code = 'other_expense';

INSERT INTO categories (code, type, icon, sort, parent_id)
SELECT p.code || '.' || s.code, p.type, s.icon, s.sort, p.id
FROM (VALUES
  ('food_drinks', 'eating_out', 'restaurant', 1), ('food_drinks', 'coffee_snacks', 'local_cafe', 2), ('food_drinks', 'delivery', 'delivery_dining', 3),
  ('groceries', 'monthly', 'shopping_cart', 1), ('groceries', 'fresh', 'egg', 2), ('groceries', 'household', 'cleaning_services', 3),
  ('transport', 'fuel', 'local_gas_station', 1), ('transport', 'ride_hailing', 'two_wheeler', 2), ('transport', 'public', 'train', 3),
  ('transport', 'parking_toll', 'local_parking', 4), ('transport', 'service', 'build', 5),
  ('shopping', 'clothes', 'checkroom', 1), ('shopping', 'home_goods', 'chair', 2), ('shopping', 'hobby', 'palette', 3),
  ('bills_utilities', 'electricity', 'bolt', 1), ('bills_utilities', 'water', 'water_drop', 2), ('bills_utilities', 'gas', 'propane_tank', 3),
  ('housing', 'rent', 'home', 1), ('housing', 'repairs', 'handyman', 2), ('housing', 'helper', 'cleaning_services', 3),
  ('health', 'doctor', 'medical_services', 1), ('health', 'medicine', 'medication', 2), ('health', 'fitness', 'fitness_center', 3),
  ('health', 'insurance', 'health_and_safety', 4),
  ('entertainment', 'movies', 'movie', 1), ('entertainment', 'games', 'sports_esports', 2), ('entertainment', 'events', 'confirmation_number', 3),
  ('entertainment', 'books', 'menu_book', 4),
  ('education', 'tuition', 'school', 1), ('education', 'courses', 'cast_for_education', 2), ('education', 'supplies', 'edit', 3),
  ('subscriptions', 'video', 'smart_display', 1), ('subscriptions', 'music', 'music_note', 2), ('subscriptions', 'software', 'apps', 3),
  ('subscriptions', 'cloud', 'cloud', 4),
  ('family_gifts', 'parents', 'elderly', 1), ('family_gifts', 'gifts', 'card_giftcard', 2), ('family_gifts', 'donations', 'volunteer_activism', 3),
  ('fees_admin', 'bank_fees', 'account_balance', 1), ('fees_admin', 'taxes', 'receipt_long', 2), ('fees_admin', 'fines', 'gavel', 3),
  ('internet', 'home', 'router', 1), ('internet', 'mobile', 'smartphone', 2),
  ('travel', 'tickets', 'flight', 1), ('travel', 'hotels', 'hotel', 2), ('travel', 'activities', 'beach_access', 3),
  ('technology', 'gadgets', 'devices', 1), ('technology', 'accessories', 'headphones', 2),
  ('personal_care', 'haircut', 'content_cut', 1), ('personal_care', 'skincare', 'spa', 2), ('personal_care', 'laundry', 'local_laundry_service', 3),
  ('kids', 'school', 'school', 1), ('kids', 'toys', 'toys', 2), ('kids', 'baby', 'child_care', 3),
  ('social_life', 'hangouts', 'groups', 1), ('social_life', 'celebrations', 'cake', 2),
  ('pets', 'food', 'pets', 1), ('pets', 'vet', 'medical_services', 2),
  ('installments', 'paylater', 'credit_card', 1), ('installments', 'vehicle', 'directions_car', 2), ('installments', 'mortgage', 'home', 3)
) AS s (parent, code, icon, sort)
JOIN categories p ON p.code = s.parent;

-- ADR-0073: prices of the coins and the gold the app knows, one row each, for everybody.
CREATE TABLE market_prices (
  asset_class  text NOT NULL CHECK (asset_class IN ('CRYPTO','GOLD')),
  symbol       varchar(20) NOT NULL,
  usd          numeric(20,4) NOT NULL CHECK (usd > 0),
  idr          numeric(20,4) NOT NULL CHECK (idr > 0),
  source       varchar(40) NOT NULL,
  fetched_at   timestamptz NOT NULL,
  PRIMARY KEY (asset_class, symbol)
);

-- The price follows market_prices instead of what the user types (FR-WLT-06).
ALTER TABLE assets
  ADD COLUMN follows_market boolean NOT NULL DEFAULT false,
  ADD CONSTRAINT assets_market_class CHECK (NOT follows_market OR (asset_class IN ('CRYPTO','GOLD') AND symbol IS NOT NULL));
CREATE INDEX ix_assets_market ON assets (asset_class, symbol) WHERE follows_market AND NOT is_archived;

-- +goose Down
ALTER TABLE assets DROP CONSTRAINT assets_market_class, DROP COLUMN follows_market;
DROP TABLE market_prices;
-- Refuses while a journal, Budget or bill uses a part or one of the new categories, rather than dropping its category.
DELETE FROM categories WHERE parent_id IS NOT NULL;
DELETE FROM categories WHERE code IN ('internet','travel','technology','personal_care','kids','social_life','pets','installments');
UPDATE categories SET sort = 13 WHERE code = 'other_expense';
ALTER TABLE categories DROP COLUMN parent_id;
