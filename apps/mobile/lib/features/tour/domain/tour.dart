/// The three tour steps of FR-ONB-15, in order.
enum TourStep { record, budgets, bills }

/// The steps worth showing: one with nothing to show is left out (ADR-0018 R4),
/// and without a Wallet there is nothing to tour.
List<TourStep> tourStepsFor({
  required bool hasWallets,
  required bool hasBudgets,
  required bool hasBills,
}) => [
  if (hasWallets) ...[
    TourStep.record,
    if (hasBudgets) TourStep.budgets,
    if (hasBills) TourStep.bills,
  ],
];
