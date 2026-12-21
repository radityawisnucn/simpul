import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/money_view/envelopes.dart';
import 'package:simpul/features/money_view/money_view.dart';

void main() {
  test('a Budget passes its target date and required amount through', () {
    final goal = BudgetView(
      id: 'e3',
      name: 'Dana Darurat',
      remainingMinor: 600000,
      limitMinor: 6000000,
      target: true,
      targetDate: DateTime(2027, 6, 30),
      requiredPerPeriodMinor: 450000,
    );
    final view = MoneyView(
      currency: 'IDR',
      budgets: [goal],
      freeFundsMinor: 0,
      wallets: [
        WalletView(
          id: 'w1',
          institutionCode: 'jago',
          institutionName: 'Jago',
          name: 'Utama',
          currency: 'IDR',
          budgeted: true,
          balanceMinor: 600000,
          freeFundsMinor: 0,
          budgets: [goal],
        ),
      ],
    );
    final e = envelopesOf(view).single;
    expect(e.targetDate, DateTime(2027, 6, 30));
    expect(e.requiredPerPeriodMinor, 450000);
  });
}
