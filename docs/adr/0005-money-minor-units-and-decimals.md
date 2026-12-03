# ADR-0005: Money as minor units, IDR exponent 0, decimals for prices and rates

Date: 2026-12-03. Status: Accepted.

## Context
Binary floating point cannot represent money exactly. Asset quantities (crypto with 8 decimals, mutual fund units) and unit prices (NAV with 4 decimals) are not money amounts. ISO 4217 gives IDR an exponent of 2, but rupiah cents are not used in practice.

## Decision
- Money: BIGINT minor units in PostgreSQL, int64 in Go, int in Dart (max 999,999,999,999, below 2^53 for the web build). Exponents: IDR 0 (deviation from ISO 4217), USD 2.
- Quantities `NUMERIC(24,8)`, unit prices `NUMERIC(20,4)`, FX rates `NUMERIC(20,10)`; Go shopspring/decimal; API strings; Dart `decimal`.
- Rounding to minor units is half-even and happens only at defined points (BR-28, BR-30, BR-32).
- float64/double for any of these values is forbidden (lint rule and review checklist).

## Consequences
Exact sums and reproducible tests; extra conversion code at the API boundary for decimals.

## Alternatives
NUMERIC for money (rejected: slower, easy to mix with floats in clients); float (rejected).
