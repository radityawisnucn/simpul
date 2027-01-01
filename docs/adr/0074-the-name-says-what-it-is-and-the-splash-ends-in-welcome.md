# ADR-0074: The name says what it is, and the splash ends in Welcome

Date: 2026-12-30. Status: Accepted (owner's requests in chat on 2026-12-30 after trying ADR-0073 on an iPhone, with Worthful W53, W54, W69 to W72, W87 and W95 to W97 as the reference). Changes ADR-0023, ADR-0032, ADR-0041, ADR-0046, ADR-0053, ADR-0061, ADR-0068, ADR-0072 and ADR-0073. Adds D-149.

## Context
The keypad of ADR-0073 was bare digits on a grey ground. An asset opened from a suggestion in setup counted as a type chosen by hand, so its name was not recognised, and a type could contradict the name: gold as a mutual fund. Values stood at the right of their fields. The goal sheet began with a sentence field that looked like a hint. Bills had rows where Worthful has choices. Only the sample Space could be deleted. The splash tied the knot, and Welcome let the cards go round and tie it again.

## Decision
1. **The keypad has round keys** in Worthful's order: clear, `÷`, `×` and backspace on top, the operators at the right, and one tall key that works out the sum, or is done when there is none.
2. **The name of an asset sets its type, also over one chosen before.** The recognised type stands alone; a tap brings the others back, so gold can still be a fund on purpose. A suggestion of setup is only where it starts.
3. **Forms are read from the middle and the left.** Choices are pills with icons in the middle, what is optional is a dashed pill, and a field has its label on top and its value from the left.
4. **The goals step shows the ticket for a new goal from the start.** The goal sheet begins with the amount and the name; a sentence, typed or said, is an offer under them, and four dates are one tap away.
5. **A bill has its category and a note.** Wallet, cycle and first day are pills, one open at a time. The Bills page opens on the stack of cards; the calendar is a button. Above the bills it offers what looks like a bill, and a bill whose last payment was another amount than it says.
6. **Any Space but the main one can be deleted**, for good and after a question that says so. The main Space is the account and goes with it. The server refuses the main one and the one the session is in; the app leaves a Space before it deletes it.
7. **The splash has no name and ends in Welcome.** The knot gets smaller, turns white and lands in the first picture, once. The cards do not go round a second time, there or on the last step.
8. **The other pictures show what Simpul does**: all accounts, Dana Bebas, one sentence that becomes a transaction, and goals, assets and bills. Title and text are one line each. "Not a bank" is said on the first one, in place of a slide of its own.
9. **Welcome has Google and Start as buttons and one quiet line under them**: log in with email, and try sample data. That the sample lasts 24 hours is said when it opens.
10. **Start becomes Next.** The rest of the page goes, the button travels to its place on the first question, and the cards come in one by one. Every step of setup brings its parts in that way, and pages come from the side they lie on. With Reduce Motion all of it is there at once.

## Consequences
- A payment that differs from its bill is found by name in the last 100 days, on the phone.
- "Compared with last month", as Worthful has it, is left out: the server keeps the last payment of a bill only.
- Deleting a Space cannot be undone. Nothing is kept back.

## Alternatives
- Locking the type to the name: a fund that holds gold could not be entered.
- A hero transition of the framework for the button: it needs both pages at once, and the redirects of setup replace them.
