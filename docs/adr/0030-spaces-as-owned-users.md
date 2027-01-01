# ADR-0030: A Space is a users row owned by the login

Date: 2026-12-25. Status: Accepted for the feature (owner asked for Space switching in chat on 2026-12-25); the data model is proposed by the implementing agent, owner review of migration 00014 pending.

## Context
The mockups let one person keep separate sets of money ("Pribadi", "Usaha"). Every table, query, lock and limit is keyed by `user_id`.

## Decision
- A Space is a row in `users` with `owner_user_id` and `space_name` and no email, password or Google id. The login's own row is the main Space.
- `GET /spaces` and `POST /spaces` list and add; five at most, the main one included. Demo users cannot add.
- `POST /auth/space` spends the refresh token and issues a session whose subject is the target Space. The target must be the login's own row or a row it owns, else 404 and the token stays good. On web it uses the refresh cookie and its CSRF checks.
- A new Space runs onboarding by itself. Its password and deletion belong to the login (403 SPACE_RESTRICTED); deleting the login deletes its Spaces, and a password reset ends their sessions.

## Consequences
- Isolation between Spaces is the isolation between users that the tests already prove; ledger, budgets and reports did not change.
- No transfer or total across Spaces, and no sharing with other people. Settings are per Space. Renaming and deleting a Space are not built.
- Counting `users` rows counts Spaces too; count logins with `owner_user_id IS NULL`.

## Alternatives
- A `space_id` on every table: touches each query, index and lock of the ledger for the same result.
- A claim in the token next to the user id: every query would need both ids, and one that forgets leaks across Spaces.
