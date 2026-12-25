# ADR-0029: The user picks the card design of a Wallet

Date: 2026-12-25. Status: Accepted (owner asked in chat on 2026-12-25). Extends ADR-0021, whose rules on sources and risk stay.

## Decision
- `accounts.card_design` holds the name of a design (`bca-kk-visa-black`), null for the institution's default. Only Wallets have one. The server checks the shape of the name, not that the art exists.
- The art ships in the app under `assets/cards/`, built by `scripts/build-card-art.py` from the owner's collection. The app offers whatever files are in the bundle, grouped by the bank prefix of the file name.
- The repository is public, so the images stay out of git; only `SOURCES.md` is tracked. A build without them draws the plain coloured card, and so does a name the bundle does not have.

## Consequences
- New art needs no migration and no API release. A build from a clean checkout has no bank art, CI included.

## Alternatives
- An enum or table of designs on the server: every new card would need a deploy.
- Serving the art from the API: puts bank artwork on a public host, which ADR-0021 avoids.
