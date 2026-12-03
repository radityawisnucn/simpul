# Simpul: Product and Engineering Specification Pack

Version 1.1 (2026-12-03): 1.0 FROZEN the same day (assumptions reviewed, see 18.2); 1.1 adds D-54, hosting deferred to TKT-02D (ADR-0012). Supersedes "Kantong Product and Engineering Specification Pack" v0.1. Working name: **Simpul**. Language: English (code-facing); the app UI ships in Indonesian and English.

Frozen means: changes after today need a decision entry in Part 18 and a version bump (1.1, 1.2 ...). The rule from v0.1 still holds: if code and this pack disagree, fix the pack in the same pull request.

## Files

- [0. How to Use This Pack](00-how-to-use-this-pack.md)
- [1. Product Brief](01-product-brief.md)
- [2. Requirements](02-requirements.md)
- [3. Domain Glossary](03-domain-glossary.md)
- [4. Personas, Stories, Acceptance Criteria](04-personas-stories-acceptance-criteria.md)
- [5. User Flows and Screen Inventory](05-user-flows-and-screen-inventory.md)
- [6. Architecture and Decisions](06-architecture-and-decisions.md)
- [7. UML](07-uml.md)
- [8. Data Schema](08-data-schema.md)
- [9. API Contract](09-api-contract.md)
- [10. Business Rules and Calculations](10-business-rules-and-calculations.md)
- [11. Security and Privacy](11-security-and-privacy.md)
- [12. UX/UI Design Specification](12-ux-ui-design-specification.md)
- [13. Marketing Site (decisions only)](13-marketing-site-decisions-only.md)
- [14. QA Strategy](14-qa-strategy.md)
- [15. DevOps, Environments, Release](15-devops-environments-release.md)
- [16. Delivery Plan, Tickets, Risks](16-delivery-plan-tickets-risks.md)
- [17. AI Agent Operating Rules](17-ai-agent-operating-rules.md)
- [18. Decision Log, Assumptions, Backlog](18-decision-log-assumptions-backlog.md)
- [19. Appendix A Traceability](19-appendix-a-traceability.md)

## Where to find the classic documents

| Document | Location |
| --- | --- |
| PRD | Part 1 (brief, goals, non-goals) and Part 4 (personas, stories, acceptance criteria) |
| SRS | Part 2 (FR, NFR), with Parts 10 and 11 for rules and security, Appendix A for traceability |
| Use case diagram | 7.9 |
| Activity diagrams | 5.1 to 5.6 |
| BPMN | 5.9 |
| DFD (level 0 and 1) | 6.7 |
| System architecture | 6.1, 6.2, 6.6 |
| ERD and DDL | 8.1, 8.3 |
| API documentation | Part 9; `packages/contract/openapi.yaml` and Swagger UI from TKT-01 |
