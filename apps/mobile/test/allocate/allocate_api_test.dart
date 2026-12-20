import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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

String _row(String budget) => '${SemanticsIds.allocateRowInput}.$budget';

Future<FakeMoneyRepository> _open(
  WidgetTester tester, {
  String account = 'a1',
}) async {
  final (money, container) = await signedIn(tester);
  unawaited(container.read(routerProvider).push('/allocate?account=$account'));
  await tester.pumpAndSettle();
  return money;
}

Future<(FakeMoneyRepository, ProviderContainer)> _openWith(
  WidgetTester tester,
) async {
  final (money, container) = await signedIn(tester);
  unawaited(container.read(routerProvider).push('/allocate?account=a1'));
  await tester.pumpAndSettle();
  return (money, container);
}

Future<void> _fill(WidgetTester tester, String budget, String text) async {
  await tester.enterText(
    find.descendant(of: byId(_row(budget)), matching: find.byType(TextField)),
    text,
  );
  await tester.pumpAndSettle();
}

String _field(WidgetTester tester, String budget) => tester
    .widget<TextField>(
      find.descendant(of: byId(_row(budget)), matching: find.byType(TextField)),
    )
    .controller!
    .text;

void main() {
  testWidgets('save posts the lines once with the key', (tester) async {
    final money = await _open(tester);
    await _fill(tester, 'e1', '200000');
    await tapId(tester, SemanticsIds.allocateSaveButton);

    expect(money.calls, hasLength(1));
    expect(money.calls.single.method, 'allocate');
    expect(money.calls.single.args, {
      'accountId': 'a1',
      'lines': const [BudgetShare(budgetId: 'e1', amountMinor: 200000)],
    });
    expect(money.loads, 2, reason: 'the server view reloads');
    expect(byId(SemanticsIds.allocateSaveButton), findsNothing);
  });

  testWidgets('a total above Free Funds disables Save and says why', (
    tester,
  ) async {
    await _open(tester);
    await _fill(tester, 'e1', '200001');

    expect(canPress(tester, SemanticsIds.allocateSaveButton), isFalse);
    expect(find.textContaining('Rp 1'), findsWidgets);
    expect(byId(SemanticsIds.allocateErrorText), findsOneWidget);
  });

  testWidgets('nothing filled cannot save', (tester) async {
    await _open(tester);

    expect(canPress(tester, SemanticsIds.allocateSaveButton), isFalse);
  });

  testWidgets('repeat last fills the rows and skips a lost Budget', (
    tester,
  ) async {
    final money = await _open(tester);
    money.last = const [
      BudgetShare(budgetId: 'e1', amountMinor: 150000),
      BudgetShare(budgetId: 'gone', amountMinor: 10000),
    ];
    await tapId(tester, SemanticsIds.allocateRepeatButton);

    expect(_field(tester, 'e1'), '150.000');
    expect(
      find.text('Rp 50.000'),
      findsOneWidget,
      reason: 'left in Free Funds',
    );
  });

  testWidgets('repeat last with none says so', (tester) async {
    await _open(tester);
    await tapId(tester, SemanticsIds.allocateRepeatButton);

    expect(
      find.text('Belum ada pembagian sebelumnya di Wallet ini.'),
      findsOne,
    );
    expect(_field(tester, 'e1'), isEmpty);
  });

  testWidgets('fill shortfalls fills the suggested amounts', (tester) async {
    final money = await _open(tester);
    money.suggestions = const [
      Shortfall(
        budgetId: 'e1',
        suggestedMinor: 120000,
        basis: ShortfallBasis.limit,
      ),
    ];
    await tapId(tester, SemanticsIds.allocateFillButton);

    expect(_field(tester, 'e1'), '120.000');
  });

  testWidgets('a Budget that lacks something shows what it needs', (
    tester,
  ) async {
    final (money, container) = await signedIn(tester);
    money.suggestions = const [
      Shortfall(
        budgetId: 'e1',
        suggestedMinor: 120000,
        basis: ShortfallBasis.limit,
      ),
    ];
    unawaited(container.read(routerProvider).push('/allocate?account=a1'));
    await tester.pumpAndSettle();

    expect(find.text('Butuh Rp 120.000'), findsOneWidget);
  });

  testWidgets('a double tap sends one request', (tester) async {
    final money = await _open(tester);
    money.journalGate = Completer();
    await _fill(tester, 'e1', '5000');
    await tapNow(tester, SemanticsIds.allocateSaveButton);
    await tapNow(tester, SemanticsIds.allocateSaveButton);
    expect(canPress(tester, SemanticsIds.allocateSaveButton), isFalse);

    money.journalGate!.complete();
    await tester.pumpAndSettle();
    expect(money.calls, hasLength(1));
  });

  testWidgets('a retry after a failure keeps the key', (tester) async {
    final money = await _open(tester);
    money.journalError = _timeout;
    await _fill(tester, 'e1', '5000');
    await tapId(tester, SemanticsIds.allocateSaveButton);

    expect(errorText(tester), 'Gagal terhubung ke server. Coba lagi.');
    money.journalError = null;
    await tapId(tester, SemanticsIds.allocateSaveButton);
    expect(money.calls, hasLength(2));
    expect(money.calls[1].key, money.calls[0].key);
  });

  testWidgets('INSUFFICIENT_FUNDS keeps the amounts and says so', (
    tester,
  ) async {
    final money = await _open(tester);
    money.journalError = problemError(409, 'INSUFFICIENT_FUNDS');
    await _fill(tester, 'e1', '5000');
    await tapId(tester, SemanticsIds.allocateSaveButton);

    expect(errorText(tester), contains('Dana Bebas sudah tidak cukup'));
    expect(_field(tester, 'e1'), '5000');
  });

  testWidgets('only budgeted Pockets and Wallets without Pockets are offered', (
    tester,
  ) async {
    await _open(tester);
    await tapId(tester, SemanticsIds.allocateAccountButton);

    expect(byId('${SemanticsIds.addAccountOption}.a1'), findsOneWidget);
    expect(byId('${SemanticsIds.addAccountOption}.w2.p1'), findsOneWidget);
    expect(byId('${SemanticsIds.addAccountOption}.w2.p2'), findsOneWidget);
    expect(byId('${SemanticsIds.addAccountOption}.w2'), findsNothing);
    expect(byId('${SemanticsIds.addAccountOption}.t1'), findsNothing);
  });

  testWidgets('a Pocket posts as its own account', (tester) async {
    final money = await _open(tester, account: 'p1');
    await _fill(tester, 'e1', '100000');
    await tapId(tester, SemanticsIds.allocateSaveButton);

    expect(money.calls.single.args['accountId'], 'p1');
  });

  testWidgets('text that is not an amount blocks Save and says why', (
    tester,
  ) async {
    await _open(tester);
    await _fill(tester, 'e1', '12a');

    expect(canPress(tester, SemanticsIds.allocateSaveButton), isFalse);
    expect(byId(SemanticsIds.allocateErrorText), findsOneWidget);

    await _fill(tester, 'e1', '1200');
    expect(canPress(tester, SemanticsIds.allocateSaveButton), isTrue);
    expect(byId(SemanticsIds.allocateErrorText), findsNothing);
  });

  testWidgets('a number above the largest amount blocks Save', (tester) async {
    await _open(tester);
    await _fill(tester, 'e1', '9999999999999');

    expect(canPress(tester, SemanticsIds.allocateSaveButton), isFalse);
    expect(byId(SemanticsIds.allocateErrorText), findsOneWidget);
  });

  testWidgets('INSUFFICIENT_FUNDS reloads the money', (tester) async {
    final money = await _open(tester);
    money.journalError = problemError(409, 'INSUFFICIENT_FUNDS');
    await _fill(tester, 'e1', '5000');
    await tapId(tester, SemanticsIds.allocateSaveButton);

    expect(money.loads, 2);
  });

  testWidgets('a reload that drops a Budget drops its line', (tester) async {
    final (money, container) = await _openWith(tester);
    await _fill(tester, 'e1', '5000');
    final [a1, ...rest] = serverView.wallets;
    money.view = serverView.copyWith(
      wallets: [
        a1.copyWith(
          balanceMinor: a1.balanceMinor,
          freeFundsMinor: a1.freeFundsMinor,
          pockets: a1.pockets,
          budgets: const [],
        ),
        ...rest,
      ],
    );
    container.invalidate(serverMoneyProvider);
    await tester.pumpAndSettle();

    expect(byId(_row('e1')), findsNothing);
    expect(canPress(tester, SemanticsIds.allocateSaveButton), isFalse);
    expect(find.text('Rp 200.000'), findsWidgets, reason: 'left is all of it');
  });
}
