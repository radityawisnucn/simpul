/// One Budget's share of an allocation.
class BudgetShare {
  const BudgetShare({required this.budgetId, required this.amountMinor});

  final String budgetId;
  final int amountMinor;

  @override
  bool operator ==(Object other) =>
      other is BudgetShare &&
      other.budgetId == budgetId &&
      other.amountMinor == amountMinor;

  @override
  int get hashCode => Object.hash(budgetId, amountMinor);
}

/// [limit] is what the Budget may still spend in its window; [target] is the
/// savings contribution per income period.
enum ShortfallBasis { limit, target }

/// What a Budget lacks on an account, as the server suggests it.
class Shortfall {
  const Shortfall({
    required this.budgetId,
    required this.suggestedMinor,
    required this.basis,
  });

  final String budgetId;
  final int suggestedMinor;
  final ShortfallBasis basis;

  @override
  bool operator ==(Object other) =>
      other is Shortfall &&
      other.budgetId == budgetId &&
      other.suggestedMinor == suggestedMinor &&
      other.basis == basis;

  @override
  int get hashCode => Object.hash(budgetId, suggestedMinor, basis);
}
