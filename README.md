# Simpul

Ties every bank account, bank sub-pocket, e-wallet and investment into one place, entered by hand.
Envelope budgeting that follows your payday, net worth in IDR or USD, bill reminders, and an offline
member-card wallet. Not a bank: no real money moves.

**Status:** planning. Spec v1.0 frozen on 2026-12-03. Beta to friends: 2027-04-30. Public release: 2027-06-30.

| Part | Stack |
| --- | --- |
| API | Go, Gin (oapi-codegen), pgx + sqlc, goose, PostgreSQL 16 |
| App | Flutter: Android APK and PWA (iOS Safari, desktop browsers) |
| Infra | Docker image + Compose stack run locally (`make stack-up`); hosting (homelab or VPS, Cloudflare Tunnel and Pages, R2 backups) arrives in TKT-02D (ADR-0012) |

## Docs

- [Specification pack](docs/spec/README.md)
- [Architecture decision records](docs/adr/README.md)
- [Tickets and milestones](docs/spec/16-delivery-plan-tickets-risks.md)

## License

MIT (added in TKT-01).
