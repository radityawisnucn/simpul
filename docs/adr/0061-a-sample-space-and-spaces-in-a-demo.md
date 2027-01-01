# ADR-0061: A sample Space, Spaces in a demo, and a base currency nobody is asked for too early

Date: 2026-12-28. Status: Accepted (owner asked in chat on 2026-12-28: the IDR/USD switch on "When do you get paid?" confuses, making a Space must work, sample data also for somebody signed in, and a member card is added in a sheet; how is the implementer's, and migration 00018 waits for the owner's line-by-line review). Changes ADR-0030 (demo users could not add Spaces), ADR-0032 (the base currency switch on payday) and D-93 (only a demo gets the sample). Adds D-136.

## Context
- A demo user could not add a Space: the server answered 403 and the menu left "New Space" out without a word, which reads as a bug.
- The sample data (ADR-0038) was offered only when a demo starts. Somebody with an account could never see a filled app.
- The base currency was a small unlabelled switch beside the payday question. It decides which Wallets take Budgets (BR-11), but nothing there said so, and it has nothing to do with payday.
- A new member card was a page of its own, while bills, Budgets, targets and entries open as sheets.

## Decision
1. A demo user adds Spaces like anybody else. A Space copies `is_demo` and `demo_expires_at` from its login, so the demo limits (BR-41), the expiry check and the purge hold for it without new code.
2. `POST /spaces/sample` makes a Space filled with the sample, in one transaction, with an `Idempotency-Key` because it writes journals. The user's own Spaces are not touched. A login has one sample Space at most; asking again answers the one there is. It does not count toward the five.
3. `DELETE /spaces/{id}` removes a sample Space only. Any other Space of the login, and the Space the session is in, is 403 SPACE_RESTRICTED; another id is 404. The app switches to the main Space first when the sample is open.
4. The menu offers "Try with sample data" until there is a sample Space, and then lists it with a button to remove it. During setup every signed-in user can open the menu, not only somebody in a new Space.
5. The sample gains what it did not show: a dollar Wallet with spending, a recurring pay, a yearly bill and a goal part already paid.
6. The base currency follows the Wallets. With Wallets in one currency it is that currency. Only with both rupiah and dollar Wallets does the Wallets step ask which one Budgets use, with one line on what happens to the other. Nothing is asked on payday.
7. A member card is added and edited in a full-height sheet, as a bill is.

## Consequences
- A session left open in a removed sample Space on another device ends there and has to sign in again.
- Somebody who only holds rupiah never meets the word "base currency".
- Removing a Space with real money is still not built: it needs its own confirmation.

## Alternatives
- Filling the user's own Space with the sample: it would mix made-up journals with real ones, and journals cannot be deleted.
- A sample that expires after 24 hours: the session inside it would end with it and sign the user out.
- The currency switch on payday with a label: still a question most people do not have.
