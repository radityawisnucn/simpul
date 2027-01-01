# ADR-0075: A line fills the form it stands under, and pages that show they load

Date: 2026-12-31. Status: Accepted (owner's requests in chat on 2026-12-31 after trying ADR-0074 on an iPhone; numbers, words and mechanics are the implementer's). Changes ADR-0031, ADR-0041, ADR-0050, ADR-0067, ADR-0070, ADR-0071 and ADR-0073. Adds D-150.

## Context
The quick line and voice were sheets of their own that looked unlike the form, and only said what they understood once they were closed. The line knew one amount, two days and names in the app's language. The entry sheet opened with the last row of its keypad under the home indicator, and lost more of it when a category showed its parts. The list on Home stopped at its first page when a reload dropped the page that was asked for. A deposit opened Flutter's own date dialog. A ring of one part was drawn half as thick as one of several.

## Decision
1. **Quick line and voice are the entry form**, with the line in the place of the keypad. Every letter or word heard fills the form above it; a word taken out is out of the form too, and what is changed by hand holds. What is said goes on from what was typed. What was understood stands out in the line. One button goes to the keypad and back.
2. **The line understands more** (BR-47): sums, days, numbers in words, some slang, and names in Indonesian and English at once. A shop or thing picks the category when none is named. Words for money that comes in make it income until the user picks a kind. Nothing is saved by itself.
3. **The example is made of the user's own Wallet and Budget** and has everything in it. A tap fills it in.
4. **The entry sheet is as high as its keypad needs**: home indicator included, more when something opens in it, and up with the keyboard.
5. **Transactions come 25 at a time** behind a bar, then a skeleton, 700 ms at least; days that arrive fade in. Home ends at 75 rows. It asks again for a page that a reload dropped.
6. **One calendar everywhere.** The name of the month opens the months of a year, for a day far away. Goals and deposits use it too.
7. **A ring of one part is as thick as any other**, and a short amount in it no larger than a long one.
8. **Stocks keep a typed price; 130 more are known by name.** Looked at again: Twelve Data's free plan is for personal or internal use and may not be shown to others, Finnhub's terms say the same, Sectors has no API on its free plan, and stockprices.dev refuses automated reading.

## Consequences
- A page that is there at once still takes 700 ms.
- Guesses can be wrong: "roti" is a snack. They show on the form before anything is saved.
- "100/4" is a sum. A date with a slash needs "tanggal" before it.

## Alternatives
- A preview under the old quick sheet: the form drawn twice.
- A language model for the line: a server, a cost per line, and what people buy leaving the phone.
