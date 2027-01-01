# ADR-0067: A Home that does not jump, an endless Activity, one form to add and to change

Date: 2026-12-29. Status: Accepted (owner's requests in chat on 2026-12-29; what was left open is the implementer's). Changes ADR-0042 (Home's transactions follow the days picked), ADR-0044 and ADR-0049 (paging, the period sheet), ADR-0050 (changing a transaction in place), ADR-0062 (one exception) and ADR-0065 (item 2, for the entry forms). Adds D-142.

## Context
Cards on Home changed size with a filter and jumped when tiles were added. Activity had a "Load more" button. The entry sheet mixed chips, pills and a small keypad with a wide Save, and changing a transaction looked unlike recording one. Making or switching a Space from Home or from setup could leave a blank screen until the app was restarted.

## Decision
1. **One pace.** Things that grow, fade or move over in place take 240 ms, `easeOutCubic` (`core/design/motion.dart`). With Reduce Motion they change at once.
2. **A press gives way to 0.97** on cards, tiles and filters, instead of grey ink (`PressScale`). With Reduce Motion it dims.
3. **Home keeps its shape.** The net worth card always has the line that names its filter. Tiles picked in the sheet come and go when the sheet closes: they grow in or shrink away and the rest slides over. The row is as high without tiles.
4. **The period on Home is one pill with a menu**, like the kind in the entry sheet: this period, 7 days, this month, last month, or a calendar. The calendar goes three months back at most and is as tall in every month.
5. **What is picked on Home, Activity opens on.** A pick in Activity does not change Home. Until something is picked, Activity shows the whole history.
6. **Recent transactions are the last seven days**, a card per day, whatever the period says.
7. **Activity has no "Load more".** It asks for 50 journals at a time, about a screen before the end, and shows a skeleton there. Only days near the screen are built. When the money reloads, the rows stay until as many have been loaded again. A page that fails has a retry.
8. **One form for adding and changing** (`EntryForm`): the amount on a card, then rows of 52 for note, Wallet, Budget, category and date; what a row offers opens under it (ADR-0059). The pencil of a transaction opens that form filled with it; a transfer opens the transfer form. The rules of ADR-0050 item 3 stay.
9. **The calculator is a sheet of its own on top of the form** (`stacks: true`), with keys of 60. It opens by itself for a new entry. The tick keeps the amount, the cross puts back what was there. It is the one sheet that lies on another instead of taking its place.
10. **Entry, bill and asset forms save with a tick at the top right**, in a head that stays in sight. A transfer still shows what it does first and is sent by a swipe. Other forms keep the button at the foot.
11. **A Space menu closes only itself.** When the session changes, the router replaces the page under the menu and the menu with it; the menu then popped the new page, the last one. It now checks that it is still there.
12. **A screen that fails to build says so** and offers to reload (`CrashView`, release builds), with a new router and the same session.

## Consequences
- App only: no contract change and no migration.
- A category takes two taps where a chip took one.
- `CrashView` covers errors while building. An error in the navigator itself, as in item 11, is not caught by it, so those need their own fix and test (`space_blank_test.dart`).

## Alternatives
- Ten days per page: the API pages by count, and a quiet month would ask many times for nothing.
- The calculator inside the form: it pushed the rows away each time it came and went.
