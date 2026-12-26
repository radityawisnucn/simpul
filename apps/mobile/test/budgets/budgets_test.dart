import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/envelopes.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../record/record_robot.dart';
import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

WalletView _wallet(String id, int left) => WalletView(
  id: id,
  institutionCode: id,
  institutionName: id,
  name: 'x',
  currency: 'IDR',
  budgeted: true,
  balanceMinor: left,
  freeFundsMinor: 0,
  budgets: [BudgetView(name: 'Makan', remainingMinor: left, limitMinor: 1000)],
);

void main() {
  test('a Budget sums its cells in every Wallet (BR-26)', () {
    final makan = envelopesOf(
      MoneyView(
        currency: 'IDR',
        budgets: const [],
        freeFundsMinor: 0,
        wallets: [_wallet('a', 700), _wallet('b', -200)],
      ),
    ).single;

    expect(makan.remainingMinor, 500);
    expect(makan.limitMinor, 2000);
    expect(makan.cells.map((c) => c.remainingMinor), [700, -200]);
  });

  testWidgets('from Home to the list, then one Budget', (tester) async {
    await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
    ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(sampleDataProvider.notifier).use();
    await tester.pumpAndSettle();

    await tapId(tester, SemanticsIds.homeBudgetsGroupButton);
    await tapId(tester, SemanticsIds.homeAllBudgetsButton);
    expect(
      textIn(SemanticsIds.budgetsTotalText, 'Rp 1.150.000'),
      findsOneWidget,
    );
    // Targets have their own tab.
    expect(find.text('Dana Darurat'), findsNothing);

    await tapId(tester, '${SemanticsIds.budgetsItem}.Makan');
    expect(find.text('Rp 620.000'), findsWidgets);
    expect(find.text('Rp 1.180.000'), findsOneWidget);
    expect(find.text('Jago · Harian'), findsOneWidget);
    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text('Gaji'), findsNothing);
  });

  group('a target on the detail', () {
    Future<void> openDetail(WidgetTester tester, BudgetView goal) async {
      final view = MoneyView(
        currency: 'IDR',
        budgets: [goal],
        freeFundsMinor: 0,
        wallets: [
          WalletView(
            id: 'w',
            institutionCode: 'jago',
            institutionName: 'Jago',
            name: 'Utama',
            currency: 'IDR',
            budgeted: true,
            balanceMinor: goal.remainingMinor,
            freeFundsMinor: 0,
            budgets: [goal],
          ),
        ],
      );
      await pumpApp(
        tester,
        FakeAuthRepository()..restored = fakeSession(),
        overrides: [moneyViewProvider.overrideWithValue(view)],
      );
      if (!goal.target) {
        await tapId(tester, SemanticsIds.homeBudgetsGroupButton);
      }
      await tapId(
        tester,
        goal.target
            ? SemanticsIds.navGoalsTab
            : SemanticsIds.homeAllBudgetsButton,
      );
      // The first target is open already.
      await tapId(
        tester,
        goal.target
            ? SemanticsIds.targetDetailButton
            : '${SemanticsIds.budgetsItem}.${goal.key}',
      );
    }

    testWidgets('shows progress, date and what to set aside each period', (
      tester,
    ) async {
      await openDetail(
        tester,
        BudgetView(
          name: 'Dana Darurat',
          remainingMinor: 600000,
          limitMinor: 6000000,
          target: true,
          targetDate: DateTime(2027, 12, 31),
          requiredPerPeriodMinor: 450000,
        ),
      );

      expect(
        textIn(SemanticsIds.budgetDetailProgressText, '10% terkumpul'),
        findsOneWidget,
      );
      expect(find.text('31 Desember 2027'), findsOneWidget);
      expect(
        textIn(SemanticsIds.budgetDetailNeededText, 'Rp 450.000'),
        findsOneWidget,
      );
    });

    testWidgets('a reached target says so and asks for nothing more', (
      tester,
    ) async {
      await openDetail(
        tester,
        BudgetView(
          name: 'Dana Darurat',
          remainingMinor: 6500000,
          limitMinor: 6000000,
          target: true,
          targetDate: DateTime(2027, 12, 31),
          requiredPerPeriodMinor: 0,
        ),
      );

      expect(
        textIn(SemanticsIds.budgetDetailProgressText, '100% terkumpul'),
        findsOneWidget,
      );
      expect(find.text('Target tercapai'), findsOneWidget);
      expect(byId(SemanticsIds.budgetDetailNeededText), findsNothing);
    });

    testWidgets('a target without a date has no date and no needed line', (
      tester,
    ) async {
      await openDetail(
        tester,
        const BudgetView(
          name: 'Dana Darurat',
          remainingMinor: 600000,
          limitMinor: 6000000,
          target: true,
        ),
      );

      expect(byId(SemanticsIds.budgetDetailProgressText), findsOneWidget);
      expect(find.text('Tanggal target'), findsNothing);
      expect(byId(SemanticsIds.budgetDetailNeededText), findsNothing);
    });

    testWidgets('a SAVINGS Budget without a target is not "reached"', (
      tester,
    ) async {
      await openDetail(
        tester,
        const BudgetView(
          name: 'Tabungan',
          remainingMinor: 600000,
          limitMinor: 0,
          target: true,
        ),
      );

      expect(find.text('Target tercapai'), findsNothing);
      expect(byId(SemanticsIds.budgetDetailProgressText), findsNothing);
    });

    testWidgets('a limit Budget shows no target lines', (tester) async {
      await openDetail(
        tester,
        const BudgetView(
          name: 'Makan',
          remainingMinor: 620000,
          limitMinor: 1800000,
        ),
      );

      expect(byId(SemanticsIds.budgetDetailProgressText), findsNothing);
    });
  });
}
