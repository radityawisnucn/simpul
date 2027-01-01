# TKT-52 feedback round: implementation plan

**Goal:** the owner's feedback of 2026-12-26 on Bills, page headers, the streak, changing amounts and loading, as a stack of small pull requests on the branch of PR #74.

**Constraints:** app only (no contract change, no migration, no new dependency); every new control has a `SemanticsIds` identifier; strings in `app_id.arb` and `app_en.arb`; no edit of `tokens.dart`; failing test first; `make lint` and the full `flutter test` pass on every branch.

| # | Branch | ADR | What | Main files | Tests that prove it |
| --- | --- | --- | --- | --- | --- |
| 1 | `tkt-52-bills-day-select` | 0051 | a tap on a day or a drag over days filters the list; paid is said in words | `bill_calendar.dart`, `bills_screen.dart`, `bill_mark.dart`, `bill_sheets.dart` | tap selects and opens nothing; second tap and clear show all; drag 1 to 5; vertical drag scrolls; semantic taps span two days; no tick |
| 2 | `tkt-52-bill-icons` | 0052 | an icon per bill: brand mark, thing, letter | `bill_icon.dart`, `brand_marks.dart`, `svg_path.dart` | name to icon table; letters inside other words do not match; every path parses |
| 3 | `tkt-52-bill-form-full-height` | 0053 | bill form at full height, Budget above the due date | `sheet.dart`, `bill_form_screen.dart`, `router.dart` | top of the sheet is the same before and after the calendar opens and the kind changes; field order |
| 4 | `tkt-52-page-headers` | 0054 | title beside the back button, rounded boxes in the accent, the eye at the far right | `simpul_page.dart`, `check_card.dart`, `wallet_screen.dart` | title and back button share a row; the eye does not move with the currency |
| 5 | `tkt-52-streak-flame` | 0055 | flames that grow with the streak | `streak_level.dart`, `flame.dart`, `streak_screen.dart`, `streak_chip.dart` | level at each edge; days to the next |
| 6 | `tkt-52-rolling-amounts` | 0056 | amounts roll when the currency changes | `rolling_text.dart`, `joined_group.dart`, Home, Wallet, Assets | in between frames, reduced motion, hidden amounts |
| 7 | `tkt-52-skeletons` | 0057 | skeletons, and "try again" after 7 s | `skeleton.dart` and the screens with a first load | 7 s gives the message, retry shows the skeleton again, a reload over data stays quiet |

## Review focus

- A drag that starts on a day and goes down must scroll the page.
- A selected day whose bill is then paid or deleted: the list says there is nothing, it does not crash.
- "Kosmetik" is not rent and "Mainan" is not XL: names match whole words.
- Large text (2x) in the one-row header: the title wraps or shrinks, the actions stay on screen.
- Data that arrives after the 7 seconds replaces the message without a tap.
