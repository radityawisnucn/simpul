import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/allocate/domain/allocation.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';

final _timeout = DioException.connectionTimeout(
  timeout: const Duration(seconds: 1),
  requestOptions: RequestOptions(path: '/allocations'),
);

Future<void> _open(WidgetTester tester, ProviderContainer container) async {
  unawaited(container.read(routerProvider).push('/targets/new'));
  await tester.pumpAndSettle();
}

/// Name, target, a date a day or more away, the Wallet and the first amount.
Future<void> _fill(
  WidgetTester tester, {
  String account = 'a1',
  String first = '150000',
}) async {
  await enter(tester, SemanticsIds.targetNameInput, 'Liburan');
  await enter(tester, SemanticsIds.targetAmountInput, '8000000');
  await tapId(tester, SemanticsIds.targetDateButton);
  // The calendar opens in the sheet, on tomorrow.
  expect(find.byType(Dialog), findsNothing);
  final now = DateTime.now();
  final day = DateTime(now.year, now.month, now.day + 1);
  final tomorrow = byId(
    '${SemanticsIds.targetDayItem}.${DateFormat('yyyy-MM-dd').format(day)}',
  );
  // Late in the month it is in a row below the test's short screen.
  await tester.ensureVisible(tomorrow);
  await tester.pumpAndSettle();
  await tester.tap(tomorrow);
  await tester.pumpAndSettle();
  expect(tomorrow, findsNothing);
  await tapId(tester, SemanticsIds.targetAccountButton);
  await tapId(tester, '${SemanticsIds.targetAccountItem}.$account');
  await enter(tester, SemanticsIds.targetFirstInput, first);
  await tester.pumpAndSettle();
}

String _error(WidgetTester tester, String id) => tester
    .widget<Text>(find.descendant(of: byId(id), matching: find.byType(Text)))
    .data!;

void main() {
  testWidgets('the empty Target tab opens the form', (tester) async {
    final (_, container) = await signedIn(tester);
    container.read(routerProvider).go('/goals');
    await tester.pumpAndSettle();

    await tapId(tester, SemanticsIds.budgetsNewTargetButton);

    expect(byId(SemanticsIds.targetNameInput), findsOneWidget);
  });

  testWidgets('save creates the Budget, then allocates once with a key', (
    tester,
  ) async {
    final (money, container) = await signedIn(tester);
    await _open(tester, container);
    await _fill(tester);
    await tapId(tester, SemanticsIds.targetSaveButton);

    expect(money.created, hasLength(1));
    expect(money.created.single['name'], 'Liburan');
    expect(money.created.single['targetMinor'], 8000000);
    final date = money.created.single['targetDate']! as DateTime;
    expect(date.isAfter(DateTime.now()), isTrue);
    expect(money.calls, hasLength(1));
    expect(money.calls.single.method, 'allocate');
    expect(money.calls.single.args, {
      'accountId': 'a1',
      'lines': const [BudgetShare(budgetId: 'e-new', amountMinor: 150000)],
    });
    expect(byId(SemanticsIds.targetSaveButton), findsNothing);
  });

  testWidgets('nothing set aside makes the goal and moves no money', (
    tester,
  ) async {
    final (money, container) = await signedIn(tester);
    await _open(tester, container);
    await _fill(tester, first: '');
    await tapId(tester, SemanticsIds.targetSaveButton);

    expect(money.created, hasLength(1));
    expect(money.calls, isEmpty);
    expect(money.loads, 2, reason: 'the new goal shows');
    expect(byId(SemanticsIds.targetSaveButton), findsNothing);
  });

  testWidgets('a failed allocation retried keeps the Budget and the key', (
    tester,
  ) async {
    final (money, container) = await signedIn(tester);
    await _open(tester, container);
    await _fill(tester);
    money.journalError = _timeout;
    await tapId(tester, SemanticsIds.targetSaveButton);

    expect(byId(SemanticsIds.addErrorText), findsOneWidget);
    money.journalError = null;
    await tapId(tester, SemanticsIds.targetSaveButton);

    expect(money.created, hasLength(1), reason: 'never a second Budget');
    expect(money.calls, hasLength(2));
    expect(money.calls.last.key, money.calls.first.key);
    expect(money.calls.last.at, money.calls.first.at);
    expect(money.calls.last.args, money.calls.first.args);
  });

  testWidgets('a lower amount after a failed allocation keeps the Budget', (
    tester,
  ) async {
    final (money, container) = await signedIn(tester);
    await _open(tester, container);
    await _fill(tester);
    money.journalError = _timeout;
    await tapId(tester, SemanticsIds.targetSaveButton);

    money.journalError = null;
    await enter(tester, SemanticsIds.targetFirstInput, '100000');
    await tapId(tester, SemanticsIds.targetSaveButton);

    expect(money.created, hasLength(1), reason: 'no orphan, no NAME_TAKEN');
    expect(money.calls, hasLength(2));
    expect(money.calls.last.args, {
      'accountId': 'a1',
      'lines': const [BudgetShare(budgetId: 'e-new', amountMinor: 100000)],
    });
    expect(money.calls.last.key, isNot(money.calls.first.key));
  });

  testWidgets('a name in use on the server reads as a name error', (
    tester,
  ) async {
    final (money, container) = await signedIn(tester);
    await _open(tester, container);
    await _fill(tester);
    money.createError = problemError(409, 'NAME_TAKEN');
    await tapId(tester, SemanticsIds.targetSaveButton);

    expect(money.calls, isEmpty);
    expect(
      _error(tester, SemanticsIds.addErrorText),
      'Nama ini sudah dipakai.',
    );
  });

  testWidgets('more than Free Funds in the Wallet is refused', (tester) async {
    final (money, container) = await signedIn(tester);
    await _open(tester, container);
    await _fill(tester, first: '200001');
    await tapId(tester, SemanticsIds.targetSaveButton);

    expect(money.created, isEmpty);
    expect(money.calls, isEmpty);
    expect(byId(SemanticsIds.targetErrorText), findsOneWidget);
  });

  testWidgets('a name already used by a Budget is refused', (tester) async {
    final (money, container) = await signedIn(tester);
    await _open(tester, container);
    await _fill(tester);
    await enter(tester, SemanticsIds.targetNameInput, 'makan');
    await tapId(tester, SemanticsIds.targetSaveButton);

    expect(money.created, isEmpty);
    expect(
      _error(tester, SemanticsIds.targetErrorText),
      'Nama ini sudah dipakai.',
    );
  });

  testWidgets('a demo keeps the target in memory and calls nothing', (
    tester,
  ) async {
    final (money, container) = await signedIn(
      tester,
      before: (c) => c.read(sampleDataProvider.notifier).use(),
    );
    await _open(tester, container);
    await _fill(tester, account: 'Harian');
    await tapId(tester, SemanticsIds.targetSaveButton);

    expect(money.created, isEmpty);
    expect(money.calls, isEmpty);
    final view = container.read(moneyViewProvider);
    final goal = view.budgets.firstWhere((b) => b.name == 'Liburan');
    expect(goal.target, isTrue);
    expect(goal.limitMinor, 8000000);
    expect(goal.remainingMinor, 150000);
  });

  testWidgets(
    'without a budgeted Wallet a goal is made with nothing set aside',
    (tester) async {
      final money = FakeMoneyRepository(
        serverView.copyWith(wallets: [serverView.wallets.last]),
      );
      await pumpApp(
        tester,
        FakeAuthRepository()..restored = fakeSession(),
        money: money,
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      await _open(tester, container);

      expect(byId(SemanticsIds.targetNameInput), findsOneWidget);
      expect(byId(SemanticsIds.targetFirstInput), findsNothing);
    },
  );
}
