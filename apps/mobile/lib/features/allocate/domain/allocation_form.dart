import 'allocation.dart';

/// The API takes at most this many lines in one allocation.
const maxAllocationLines = 30;

enum AllocationError { invalid, over, tooMany }

/// The amounts typed per Budget against the Free Funds of one account.
class AllocationForm {
  const AllocationForm({
    required this.freeMinor,
    this.amounts = const {},
    this.invalid = const {},
  });

  final int freeMinor;

  /// Budget id to amount; never holds a zero.
  final Map<String, int> amounts;

  /// Budgets whose text is not an amount; they hold no line until fixed.
  final Set<String> invalid;

  int get totalMinor => amounts.values.fold(0, (sum, a) => sum + a);

  int get leftMinor => freeMinor - totalMinor;

  AllocationError? get error {
    if (invalid.isNotEmpty) return AllocationError.invalid;
    if (amounts.length > maxAllocationLines) return AllocationError.tooMany;
    return leftMinor < 0 ? AllocationError.over : null;
  }

  bool get canSave => amounts.isNotEmpty && error == null;

  /// By Budget id, so the same amounts always make the same request.
  List<BudgetShare> get lines => [
    for (final id in amounts.keys.toList()..sort())
      BudgetShare(budgetId: id, amountMinor: amounts[id]!),
  ];

  /// What makes two saves the same request: the account and the lines.
  String requestKey(String accountId) =>
      '$accountId|${[for (final l in lines) '${l.budgetId}:${l.amountMinor}'].join(',')}';

  /// A null or zero [amountMinor] removes the line.
  AllocationForm set(String budgetId, int? amountMinor) {
    final next = {...amounts};
    if (amountMinor == null || amountMinor == 0) {
      next.remove(budgetId);
    } else {
      next[budgetId] = amountMinor;
    }
    return AllocationForm(
      freeMinor: freeMinor,
      amounts: next,
      invalid: {...invalid}..remove(budgetId),
    );
  }

  AllocationForm markInvalid(String budgetId) => AllocationForm(
    freeMinor: freeMinor,
    amounts: {...amounts}..remove(budgetId),
    invalid: {...invalid, budgetId},
  );

  AllocationForm replace(Iterable<BudgetShare> shares) => AllocationForm(
    freeMinor: freeMinor,
    amounts: {
      for (final s in shares)
        if (s.amountMinor > 0) s.budgetId: s.amountMinor,
    },
  );
}
