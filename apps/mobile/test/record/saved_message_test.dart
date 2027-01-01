import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';
import 'record_robot.dart';
import 'server_fixture.dart';

Future<FakeMoneyRepository> _saved(
  WidgetTester tester, {
  bool overspent = false,
}) async {
  stillMotion(tester);
  final (money, _) = await signedIn(tester);
  money.overspent = overspent;
  await tapId(tester, SemanticsIds.navAddButton);
  await tapId(tester, SemanticsIds.addMenuManualItem);
  await tapId(tester, SemanticsIds.addBudgetButton);
  await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');
  await type(tester, '5 000');
  await tapId(tester, SemanticsIds.addSaveButton);
  return money;
}

void main() {
  testWidgets('what was just saved can be undone', (tester) async {
    final money = await _saved(tester);
    final loads = money.loads;
    await tapId(tester, SemanticsIds.savedUndoButton);

    expect(money.calls.last.method, 'reverse');
    expect(money.calls.last.args['id'], 'j-1');
    expect(find.text('Sudah diurungkan'), findsOneWidget);
    expect(byId(SemanticsIds.savedUndoButton), findsNothing);
    expect(money.loads, greaterThan(loads));
  });

  testWidgets('a lost connection offers it again under the same key', (
    tester,
  ) async {
    final money = await _saved(tester);
    money.journalError = DioException.connectionError(
      requestOptions: RequestOptions(),
      reason: 'offline',
    );
    await tapId(tester, SemanticsIds.savedUndoButton);
    expect(find.textContaining('Belum bisa diurungkan.'), findsOneWidget);

    money.journalError = null;
    await tapId(tester, SemanticsIds.savedUndoButton);
    expect(find.text('Sudah diurungkan'), findsOneWidget);
    expect(money.calls[1].key, money.calls[2].key);
    expect(money.calls, hasLength(3));
  });

  testWidgets('a refusal says why and offers nothing', (tester) async {
    final money = await _saved(tester);
    money.journalError = problemError(409, 'INSUFFICIENT_FUNDS');
    await tapId(tester, SemanticsIds.savedUndoButton);
    expect(find.textContaining('Tidak bisa diurungkan.'), findsOneWidget);
    expect(byId(SemanticsIds.savedUndoButton), findsNothing);
  });

  testWidgets('an overspent Budget leads to where it can be covered', (
    tester,
  ) async {
    await _saved(tester, overspent: true);
    expect(byId(SemanticsIds.savedUndoButton), findsOneWidget);
    await tapId(tester, SemanticsIds.savedNextButton);
    expect(byId(SemanticsIds.budgetDetailBackButton), findsOneWidget);
    expect(find.widgetWithText(Row, 'Makan'), findsWidgets);
  });

  testWidgets('a transfer can be undone too', (tester) async {
    stillMotion(tester);
    final (money, _) = await signedIn(tester);
    await openPath(tester, '/transfer');
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.transferReviewButton);
    await swipeId(tester, SemanticsIds.transferConfirmButton);
    await tapId(tester, SemanticsIds.savedUndoButton);
    expect(money.calls.map((c) => c.method).last, 'reverse');
  });
}
