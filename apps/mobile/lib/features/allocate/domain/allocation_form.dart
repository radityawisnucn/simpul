import 'allocation.dart';

/// The API takes at most this many lines in one allocation.
const maxAllocationLines = 30;

enum AllocationError { over, tooMany }

/// The amounts typed per Budget against the Free Funds of one account.
class AllocationForm {
  const AllocationForm({required this.freeMinor, this.amounts = const {}});

  final int freeMinor;

  /// Budget id to amount; never holds a zero.
  final Map<String, int> amounts;

  int get totalMinor => amounts.values.fold(0, (sum, a) => sum + a);

  int get leftMinor => freeMinor - totalMinor;

  AllocationError? get error {
    if (amounts.length > maxAllocationLines) return AllocationError.tooMany;
    return leftMinor < 0 ? AllocationError.over : null;
  }

  bool get canSave => amounts.isNotEmpty && error == null;

  List<BudgetShare> get lines => [
    for (final e in amounts.entries)
      BudgetShare(budgetId: e.key, amountMinor: e.value),
  ];

  /// A null or zero [amountMinor] removes the line.
  AllocationForm set(String budgetId, int? amountMinor) {
    final next = {...amounts};
    if (amountMinor == null || amountMinor == 0) {
      next.remove(budgetId);
    } else {
      next[budgetId] = amountMinor;
    }
    return AllocationForm(freeMinor: freeMinor, amounts: next);
  }

  AllocationForm replace(Iterable<BudgetShare> shares) => AllocationForm(
    freeMinor: freeMinor,
    amounts: {
      for (final s in shares)
        if (s.amountMinor > 0) s.budgetId: s.amountMinor,
    },
  );
}
