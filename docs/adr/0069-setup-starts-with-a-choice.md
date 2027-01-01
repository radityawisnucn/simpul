# ADR-0069: Setup starts with a choice, and ends on one screen with three ways on

Date: 2026-12-29. Status: Accepted (owner approved the list and the order in chat on 2026-12-29; what was left open is the implementer's). Changes ADR-0034 (the last step) and FR-ONB-03 (payday is asked with Budgets only). Adds D-144.

## Context
Setup asked for payday, Wallets, Pockets and Budgets, in that order, of everybody. Goals, bills, assets and member cards had to be found in the app afterwards.

## Decision
1. **The first screen asks what to set up**, as cards two to a row: Wallets (always on, the rest needs them), Budgets, Goals, Bills, Assets, Member cards. Wallets and Budgets are on at first.
2. **The order is fixed**: Wallets and their Pockets, payday and Budgets, Goals, Bills, Assets, Member cards, then the review. What was not picked is left out. Every step after Wallets can be skipped.
3. What was filled in for something that is then taken off the list waits in the draft and is not sent.
4. **Without Budgets payday is not asked**: it is the 25th of the month until the user changes it in Settings.
5. **A goal is a name and an amount to reach.** It is sent with `POST /onboarding/complete` as a SAVINGS Budget with a target and no money in it.
6. **A bill is a monthly expense** with a day and the Wallet it is paid from, without a Budget.
7. **Bills, assets and member cards are sent right after the setup is saved**, one by one, through their own endpoints: `/onboarding/complete` takes no assets or cards, and a bill there needs a Budget. A failure never undoes the setup. The last screen says how many are not saved and offers to try again; before sending again it reads the list and leaves out what is there by name, since these endpoints take no `Idempotency-Key`.
8. **How to keep it is one screen**: a picture with what was just filled in, a line with one word in the brand colour, and three cards under each other. A tap on one goes on at once; "Next" goes.
9. "Money in this month" on Home becomes "Income", because the period above it can be another one.

## Consequences
- App only: no contract change and no migration.
- Leaving the last screen while something is not saved loses it; the app has the forms for it.

## Alternatives
- Making `/onboarding/complete` take everything: one transaction, but a contract and backend change for a step most people skip.
- Asking for what is already saved towards a goal: that money sits in a Wallet, and moving it is one tap on the goal.
