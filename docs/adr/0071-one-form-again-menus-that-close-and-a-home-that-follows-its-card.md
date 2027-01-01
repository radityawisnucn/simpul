# ADR-0071: One form again, menus that close, and a Home that follows its card

Date: 2026-12-29. Status: Accepted (owner's requests in chat on 2026-12-29, after trying ADR-0067 and ADR-0070 on an iPhone; Worthful W36, W51 and W53 in the FigCraft file are the references; numbers and mechanics are the implementer's). Changes ADR-0031 (iOS), ADR-0067 and ADR-0070 (items 6 and 8). Adds D-146.

## Decision
1. **The form to record is the one from before ADR-0067**: amount, note, pills, categories, the keypad on the same sheet, Save at the foot. The stacked calculator and the tick in its header are gone.
2. **Changing a transaction is that same form**, filled with it. The detail stays a card of rows with a pencil.
3. **The card of Add** looks like Worthful's: by hand, quick line, voice; under a line, bill and asset. While it is open the bead of the bar is under Add.
4. **Voice works on the iPhone too**, with Apple's recogniser behind the channel Android uses. It stays on the phone where the phone can do that. The phone asks for the microphone and for speech recognition the first time.
5. **Every dropdown closes the way it opened** (240 ms in, 200 ms out). Material's own fades only in its last moment. Every card that opens something gives way under the finger.
6. **The cards of Home change while their sheet is open.** Home scrolls them above the sheet, which hardly dims the page, and back afterwards.
7. **The transactions on Home are of the active card**, two weeks or 20 rows at first, 20 more on the way down, 60 at most. After that a line leads to Activity.
8. **Activity follows the active card**, as it follows the days. A Wallet picked on Activity holds until the card on Home changes.
9. **Activity asks for 20 journals at a time**, from the first page on. It showed the 50 that came with the balances at once. A day that may have rows still to come shows no total.

## Consequences
- What is recorded on another Wallet is not in the list of Home until that card, or all of them, is picked.
- Activity waits for a page of its own the first time it opens.
