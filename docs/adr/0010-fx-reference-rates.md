# ADR-0010: Daily ECB reference rates and per-date conversion

Date: 2026-12-03. Status: Accepted.

## Context
Users hold IDR savings and USD assets and want net worth and reports across both without typing exchange rates. Market prices for assets stay manual. The rate a user actually got on a conversion differs from any reference rate.

## Decision
- An in-process job fetches USD→IDR from Frankfurter (ECB reference rates, free, no key; IDR verified 2026-12-03) every day at 00:30 Asia/Jakarta, retrying hourly up to 6 times. First start backfills 5 years of daily history. Rows: `fx_rates (base, quote, rate_date, rate, source)`.
- Reference rates are used for display, net worth and reports. Reports convert foreign-currency journals per journal at the latest rate on or before the journal's local date (BR-35).
- FX transfers store both amounts and the implied rate; a warning appears when it deviates more than 5% from the reference.
- A rate older than 4 days is flagged stale in the UI.

## Consequences
Accounting stays exact (USD balances equal what was received); net worth is an honest estimate labelled with the rate date. One external dependency, tolerated by keeping the last rate.

## Alternatives
Manual rates (rejected in R3); paid real-time APIs (rejected: cost, unnecessary precision).
