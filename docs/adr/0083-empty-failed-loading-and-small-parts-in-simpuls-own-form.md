# ADR-0083: Empty, failed and loading, and the small parts, in Simpul's own form

Date: 2027-01-01. Status: Accepted (owner picked them in FigCraft page 28; the details are the implementer's). Completes ADR-0082. Adds D-158.

## Decision
1. **Empty** (`EmptyView`): the shape of what will be there, faded, why it is empty, and a way on. A filter that matches nothing offers every Wallet and clearing the filters.
2. **Failed** (`FailedView`, `FailedLine`): a page shows a torn thread, the cause and one button. A part of a page that fails while the rest is there is one line with "Try again". The notice over old figures is the same line in a pill.
3. **Loading**: skeletons stay for pages and lists (ADR-0057). A short wait, such as in a button, is `KnotLoader`: a thread that ties the knot. Tied and still with Reduce Motion.
4. **Bars** are a thread with a bead at the end (`ThreadBar`). The figure is always written next to it.
5. **Switches** keep Material's widget and its behaviour; the theme gives them the bead and a tick, so on and off differ by more than colour.
6. **What can be done with a bill** is three tiles, under each other with large text.
7. **Asking for a name, an amount or a choice, and deleting the account, are sheets.** `AlertDialog` is used nowhere. Save is off until what is typed can be saved. A Wallet or Pocket gets a few names to start from.
8. The ground of a sheet comes from the theme, so an open sheet follows a change of light and dark.

## Consequences
- App only, no new dependency.
- The mark for today on a Budget's bar, drawn on page 28, is not built: the only bar on a Budget's page is that of a goal, which has no month to be in.
