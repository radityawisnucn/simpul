/// The tour steps of FR-ONB-15, in order. [targets] is the fourth, only for
/// a user who has a savings target (D-91).
enum TourStep { record, budgets, targets, bills }

/// The steps worth showing: one with nothing to show is left out (ADR-0018 R4),
/// and without a Wallet there is nothing to tour.
List<TourStep> tourStepsFor({
  required bool hasWallets,
  required bool hasBudgets,
  required bool hasBills,
  bool hasTargets = false,
}) => [
  if (hasWallets) ...[
    TourStep.record,
    if (hasBudgets) TourStep.budgets,
    if (hasTargets) TourStep.targets,
    if (hasBills) TourStep.bills,
  ],
];
