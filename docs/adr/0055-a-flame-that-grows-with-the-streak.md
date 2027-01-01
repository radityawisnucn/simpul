# ADR-0055: A flame that grows with the streak

Date: 2026-12-26. Status: Accepted (owner asked for it in chat on 2026-12-26: "make it a fire like TikTok, first small and blue, then light purple, then dark purple"; the levels are the implementer's). Its shapes are replaced by ADR-0058. Changes ADR-0032 (the ticks of the week) and makes one exception to ADR-0046 item 9. Adds D-130.

## Context
The week on the streak page ticked each recorded day, and Home had Material's flame in one colour. A tick says "done"; the owner wants the streak to feel like something that grows.

## Decision
1. **Four levels**, by the days in a row:

| From day | Flame |
| --- | --- |
| 1 | small, blue, one tongue |
| 7 | larger, light purple, two tongues |
| 30 | full size, dark purple |
| 100 | the same with a bright core |

2. **Each day of the week shows the flame it had**, so the week in which a level is reached shows the change.
3. **How far the next one is** stands under the week: the flame of now, a bar, the next flame, and "5 days to go". At the last level the row goes.
4. **Home's chip** has the same flame. Nothing recorded today: its outline, as before. Its box has one size, so nothing beside it moves when it grows.
5. **The blue and the two purples are the one exception to "one purple"**: here the colour is the information. They are existing tokens (`dataLangit`, amethyst 300 and 600; in dark mode `tileLangit`, amethyst 200 and 400), each at least 3:1 on what it lies on.
6. The month below keeps its numbers in circles, and the opening with the knot stays: the owner likes the page as it is.

## Consequences
- App only. The count itself (BR-50) does not change.
- A run that began before the days that are loaded is measured from the count the server sends; another long run at the edge of the month can look shorter than it was.

## Alternatives
- A colour alone: not seen by everyone, so size and shape change too.
- A level name ("Spark", "Blaze"): more text to read and translate.
