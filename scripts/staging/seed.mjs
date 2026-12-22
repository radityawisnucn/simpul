// Rebuilds the seed workspace on staging from fixed data (spec 15.1), through the public API so every amount goes
// through the ledger: delete the seed user if it exists, register it again, set it up and record a month of journals.
// Usage: SEED_PASSWORD=... node scripts/staging/seed.mjs <api base url ending in /api/v1>
// Only the staging host over https, or this machine: it sends the seed password, and it deletes and creates an account,
// which must never happen in production.
import { randomUUID } from 'node:crypto';

const base = process.argv[2];
const password = process.env.SEED_PASSWORD;
const email = 'seed@staging.simpul.test';
if (!base || !password) {
  console.error('usage: SEED_PASSWORD=... node scripts/staging/seed.mjs <api base url>');
  process.exit(2);
}
const { protocol, hostname } = new URL(base);
const local = hostname === 'localhost' || hostname === '127.0.0.1';
if (!local && !(protocol === 'https:' && hostname === 'api-staging.simpul.my.id')) {
  console.error(`refusing to seed ${protocol}//${hostname}: not https://api-staging.simpul.my.id or localhost`);
  process.exit(2);
}

let token;
async function call(method, path, body, want) {
  const res = await fetch(base + path, {
    method,
    headers: {
      'Content-Type': 'application/json',
      'X-Client': 'android',
      'Idempotency-Key': randomUUID(),
      ...(token && { Authorization: `Bearer ${token}` }),
    },
    body: body && JSON.stringify(body),
    redirect: 'error', // a redirect must not carry the password elsewhere
    signal: AbortSignal.timeout(30_000),
  });
  const text = await res.text();
  if (!want.includes(res.status)) throw new Error(`${method} ${path}: ${res.status} ${text}`);
  return { status: res.status, data: text ? JSON.parse(text) : null };
}

// 401: no seed user yet. A changed password also answers 401 and then fails at register with the email taken.
const login = await call('POST', '/auth/login', { email, password }, [200, 401]);
if (login.status === 200) {
  token = login.data.accessToken;
  await call('DELETE', '/me', { password }, [204]);
  token = undefined;
}
token = (await call('POST', '/auth/register', { email, password, displayName: 'Seed' }, [201])).data.accessToken;

const wallet = (clientRef, name, type, openingBalanceMinor) =>
  ({ clientRef, name, institutionName: name, type, currency: 'IDR', isBudgeted: true, openingBalanceMinor });
const budget = (clientRef, name, kind, extra) => ({ clientRef, name, kind, ...extra });
const monthly = (budgetLimitMinor) => ({ budgetPeriod: 'MONTHLY', budgetLimitMinor });
const allocate = (accountRef, envelopeRef, amountMinor) => ({ accountRef, envelopeRef, amountMinor });

const setup = await call('POST', '/onboarding/complete', {
  profile: { locale: 'id', baseCurrency: 'IDR', incomeFrequency: 'MONTHLY', incomeAnchor: '2026-01-01' },
  accounts: [
    wallet('bank', 'Bank Uji', 'BANK', 5_000_000),
    wallet('ewallet', 'E-Wallet Uji', 'EWALLET', 500_000),
    wallet('cash', 'Tunai', 'CASH', 200_000),
  ],
  envelopes: [
    budget('makan', 'Makan', 'NEEDS', monthly(1_500_000)),
    budget('transport', 'Transport', 'NEEDS', monthly(600_000)),
    budget('hiburan', 'Hiburan', 'WANTS', monthly(400_000)),
    budget('darurat', 'Dana Darurat', 'SAVINGS', { targetMinor: 6_000_000 }),
  ],
  allocations: [
    allocate('bank', 'makan', 1_200_000),
    allocate('bank', 'darurat', 1_000_000),
    allocate('ewallet', 'transport', 300_000),
    allocate('cash', 'hiburan', 150_000),
  ],
}, [201]);

const id = Object.fromEntries([...setup.data.accounts, ...setup.data.envelopes].map((r) => [r.clientRef, r.id]));
const daysAgo = (days) => new Date(Date.now() - days * 86_400_000 - 60_000).toISOString();
const journal = (type, account, envelope, amountMinor, days, note) =>
  call('POST', `/journals/${type}`, {
    accountId: id[account],
    ...(envelope && { envelopeId: id[envelope] }),
    amountMinor,
    occurredAt: daysAgo(days),
    note,
  }, [201]);

await journal('income', 'bank', null, 4_500_000, 6, 'Gaji');
await journal('expense', 'bank', 'makan', 48_000, 5, 'Makan siang');
await journal('expense', 'ewallet', 'transport', 80_000, 3, 'Bensin');
await journal('expense', 'cash', 'hiburan', 85_000, 2, 'Nonton');
await journal('expense', 'ewallet', null, 25_000, 0, 'Kopi');

// Opening 5,700,000 + income 4,500,000 - expenses 238,000.
const { data } = await call('GET', '/accounts', undefined, [200]);
const total = data.totals.find((t) => t.currency === 'IDR')?.amountMinor;
if (total !== 9_962_000) throw new Error(`seeded IDR total = ${total}, want 9962000`);
console.log('seeded the staging seed workspace');
