import '../../money_view/money_view.dart';
import '../../setup/domain/money.dart';
import '../../setup/domain/setup_draft.dart' show maxNameLength;
import 'goal_parts.dart';

enum TargetError {
  name,
  nameTaken,
  target,
  parts,
  partsOver,
  date,
  account,
  amount,
  over,
}

/// "Target baru": a savings Budget and, when the user wants, the first money
/// set aside for it.
class TargetForm {
  const TargetForm({
    required this.name,
    required this.targetMinor,
    required this.targetDate,
    required this.accountKey,
    required this.amountMinor,
    this.parts = const [],
  });

  final String name;
  final int? targetMinor;
  final DateTime? targetDate;

  /// The Pocket id, or the Wallet id when it has no Pockets.
  final String? accountKey;
  final int? amountMinor;

  /// The plan of the goal (BR-53), without the rows left empty.
  final List<GoalPart> parts;

  /// Value-equal while the form is: one attempt, one key.
  Object get request => (budget, accountKey, amountMinor);

  /// What the Budget is: a retry after a failed allocation keeps it even when
  /// the first amount changes.
  Object get budget => (name.trim(), targetMinor, targetDate, parts.join('|'));

  /// What is wrong, in the order the form is read. [takenNames] are the
  /// names of the active Budgets and of Free Funds.
  Set<TargetError> validate({
    required DateTime today,
    required int freeFundsMinor,
    required Set<String> takenNames,
  }) {
    final trimmed = name.trim();
    final date = targetDate;
    final target = targetMinor;
    final amount = amountMinor;
    return {
      if (trimmed.isEmpty || trimmed.length > maxNameLength) TargetError.name,
      if (takenNames.any((n) => n.toLowerCase() == trimmed.toLowerCase()))
        TargetError.nameTaken,
      if (target == null || target <= 0 || target > maxAmountMinor)
        TargetError.target,
      if (!partsComplete(parts))
        TargetError.parts
      else if (target != null && partsTotal(parts) > target)
        TargetError.partsOver,
      if (date == null || !date.isAfter(today)) TargetError.date,
      if (amount == null || amount < 0)
        TargetError.amount
      else if (amount > 0 && accountKey == null)
        TargetError.account
      else if (amount > freeFundsMinor)
        TargetError.over,
    };
  }
}
