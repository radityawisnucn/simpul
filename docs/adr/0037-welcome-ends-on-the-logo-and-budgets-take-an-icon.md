# ADR-0037: Welcome ends on the logo, and a Budget takes an icon

Date: 2026-12-26. Status: Accepted (owner asked for it in chat on 2026-12-26 after trying the web app; the icon list is the implementer's). Refines ADR-0023 and ADR-0034. Adds D-109.

## Context
On an iPhone the Welcome buttons sat high with empty space under them, and the drawing was small. The first drawing kept its labels. The cards slide showed plain cards. The language switch did nothing on a plain `http://` address: the browser has no encryption there, so storing the choice failed with an error the app did not catch. A custom Budget always had the same tag as its icon.

## Decision
1. The Welcome actions sit at the bottom, 24 px under the last line or above the home indicator. The words sit right above the dots, and the drawing takes all the room that is left.
2. The first drawing ties the four named threads into the knot, then the threads and their names go and only the logo stays, as on the streak page.
3. The cards slide shows a BCA, a Mandiri and a BNI card from the card art (ADR-0021). A build without the art shows the plain cards.
4. "Try without an account" is the surface colour, not amethyst.
5. A choice between two (Indonesian or English, IDR or USD in setup) is one switch: a tap anywhere on it changes to the other.
6. "Every two weeks" shows the next 14 days in the card, like "once a month" shows its days. No date picker.
7. A Budget takes one of 24 icons, in setup, in "Budget baru" and from the edit menu. It is stored in `envelopes.icon`, which the API already had, with the names the categories use. Without a pick the icon follows the name, as before.
8. A device choice that cannot be stored still holds until the app closes, whatever the storage throws.

## Consequences
- The colour of a Budget follows its icon; there is no colour picker.
- A savings goal keeps the drawing that follows its name.
- On a plain `http://` address, used only to try the app on a phone, the language is forgotten on reload.

## Alternatives
- Emoji instead of icons: they look different on every platform and clash with the line icons.
