# Member card in place: implementation plan

> Executed natively in one session with `executing-plans` discipline: test first, one commit per task.

**Goal:** a member card opens where it lies, turns over to its code, fills the screen, and its number is copied with one tap.
**Architecture:** `MemberDeck` (new, `card_deck.dart`) owns which card is open and which side shows; `MemberCards` and `CardsScreen` give it groups of cards. It replaces `CardStack` and `CardDetailScreen`. `CardCodePage` (new, `card_code_page.dart`) is the full-screen code.
**Spec:** `docs/adr/0078-a-member-card-opens-where-it-lies.md`, FR-CRD-04, FR-CRD-07.

## Review focus
- Tab left with a card open: brightness is restored, and raised again on return.
- The open card is deleted or disappears on a reload: the stack is back.
- A number the format cannot draw: the back and full screen say so, no crash.
- Text at 200% on 320 x 568 and a QR code: no overflow.
- Reduce Motion: no animation, same result.

## Tasks
1. **Open in place** (`card_deck.dart`, `member_cards.dart`, `cards_screen.dart`, router, delete `card_detail_screen.dart`). `MemberDeck({required String idPrefix, required List<CardGroup> groups, Widget? top, Widget? bottom, String? open})`. Tests: others fold away, the arrow and system back close, `/cards/:id` opens that card, grouped view too.
2. **Turn over and copy.** Tests: the code is absent on the front, present after a second tap, gone after a third; copy beside the number.
3. **Full screen** (`card_code_page.dart`). Tests: opens, copies, closes back to the open card.
4. **Brightness** follows the code, not the card. Tests: front none, back raises, tab change restores.
5. Spec 02, 12, 18, and `make spec`.
