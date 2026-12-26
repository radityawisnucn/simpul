import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';

Future<void> _fill(WidgetTester tester, String id, String text) async {
  await tester.enterText(
    find.descendant(of: byId(id), matching: find.byType(TextField)),
    text,
  );
  await tester.pump();
}

const _needs = BudgetView(
  id: 'e1',
  name: 'Makan',
  remainingMinor: 300000,
  limitMinor: 300000,
  kind: 'NEEDS',
  period: 'MONTHLY',
);

const _open = BudgetView(
  id: 'e2',
  name: 'Jajan',
  remainingMinor: 50000,
  limitMinor: 50000,
  kind: 'WANTS',
  period: 'NONE',
);

final _goal = BudgetView(
  id: 'e3',
  name: 'Dana Darurat',
  remainingMinor: 1000000,
  limitMinor: 6000000,
  target: true,
  kind: 'SAVINGS',
  period: 'NONE',
  targetDate: DateTime(2030, 6, 15),
);

const _bare = BudgetView(
  id: 'e4',
  name: 'Liburan',
  remainingMinor: 0,
  limitMinor: 0,
  target: true,
  kind: 'SAVINGS',
  period: 'NONE',
);

/// Signed in, holding [budgets] in the first Wallet, in the detail of [key].
Future<FakeMoneyRepository> _show(
  WidgetTester tester,
  String key, [
  List<BudgetView> budgets = const [],
]) async {
  final (money, container) = await signedIn(tester);
  money.view = serverView.copyWith(
    budgets: budgets,
    wallets: [
      serverView.wallets.first.copyWith(
        balanceMinor: 500000,
        freeFundsMinor: 200000,
        pockets: const [],
        budgets: budgets,
      ),
    ],
  );
  container.invalidate(serverMoneyProvider);
  await tester.pumpAndSettle();
  container.read(routerProvider).go('/budgets/$key');
  await tester.pumpAndSettle();
  return money;
}

Map<String, Object?> _sent(FakeMoneyRepository money) => {
  for (final e in money.calls.single.args.entries)
    if (e.value != null) e.key: e.value,
};

Finder _inDialog(String text) => find.descendant(
  of: find.byType(AlertDialog),
  matching: find.textContaining(text),
);

void main() {
  testWidgets('the type changes with the Budget\'s own PATCH', (tester) async {
    final money = await _show(tester, 'e1', [_needs]);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetKindButton);
    await tapId(tester, '${SemanticsIds.budgetKindOption}.WANTS');

    expect(_sent(money), {'id': 'e1', 'kind': 'WANTS'});
  });

  testWidgets('savings with a target asks before it loses the target', (
    tester,
  ) async {
    final money = await _show(tester, 'e3', [_goal]);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetKindButton);
    await tapId(tester, '${SemanticsIds.budgetKindOption}.NEEDS');
    expect(_inDialog('Rp 6.000.000'), findsOneWidget);
    expect(_inDialog('15 Juni 2030'), findsOneWidget);
    await tapId(tester, SemanticsIds.budgetKindCancelButton);
    expect(money.calls, isEmpty);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetKindButton);
    await tapId(tester, '${SemanticsIds.budgetKindOption}.NEEDS');
    await tapId(tester, SemanticsIds.budgetKindConfirmButton);
    expect(_sent(money), {'id': 'e3', 'kind': 'NEEDS'});
  });

  testWidgets('a target with no date is named without one', (tester) async {
    await _show(tester, 'e3', [
      BudgetView(
        id: 'e3',
        name: 'Dana Darurat',
        remainingMinor: 1000000,
        limitMinor: 6000000,
        target: true,
        kind: 'SAVINGS',
        period: 'NONE',
      ),
    ]);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetKindButton);
    await tapId(tester, '${SemanticsIds.budgetKindOption}.NEEDS');

    expect(_inDialog('Rp 6.000.000'), findsOneWidget);
    expect(_inDialog('2030'), findsNothing);
  });

  testWidgets('savings without a target changes type without asking', (
    tester,
  ) async {
    final money = await _show(tester, 'e4', [_bare]);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetKindButton);
    await tapId(tester, '${SemanticsIds.budgetKindOption}.WANTS');

    expect(_sent(money), {'id': 'e4', 'kind': 'WANTS'});
  });

  testWidgets('a new period keeps the limit', (tester) async {
    final money = await _show(tester, 'e1', [_needs]);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetPeriodButton);
    await tapId(tester, '${SemanticsIds.budgetPeriodOption}.WEEKLY');

    expect(_sent(money), {'id': 'e1', 'period': 'WEEKLY'});
  });

  testWidgets('a Budget keeps a period: "none" is not offered', (tester) async {
    await _show(tester, 'e1', [_needs]);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetPeriodButton);

    expect(byId('${SemanticsIds.budgetPeriodOption}.WEEKLY'), findsOneWidget);
    expect(byId('${SemanticsIds.budgetPeriodOption}.NONE'), findsNothing);
  });

  testWidgets('a period for a Budget with no limit asks for the limit', (
    tester,
  ) async {
    final money = await _show(tester, 'e2', [_open]);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetPeriodButton);
    await tapId(tester, '${SemanticsIds.budgetPeriodOption}.DAILY');
    await _fill(tester, SemanticsIds.budgetLimitInput, '30000');
    await tapId(tester, SemanticsIds.budgetDialogSaveButton);

    expect(_sent(money), {'id': 'e2', 'period': 'DAILY', 'limitMinor': 30000});
  });

  testWidgets('a zero limit for that period sends nothing', (tester) async {
    final money = await _show(tester, 'e2', [_open]);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetPeriodButton);
    await tapId(tester, '${SemanticsIds.budgetPeriodOption}.DAILY');
    await _fill(tester, SemanticsIds.budgetLimitInput, '0');
    await tapId(tester, SemanticsIds.budgetDialogSaveButton);

    expect(money.calls, isEmpty);
  });

  testWidgets('the target date of a goal is picked', (tester) async {
    final money = await _show(tester, 'e3', [_goal]);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetDateButton);
    expect(find.byType(CalendarDatePicker), findsOneWidget);
    await tapId(tester, SemanticsIds.targetDateSaveButton);

    expect(_sent(money), {'id': 'e3', 'targetDate': DateTime(2030, 6, 15)});
  });

  testWidgets('a Budget with no target has no date and no period', (
    tester,
  ) async {
    await _show(tester, 'e4', [_bare]);

    await tapId(tester, SemanticsIds.budgetEditButton);
    expect(byId(SemanticsIds.budgetDateButton), findsNothing);
    expect(byId(SemanticsIds.budgetPeriodButton), findsNothing);
    expect(byId(SemanticsIds.budgetKindButton), findsOneWidget);
  });

  const messages = {
    'VERSION_CONFLICT':
        'Data ini baru diubah di tempat lain. Buka lagi, lalu coba lagi.',
    'SYSTEM_ENVELOPE': 'Dana Bebas tidak bisa diubah.',
    'VALIDATION_FAILED': 'Ada isian yang tidak valid. Periksa, lalu coba lagi.',
    'ARCHIVED': 'Wallet atau Budget ini sudah diarsipkan. Pilih yang lain.',
    'NOT_FOUND': 'Wallet atau Budget ini sudah tidak ada. Pilih yang lain.',
  };
  for (final MapEntry(:key, :value) in messages.entries) {
    testWidgets('$key says what to do', (tester) async {
      final money = await _show(tester, 'e1', [_needs]);
      money.journalError = problemError(409, key);

      await tapId(tester, SemanticsIds.budgetEditButton);
      await tapId(tester, SemanticsIds.budgetKindButton);
      await tapId(tester, '${SemanticsIds.budgetKindOption}.WANTS');

      expect(errorText(tester), value);
    });
  }

  testWidgets('a network failure says so', (tester) async {
    final money = await _show(tester, 'e1', [_needs]);
    money.journalError = Exception('offline');

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetKindButton);
    await tapId(tester, '${SemanticsIds.budgetKindOption}.WANTS');

    expect(errorText(tester), 'Gagal terhubung ke server. Coba lagi.');
  });

  testWidgets('Free Funds offers no changes', (tester) async {
    await _show(tester, 'ff', [_needs]);

    expect(byId(SemanticsIds.budgetEditButton), findsNothing);
  });

  testWidgets('the sample offers no type or period', (tester) async {
    await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    container.read(sampleDataProvider.notifier).use();
    await tester.pumpAndSettle();
    container.read(routerProvider).go('/budgets/Makan');
    await tester.pumpAndSettle();

    expect(byId(SemanticsIds.budgetDetailBackButton), findsOneWidget);
    expect(byId(SemanticsIds.budgetEditButton), findsNothing);
  });
}
