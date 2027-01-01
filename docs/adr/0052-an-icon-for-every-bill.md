# ADR-0052: An icon for every bill, brand marks included

Date: 2026-12-26. Status: Accepted (owner asked for it in chat on 2026-12-26: "if it is Netflix it has the Netflix icon, Spotify is Spotify"; which marks and where they come from is the implementer's). Replaces the "no logo for a bill" part of ADR-0021, ADR-0043 and ADR-0046. Adds D-127.

## Context
A bill was a letter on a colour. With several bills under one letter the calendar says little, and the owner's references show the service itself. ADR-0021 allowed no logo but bank card art, and the later ADRs on bills followed it.

## Decision
1. **What a bill looks like is guessed from its name**, in this order: the mark of a known service, an icon for an ordinary bill (rent, internet, electricity, water, phone, insurance, school and so on), and the first letter on the bill's colour. Nothing is asked and nothing is stored.
2. **Whole words decide.** "Kosmetik" is not rent. Of two services the longer name wins, so "YouTube Music" is not YouTube. The two lists are in `bill_icon.dart`, one line per service or thing; adding one is adding a line.
3. **22 marks**, drawn from path data in the app: no image, no package, no request to anyone. They are in `brand_marks.dart`.
4. **Source and licence.** All path data is from Simple Icons 16.41.0 (https://simpleicons.org), released under CC0 1.0. Its data file names no separate licence for any of these 22, and the file each mark was traced from is listed there. `scripts/svg-to-mlcz.py` rewrote it to the commands `svg_path.dart` reads, at two decimals.
5. **CC0 covers the drawing, not the brand.** The marks are trademarks of their owners. Simpul uses them only to show which service a bill the user named is for, unaltered in shape, never as its own branding, in a store listing or in a way that suggests a partnership. A mark is removed when its owner asks.
6. **Bank logos stay as they were**: card art only as listed in `SOURCES.md` (ADR-0021). E-wallets, banks and card issuers get no mark here either.
7. A card in the stack takes the colour of the service, darkened until white words reach 4.5:1 on it, and shows the mark where the knot was.
8. Paid or paused: the tile turns pale and the mark takes the text colour.

## Consequences
- CLAUDE.md, spec 12 and spec 17 name the exception.
- Services that Simple Icons does not carry, some because the owner asked for removal (Disney+, Prime Video, Canva, ChatGPT, Microsoft 365), get an ordinary icon or their letter.
- A wrong guess can be fixed by renaming the bill. Picking an icon by hand would need a column and is left out.
- The owner of the app carries the trademark risk, as with card art.

## Alternatives
- Fetching logos from a service: tells a third party what the user pays for.
- An icon package: a dependency of thousands of marks for 22.
- Asking the user to pick: one more field in a form that was just made shorter.
