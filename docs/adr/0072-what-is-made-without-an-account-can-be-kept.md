# ADR-0072: What is made without an account can be kept, and one shape for every form about money

Date: 2026-12-29. Status: Accepted (owner's requests in chat on 2026-12-29 after trying ADR-0070 and ADR-0071 on an iPhone, with a picture of the Pivo app for the first and last screen and Worthful W69, W70, W78 and W87 for the forms; the API design, the 30 days and the numbers are the implementer's). Changes ADR-0023, ADR-0032, ADR-0034, ADR-0047 (the switch in Settings), ADR-0068, ADR-0069 and ADR-0071 (item 1). Adds D-147.

## Context
The owner filled in a whole setup, went on without an account and was back at the first question. Whoever had been signed in on the phone still owned the draft, so the new session threw it away. Adding a Wallet from the review and going back led to the first question too, and a second Space never showed the last page. Without an account the data was deleted after 24 hours and could not become an account.

## Decision
1. **A session without an account can become one, with its data.** Register, login and Google take an optional `demoToken`, the access token of the demo. In the same transaction an account with nothing in it hands its login to the demo's own user row; any other account gets the demo as one more Space, named "Dari HP ini", and the session opens there. Journals and balances are not touched: only `users` rows change hands. When it cannot be done (the demo is gone, or there are already five Spaces) nothing has changed and the demo goes on.
2. **A demo that was set up by its user lives 30 days**, as long as a session. The sample keeps its 24 hours.
3. **"Try without an account" opens Home with the sample at once.** The sample is a Space of its own (ADR-0061), so it stays apart from what the user puts in later. One line under the button says what it is, in place of the notice and the question (FR-ONB-14, FR-ONB-16).
4. **Welcome and the last step of setup look alike**: a picture in a rounded card, a headline with one word in the brand colour, wide round buttons. The picture on Welcome is the splash's: cards go round and tie into the logo. The drawing of four threads is gone. Welcome has two buttons, and a line to log in.
5. **The last step offers Google, an account, or neither**, in the first Space and, without an account, in every new one. With an account it leads to Home. Someone who came from it goes straight Home. Settings offers the same while there is no account.
6. **A draft without anyone in it belongs to nobody** once a session is over. A Wallet added from the review leads back to the review.
7. **Every form about money starts with the amount**, large and typed right there, and the name under it; the tick at the top right saves. A Budget has one sheet for making and changing it. The assets ask for what is needed and keep the rest under "More details". Assets and member cards have suggestions in setup too, and what was not taken stays a tap away.
8. **A row with `000` and Done** lies on top of the phone's number pad.
9. **The form to record has its tick at the top right**, with quick line and voice under it, and can be pulled up to the whole screen.
10. **Settings has light, dark, or as the phone**, and no switch to hide amounts: the eye on Home does that.

## Consequences
- The access token of a demo is worth its data. It always was: whoever holds it can read all of it.
- Google on the iPhone needs one OAuth client of type iOS, named in three places (spec 15). A build without it says so on the button.
- An old app against this API, or this app against an old API, signs in as before and leaves the demo behind.

## Alternatives
- Copying the data into the account: every journal, balance and idempotency key would have to be written again.
- An endpoint of its own after signing in: a failure in between would leave the user signed in without their data.
