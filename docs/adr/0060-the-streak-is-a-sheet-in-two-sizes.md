# ADR-0060: The streak is a sheet in two sizes

Date: 2026-12-26. Status: Accepted (owner asked for it in chat on 2026-12-26 with two pictures of Worthful's streak: "make the streak like this, two modes; pulled up, the sheet becomes full"; what differs from the pictures is the implementer's). Replaces the page of ADR-0032 and items 2, 3 and 6 of ADR-0055. The flame, its levels, sound and vibration of ADR-0055 and 0058 stay. Adds D-135.

## Decision
1. **A sheet over the screen it was opened from.** It opens as tall as its first part: the flame beside the count, the longest run, and this week. Pulled up it fills the screen; pulled down it goes back to the first size, then closes. The handle can also be tapped, for a mouse, a keyboard or a screen reader.
2. **A day is its date in a circle**, filled when something was recorded, with an amethyst ring for today, in the week and in the month alike.
3. **Full, it adds** the month with "26 of 26 days", and the milestones 7, 30, 100 and 365 with a bar to the next one. The months before stay reachable with two arrows in the month's last row.
4. **The flame is still the knot on fire.** The knot ties itself, catches fire and goes up a level in its place beside the count. The purple flood and the rays go: a sheet has the colour of a sheet.
5. **A day without a record** has the button to record under the week, in the small size too.

## Left out of the pictures
- **"No spending"** days: a day counts only when something was entered (BR-50). Marking a day as spent on nothing changes that rule and needs the server.
- **The reminder at 8 PM**: the app sends no notifications yet; a switch that does nothing is not drawn.

## Consequences
- App only. The total of recorded days is no longer shown.
