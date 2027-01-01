<!-- Source of truth. Part of Simpul Spec Pack v1.1. Edit here, not in the archived single-file pack. -->

## 8. Data Schema

### 8.1 Entity relationship diagram

```mermaid
erDiagram
  users ||--o{ refresh_tokens : has
  users ||--o{ password_reset_otps : has
  users ||--o{ accounts : owns
  users ||--o{ envelopes : owns
  accounts ||--o{ account_envelope_balances : splits
  envelopes ||--o{ account_envelope_balances : holds
  users ||--o{ journal_entries : records
  journal_entries ||--|{ postings : contains
  accounts ||--o{ postings : hit
  envelopes ||--o{ postings : hit
  categories ||--o{ journal_entries : labels
  users ||--o{ recurring_items : schedules
  users ||--o{ assets : holds
  users ||--o{ member_cards : stores
  users ||--o{ idempotency_keys : uses
  users ||--o{ audit_log : produces
```

`fx_rates`, `market_prices` and `categories` are global (no user_id).

### 8.2 Conventions

UUID primary keys (`gen_random_uuid()`), except `postings` and `audit_log` (bigint identity). `timestamptz` in UTC. Money columns end in `_minor` and are `bigint`. Decimals are `numeric(p,s)`. Every user-owned table has `user_id` with `ON DELETE CASCADE`, and every query filters by it. Names in snake_case; API in camelCase.

### 8.3 DDL (goose migrations in `apps/api/db/migrations/`: 00001_users, 00002_refresh_tokens, 00003_password_reset_and_audit, 00004_accounts (TKT-08), 00005_envelopes (TKT-09: `envelopes` without `default_category_id` until categories exist, `account_envelope_balances`, and the trigger `users_free_funds` that gives every new user Free Funds), 00006_ledger (TKT-10: `journal_entries` without `category_id` and `recurring_item_id` until their tables exist, `postings`, `idempotency_keys`, the append-only guards), 00007_journal_guard (TKT-12: `journal_guard` lets an UPDATE change only `note` and a first `reversed_at`), 00008_categories (TKT-15: `categories` seeded with the 13 EXPENSE and 7 INCOME codes below, `envelopes.default_category_id`, `journal_entries.category_id` with the type CHECK, and `journal_guard` also lets `category_id` change, BR-09), 00009_fx_rates (TKT-19), 00010_assets (TKT-20: `assets` exactly as below; stocks are stored in shares and there is no lot column), 00011_recurring_items (TKT-16: `recurring_items`, `journal_entries.recurring_item_id`, and `journal_guard` also lets `recurring_item_id` change, to null only, because `ON DELETE SET NULL` is an UPDATE); later tables arrive in later migrations)

```sql
CREATE EXTENSION IF NOT EXISTS citext;

CREATE TABLE users (
  id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email             citext UNIQUE,
  password_hash     text,
  google_sub        text UNIQUE,
  display_name      varchar(60) NOT NULL,
  role              text NOT NULL DEFAULT 'USER' CHECK (role IN ('USER','DEMO','ADMIN')),
  locale            text NOT NULL DEFAULT 'id' CHECK (locale IN ('id','en')),
  base_currency     char(3) NOT NULL DEFAULT 'IDR' CHECK (base_currency IN ('IDR','USD')),
  timezone          text NOT NULL DEFAULT 'Asia/Jakarta',
  income_frequency  text CHECK (income_frequency IN ('DAILY','WEEKLY','BIWEEKLY','MONTHLY')),
  income_anchor     date,
  ratio_needs       smallint NOT NULL DEFAULT 50,
  ratio_wants       smallint NOT NULL DEFAULT 30,
  ratio_savings     smallint NOT NULL DEFAULT 20,
  show_ratio_card   boolean NOT NULL DEFAULT true,
  is_onboarded      boolean NOT NULL DEFAULT false,
  is_demo           boolean NOT NULL DEFAULT false,
  demo_expires_at   timestamptz,
  created_at        timestamptz NOT NULL DEFAULT now(),
  updated_at        timestamptz NOT NULL DEFAULT now(),
  -- ADR-0030: a Space is a row owned by the row that holds the login
  owner_user_id     uuid REFERENCES users(id) ON DELETE CASCADE,
  space_name        varchar(40),
  is_sample         boolean NOT NULL DEFAULT false,  -- the Space with sample data (ADR-0061)
  CONSTRAINT users_sample_is_space CHECK (NOT is_sample OR owner_user_id IS NOT NULL),
  CONSTRAINT users_space_named CHECK ((owner_user_id IS NULL) = (space_name IS NULL)),
  CONSTRAINT users_space_no_login CHECK (owner_user_id IS NULL
    OR (email IS NULL AND password_hash IS NULL AND google_sub IS NULL AND role = 'USER')),
  CONSTRAINT users_email_required CHECK (is_demo OR owner_user_id IS NOT NULL OR email IS NOT NULL),
  CONSTRAINT users_login_required
    CHECK (is_demo OR owner_user_id IS NOT NULL OR password_hash IS NOT NULL OR google_sub IS NOT NULL),
  CHECK ((is_demo AND demo_expires_at IS NOT NULL) OR (NOT is_demo AND demo_expires_at IS NULL)),
  CHECK (ratio_needs + ratio_wants + ratio_savings = 100),
  CHECK (ratio_needs % 5 = 0 AND ratio_wants % 5 = 0 AND ratio_savings % 5 = 0),
  CHECK (NOT is_onboarded OR income_frequency IS NOT NULL),
  CHECK (income_frequency IS NULL OR income_frequency = 'DAILY' OR income_anchor IS NOT NULL)
);
CREATE INDEX ix_users_demo_expiry ON users (demo_expires_at) WHERE is_demo;
CREATE INDEX ix_users_owner ON users (owner_user_id) WHERE owner_user_id IS NOT NULL;
CREATE UNIQUE INDEX uq_users_sample ON users (owner_user_id) WHERE is_sample;

CREATE TABLE refresh_tokens (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  family_id   uuid NOT NULL,
  token_hash  char(64) NOT NULL UNIQUE,
  client      text NOT NULL CHECK (client IN ('android','web')),
  issued_at   timestamptz NOT NULL DEFAULT now(),
  expires_at  timestamptz NOT NULL,
  rotated_at  timestamptz,
  revoked_at  timestamptz,
  user_agent  varchar(200)
);
CREATE INDEX ix_refresh_user ON refresh_tokens (user_id);
CREATE INDEX ix_refresh_family ON refresh_tokens (family_id);

CREATE TABLE password_reset_otps (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  code_hash   char(64) NOT NULL,
  attempts    smallint NOT NULL DEFAULT 0,
  expires_at  timestamptz NOT NULL,
  used_at     timestamptz,
  created_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_otp_user ON password_reset_otps (user_id, created_at DESC);

CREATE TABLE categories (
  id     uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code   varchar(40) NOT NULL UNIQUE,
  type   text NOT NULL CHECK (type IN ('INCOME','EXPENSE')),
  icon   varchar(40) NOT NULL,
  sort   smallint NOT NULL DEFAULT 0,
  parent_id uuid REFERENCES categories(id)  -- 00019: the category this one is part of; its code starts with the parent's and a dot
);

CREATE TABLE accounts (
  id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id           uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  parent_account_id uuid,  -- ADR-0020 / D-69: set on a Pocket, null on a Wallet; one level only
  name              varchar(40) NOT NULL CHECK (length(trim(name)) >= 1),
  type              text NOT NULL CHECK (type IN ('BANK','EWALLET','CASH')),
  institution_code  varchar(40),
  institution_name  varchar(60) NOT NULL,
  currency          char(3) NOT NULL CHECK (currency IN ('IDR','USD')),
  is_budgeted       boolean NOT NULL,
  balance_minor     bigint NOT NULL DEFAULT 0 CHECK (balance_minor >= 0),
  color             char(7) NOT NULL DEFAULT '#1F6FEB' CHECK (color ~ '^#[0-9A-Fa-f]{6}$'),
  card_design       varchar(60) CHECK (card_design ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),  -- ADR-0029
  sort_order        int NOT NULL DEFAULT 0,
  is_archived       boolean NOT NULL DEFAULT false,
  version           bigint NOT NULL DEFAULT 0,
  created_at        timestamptz NOT NULL DEFAULT now(),
  updated_at        timestamptz NOT NULL DEFAULT now(),
  CHECK (NOT is_archived OR balance_minor = 0),
  CHECK (parent_account_id IS NULL OR parent_account_id <> id),
  UNIQUE (id, user_id, currency, is_budgeted),
  -- a Pocket has the same owner, currency and budgeted flag as its Wallet; a Wallet's flag change cascades to its Pockets
  FOREIGN KEY (parent_account_id, user_id, currency, is_budgeted)
    REFERENCES accounts (id, user_id, currency, is_budgeted) ON UPDATE CASCADE
);
CREATE UNIQUE INDEX ux_accounts_user_name ON accounts (user_id, lower(institution_name), lower(name)) WHERE NOT is_archived AND parent_account_id IS NULL;
CREATE UNIQUE INDEX ux_accounts_pocket_name ON accounts (parent_account_id, lower(name)) WHERE NOT is_archived AND parent_account_id IS NOT NULL;
CREATE INDEX ix_accounts_user ON accounts (user_id, sort_order) WHERE NOT is_archived;
CREATE INDEX ix_accounts_parent ON accounts (parent_account_id) WHERE parent_account_id IS NOT NULL;

CREATE TABLE envelopes (
  id                   uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id              uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name                 varchar(40) NOT NULL CHECK (length(trim(name)) >= 1),
  is_system            boolean NOT NULL DEFAULT false,
  kind                 text CHECK (kind IN ('NEEDS','WANTS','SAVINGS')),
  icon                 varchar(40) NOT NULL DEFAULT 'wallet',
  color                char(7) NOT NULL DEFAULT '#34C759' CHECK (color ~ '^#[0-9A-Fa-f]{6}$'),
  default_category_id  uuid REFERENCES categories(id),
  budget_period        text NOT NULL DEFAULT 'NONE' CHECK (budget_period IN ('NONE','DAILY','WEEKLY','MONTHLY')),
  budget_limit_minor   bigint CHECK (budget_limit_minor > 0),
  target_minor         bigint CHECK (target_minor > 0),
  target_date          date,
  target_parts         jsonb NOT NULL DEFAULT '[]',  -- [{name, amountMinor, paid}], a plan only: 00016, ADR-0041
  sort_order           int NOT NULL DEFAULT 0,
  is_archived          boolean NOT NULL DEFAULT false,
  version              bigint NOT NULL DEFAULT 0,
  created_at           timestamptz NOT NULL DEFAULT now(),
  updated_at           timestamptz NOT NULL DEFAULT now(),
  CHECK (is_system = (kind IS NULL)),
  CHECK ((budget_period = 'NONE') = (budget_limit_minor IS NULL)),
  CHECK (NOT is_system OR (budget_period = 'NONE' AND target_minor IS NULL AND NOT is_archived)),
  CHECK (target_minor IS NULL OR kind = 'SAVINGS'),
  CHECK (target_date IS NULL OR target_minor IS NOT NULL),
  CHECK (jsonb_typeof(target_parts) = 'array' AND (target_parts = '[]' OR target_minor IS NOT NULL))
);
CREATE UNIQUE INDEX ux_envelopes_user_name ON envelopes (user_id, lower(name)) WHERE NOT is_archived;
CREATE UNIQUE INDEX ux_envelopes_one_system ON envelopes (user_id) WHERE is_system;

CREATE TABLE account_envelope_balances (
  account_id     uuid NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  envelope_id    uuid NOT NULL REFERENCES envelopes(id) ON DELETE CASCADE,
  user_id        uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  balance_minor  bigint NOT NULL DEFAULT 0,
  updated_at     timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (account_id, envelope_id)
);
CREATE INDEX ix_cells_envelope ON account_envelope_balances (envelope_id);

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

CREATE TABLE journal_entries (
  id                 uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id            uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  type               text NOT NULL CHECK (type IN ('INCOME','EXPENSE','ENVELOPE_TRANSFER','ALLOCATION','ACCOUNT_TRANSFER','FX_TRANSFER','ADJUSTMENT','OPENING_BALANCE','REVERSAL','ASSET_SALE')),  -- ASSET_SALE: 00015, ADR-0040
  occurred_at        timestamptz NOT NULL,
  category_id        uuid REFERENCES categories(id),
  note               varchar(140),
  source             text NOT NULL DEFAULT 'MANUAL' CHECK (source IN ('MANUAL','SYSTEM','AI_TEXT','AI_RECEIPT')),
  fx_rate            numeric(20,10) CHECK (fx_rate > 0),
  recurring_item_id  uuid REFERENCES recurring_items(id) ON DELETE SET NULL,
  reversal_of        uuid UNIQUE REFERENCES journal_entries(id),
  amends_id          uuid UNIQUE REFERENCES journal_entries(id),
  reversed_at        timestamptz,
  created_at         timestamptz NOT NULL DEFAULT now(),
  CHECK ((type = 'REVERSAL') = (reversal_of IS NOT NULL)),
  CHECK ((type = 'FX_TRANSFER') = (fx_rate IS NOT NULL)),
  CHECK (type <> 'REVERSAL' OR reversed_at IS NULL),
  CHECK (category_id IS NULL OR type IN ('INCOME','EXPENSE','REVERSAL'))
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

-- Append-only guards. Deletion is allowed only inside a purge transaction that sets
-- SET LOCAL simpul.allow_purge = 'on' (user deletion and demo purge), so ON DELETE CASCADE still works.
CREATE FUNCTION journal_guard() RETURNS trigger AS $$
BEGIN
  IF TG_OP = 'DELETE' THEN
    IF current_setting('simpul.allow_purge', true) = 'on' THEN RETURN OLD; END IF;
    RAISE EXCEPTION 'journal_entries are append-only';
  END IF;
  -- The whole row is compared, so a new column is immutable until it is exempted here (as of 00011: note,
  -- reversed_at, category_id, recurring_item_id). ON DELETE SET NULL on recurring_item_id is an UPDATE, so that
  -- column may change, but only to null.
  IF to_jsonb(NEW) - '{note,reversed_at,category_id,recurring_item_id}'::text[]
       <> to_jsonb(OLD) - '{note,reversed_at,category_id,recurring_item_id}'::text[]
     OR (OLD.reversed_at IS NOT NULL AND NEW.reversed_at IS DISTINCT FROM OLD.reversed_at)
     OR (NEW.recurring_item_id IS NOT NULL AND NEW.recurring_item_id IS DISTINCT FROM OLD.recurring_item_id) THEN
    RAISE EXCEPTION 'journal fields are immutable except note, category_id and a first reversed_at';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_journal_guard BEFORE UPDATE OR DELETE ON journal_entries
  FOR EACH ROW EXECUTE FUNCTION journal_guard();

CREATE FUNCTION posting_guard() RETURNS trigger AS $$
BEGIN
  IF TG_OP = 'DELETE' AND current_setting('simpul.allow_purge', true) = 'on' THEN RETURN OLD; END IF;
  RAISE EXCEPTION 'postings are immutable';
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_posting_guard BEFORE UPDATE OR DELETE ON postings
  FOR EACH ROW EXECUTE FUNCTION posting_guard();

CREATE TABLE fx_rates (
  base_currency   char(3) NOT NULL,
  quote_currency  char(3) NOT NULL,
  rate_date       date NOT NULL,
  rate            numeric(20,10) NOT NULL CHECK (rate > 0),
  source          varchar(40) NOT NULL,
  fetched_at      timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (base_currency, quote_currency, rate_date)
);

CREATE TABLE assets (
  id                 uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id            uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  asset_class        text NOT NULL CHECK (asset_class IN ('STOCK','CRYPTO','MUTUAL_FUND','GOLD','DEPOSIT','DEBT')),
  name               varchar(60) NOT NULL,
  symbol             varchar(20),
  quantity           numeric(24,8) NOT NULL CHECK (quantity > 0),
  avg_buy_price      numeric(20,4) CHECK (avg_buy_price >= 0),
  current_price      numeric(20,4) NOT NULL CHECK (current_price >= 0),
  quote_currency     char(3) NOT NULL CHECK (quote_currency IN ('IDR','USD')),
  maturity_date      date,
  interest_rate_pct  numeric(6,3),
  note               varchar(140),
  price_updated_at   timestamptz NOT NULL DEFAULT now(),
  is_archived        boolean NOT NULL DEFAULT false,
  version            bigint NOT NULL DEFAULT 0,
  created_at         timestamptz NOT NULL DEFAULT now(),
  updated_at         timestamptz NOT NULL DEFAULT now(),
  follows_market     boolean NOT NULL DEFAULT false,  -- 00019: the job writes current_price
  CONSTRAINT assets_market_class CHECK (NOT follows_market OR (asset_class IN ('CRYPTO','GOLD') AND symbol IS NOT NULL)),
  CHECK (asset_class NOT IN ('DEPOSIT','DEBT') OR quantity = 1),
  CHECK (asset_class = 'DEPOSIT' OR (maturity_date IS NULL AND interest_rate_pct IS NULL) OR asset_class = 'DEBT')
);
CREATE INDEX ix_assets_user ON assets (user_id, asset_class) WHERE NOT is_archived;
CREATE INDEX ix_assets_market ON assets (asset_class, symbol) WHERE follows_market AND NOT is_archived;

-- 00019 (ADR-0073): one price for everybody
CREATE TABLE market_prices (
  asset_class  text NOT NULL CHECK (asset_class IN ('CRYPTO','GOLD')),
  symbol       varchar(20) NOT NULL,
  usd          numeric(20,4) NOT NULL CHECK (usd > 0),
  idr          numeric(20,4) NOT NULL CHECK (idr > 0),
  source       varchar(40) NOT NULL,
  fetched_at   timestamptz NOT NULL,
  PRIMARY KEY (asset_class, symbol)
);

CREATE TABLE member_cards (
  id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id           uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  name              varchar(60) NOT NULL,
  card_number_enc   bytea NOT NULL,
  card_number_last4 varchar(4) NOT NULL,
  code_format       text NOT NULL DEFAULT 'QR' CHECK (code_format IN ('QR','CODE128','EAN13','CODE39')),
  color             char(7) NOT NULL DEFAULT '#14160F' CHECK (color ~ '^#[0-9A-Fa-f]{6}$'),
  note              varchar(140),
  category          text NOT NULL DEFAULT 'OTHER' CHECK (category IN ('SHOPPING','FOOD','SPORT','FUN','TRAVEL','OTHER')),  -- 00017, ADR-0045
  is_favorite       boolean NOT NULL DEFAULT false,
  sort_order        int NOT NULL DEFAULT 0,
  deleted_at        timestamptz,
  created_at        timestamptz NOT NULL DEFAULT now(),
  updated_at        timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_cards_user_order ON member_cards (user_id, is_favorite DESC, sort_order) WHERE deleted_at IS NULL;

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

CREATE TABLE audit_log (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id     uuid REFERENCES users(id) ON DELETE CASCADE,
  action      varchar(60) NOT NULL,
  entity      varchar(40),
  entity_id   uuid,
  meta        jsonb,
  request_id  varchar(64),
  created_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_audit_user_time ON audit_log (user_id, created_at DESC);
```

Rules the database cannot express alone and the service enforces (each has a test): a budgeted account's currency equals the user's base currency (BR-11); postings on tracking accounts have no envelope and postings on budgeted accounts always have one (INV-5); a posting's currency equals its account's currency (INV-8); a Pocket's parent has no parent (one level, D-69); a Pocket copies `type`, `institution_code` and `institution_name` from its Wallet, and the service keeps them equal when the Wallet's institution changes; a Wallet that has active Pockets receives no postings and keeps `balance_minor = 0` on its own row (INV-9); archived Pockets do not count.

### 8.4 Invariants and reconciliation

| ID | Invariant | Enforced by |
| --- | --- | --- |
| INV-1 | `accounts.balance_minor` = sum of `postings.amount_minor` for that account | LedgerService under lock; reconciliation; property test |
| INV-2 | `account_envelope_balances.balance_minor` = sum of postings for that (account, envelope); and for every budgeted account, the sum of its cells = its balance | LedgerService; reconciliation; property test |
| INV-3 | Current account balance is never negative | CHECK constraint; service check before write |
| INV-4 | Every same-currency transfer, allocation and envelope transfer journal sums to zero; an FX transfer has exactly one negative posting and one positive posting in different currencies | LedgerService; verification query |
| INV-5 | Tracking accounts have no envelope postings; budgeted accounts have only envelope postings | LedgerService and its tests. No verification query: turning `is_budgeted` on or off at zero balance leaves history in the old shape, so a query would flag valid data (D-72) |
| INV-6 | Postings are immutable; a journal changes only its note and a first `reversed_at`; deletion only in purge transactions | Triggers |
| INV-7 | An archived account or envelope has every cell at zero | Service check; CHECK on accounts; verification query |
| INV-8 | A posting's currency equals its account's currency | LedgerService; verification query |
| INV-9 | A Wallet that has active Pockets has `balance_minor = 0` and no non-zero cell; its displayed balance is the sum of its active Pockets (ADR-0020). A Wallet whose Pockets are all archived is a leaf again. Postings, cells and Free Funds live on leaf accounts only | LedgerService (rejects a posting to an account that has active children); verification query |

Reconciliation queries (each must return zero rows). `ledger.Reconcile` runs these for INV-1, 2a, 2b and 9 and adds INV-4 (same-currency transfer, allocation and envelope transfer journals sum to zero), INV-7 (an archived account or Budget has every cell at zero) and INV-8 (posting currency equals account currency); the daily job (`(*ledger.Service).Reconcile`, FR-SYS-06) and `POST /admin/reconcile` call it:

```sql
-- INV-1
SELECT a.id, a.balance_minor, COALESCE(SUM(p.amount_minor), 0) AS ledger
FROM accounts a LEFT JOIN postings p ON p.account_id = a.id
GROUP BY a.id, a.balance_minor
HAVING a.balance_minor <> COALESCE(SUM(p.amount_minor), 0);

-- INV-2a: cells against postings
SELECT c.account_id, c.envelope_id, c.balance_minor, COALESCE(SUM(p.amount_minor), 0) AS ledger
FROM account_envelope_balances c
LEFT JOIN postings p ON p.account_id = c.account_id AND p.envelope_id = c.envelope_id
GROUP BY c.account_id, c.envelope_id, c.balance_minor
HAVING c.balance_minor <> COALESCE(SUM(p.amount_minor), 0);

-- INV-2b: budgeted account equals sum of its cells
SELECT a.id, a.balance_minor, COALESCE(SUM(c.balance_minor), 0) AS cells
FROM accounts a LEFT JOIN account_envelope_balances c ON c.account_id = a.id
WHERE a.is_budgeted
GROUP BY a.id, a.balance_minor
HAVING a.balance_minor <> COALESCE(SUM(c.balance_minor), 0);

-- INV-9: a Wallet with active Pockets holds nothing itself
SELECT w.id FROM accounts w
WHERE w.balance_minor <> 0 AND EXISTS (SELECT 1 FROM accounts c WHERE c.parent_account_id = w.id AND NOT c.is_archived);
```

### 8.5 Seed and catalog data

- **Categories (system, names localized in ARB by code):** EXPENSE: food_drinks, groceries, transport, shopping, bills_utilities, housing, health, entertainment, education, subscriptions, family_gifts, fees_admin, other_expense. INCOME: salary, freelance, bonus, gift_income, interest, refund, other_income.
- **Envelope presets:** Food (NEEDS), Groceries (NEEDS), Transport (NEEDS), Rent and bills (NEEDS), Fun (WANTS), Shopping (WANTS), Subscriptions (WANTS), Emergency fund (SAVINGS), Holiday (SAVINGS).
- **Institution catalog (`apps/api/internal/catalog/catalog.json`, served by `GET /onboarding/catalog`):** each entry has code, name, account type (BANK, EWALLET or CASH), default currency and default budgeted flag. Monogram text, colors and card art live in the Flutter institution list, which a test keeps in step with the codes (D-75). Initial set: BCA, Mandiri, BRI, BNI, BSI, CIMB Niaga, Permata, Danamon, OCBC, Bank Mega, Bank Sinarmas, Bank Jago, SeaBank, blu by BCA Digital, Jenius, Allo Bank, Superbank, Bank Neo Commerce; GoPay, OVO, DANA, ShopeePay, LinkAja; Bibit, Stockbit, Ajaib, Pluang, Indodax, Pintu, Tokocrypto, Bybit (USD), Binance (USD); Cash. Broker and exchange entries default to tracking. Entries are text and colors only; no official logos (D-27).
- **Recurring presets:** Netflix, Spotify, YouTube Premium, iCloud+, Google One, Disney+ Hotstar, rent (kos), electricity (PLN), internet, BPJS, gym.
- **Test seed:** deterministic builders in Go test helpers; no real personal data.

### 8.6 Retention and cleanup

| Data | Rule | Job |
| --- | --- | --- |
| Demo users | deleted 24 h after creation with all data | hourly |
| Idempotency keys | deleted after 24 h | hourly |
| Password reset OTPs | deleted 24 h after expiry | hourly |
| Refresh tokens | deleted 7 days after expiry or revocation | daily |
| Audit log | kept 180 days | daily |
| Backups | 14 daily, 8 weekly in R2 | nightly |
