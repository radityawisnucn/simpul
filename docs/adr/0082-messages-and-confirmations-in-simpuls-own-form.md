# ADR-0082: Messages and confirmations in Simpul's own form

Date: 2027-01-01. Status: Accepted (owner picked it in FigCraft page 28; the details are the implementer's). Changes the form of ADR-0064, not its rules. Adds D-157.

## Context
The message after saving was Material's white bar across the screen, and it covered the navigation bar. Saved, failed and "copied" looked the same. Deleting asked through Material's dialog, which said "this card" without showing which one.

## Decision
1. **One message component** (`core/design/message.dart`) for the whole app: a card that floats above the navigation bar with the icon of what was recorded, a title, a line of detail and its actions. `SnackBar` is used nowhere else; it stays underneath for its queue, its timing and its announcement to a screen reader.
2. **A thread shows the time left** under a message that offers an action (7 seconds). Nothing to do means no thread and 4 seconds. Reduce Motion has no thread, and the same time.
3. **A failure stays until it is closed** or another message takes its place. Failures inside a form are still written beside their field, not here.
4. With a screen reader on, a message with an action does not leave by itself.
5. **Confirming is a sheet** (`core/design/confirm_sheet.dart`) that shows the thing itself and names it in the title. Cancel is as large as the action. Swiping down or tapping beside it is Cancel.

## Consequences
- App only, no new dependency.
- The dialogs that ask for a name or a choice, and the one that deletes an account, keep their form for now: they are the next part of page 28.
