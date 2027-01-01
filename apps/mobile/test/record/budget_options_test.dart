import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/record/presentation/accounts.dart';
import 'package:simpul/l10n/gen/app_localizations_id.dart';

BudgetView _budget(String id, int left, {bool goal = false}) => BudgetView(
  id: id,
  name: id,
  remainingMinor: left,
  limitMinor: 100,
  target: goal,
);

void main() {
  test('Free Funds, then Budgets with money here, empty ones, goals', () {
    final options = budgetOptions(AppLocalizationsId(), (
      walletId: 'w',
      pocket: null,
      label: 'Jago',
      currency: 'IDR',
      budgeted: true,
      balanceMinor: 1000,
      freeFundsMinor: 0,
      budgets: [
        _budget('empty', 0),
        _budget('trip', 500, goal: true),
        _budget('food', 300),
        _budget('empty2', 0),
        _budget('over', -20),
        _budget('house', 0, goal: true),
      ],
    ));
    expect(
      [for (final o in options) o.result.budget],
      [null, 'food', 'over', 'empty', 'empty2', 'trip', 'house'],
    );
    expect(
      [for (final o in options) o.group],
      [null, null, null, null, null, 'Target', 'Target'],
    );
  });
}
