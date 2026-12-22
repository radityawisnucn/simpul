import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';

import '../support/pump_app.dart';
import 'record_robot.dart';
import 'server_fixture.dart';

final _view = serverView.copyWith(
  wallets: [
    ...serverView.wallets,
    const WalletView(
      id: 'g1',
      institutionCode: 'cash',
      institutionName: 'Gopay',
      name: 'Dompet',
      currency: 'IDR',
      budgeted: false,
      balanceMinor: 900000,
      freeFundsMinor: 0,
    ),
  ],
);

Future<void> _fill(WidgetTester tester, String line) async {
  await enter(tester, SemanticsIds.addQuickInput, line);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

String _note(WidgetTester tester) => tester
    .widget<TextField>(
      find.descendant(
        of: byId(SemanticsIds.addNoteInput),
        matching: find.byType(TextField),
      ),
    )
    .controller!
    .text;

void main() {
  testWidgets('one line fills the form and saves nothing', (tester) async {
    final (money, _) = await signedIn(tester, view: _view);
    await tapId(tester, SemanticsIds.navAddButton);
    await _fill(tester, 'kopi 25k gopay kemarin');

    expect(textIn(SemanticsIds.addAmountText, 'Rp 25.000'), findsOneWidget);
    expect(
      textIn(SemanticsIds.addAccountButton, 'Gopay · Dompet'),
      findsOneWidget,
    );
    expect(textIn(SemanticsIds.addDayChip, 'Kemarin'), findsOneWidget);
    expect(_note(tester), 'kopi');
    expect(money.calls, isEmpty);

    await tapId(tester, SemanticsIds.addSaveButton);
    final call = money.calls.single;
    expect(call.args['accountId'], 'g1');
    expect(call.args['amountMinor'], 25000);
    expect(call.args['note'], 'kopi');
    final now = DateTime.now();
    expect(
      call.at.difference(now).inHours,
      inInclusiveRange(-24, -23),
      reason: 'a day back from the moment of saving',
    );
  });

  testWidgets('what the line does not name stays; income stays', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester, view: _view);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addAccountButton);
    await tapId(tester, '${SemanticsIds.addAccountOption}.w2.p1');
    await tapId(tester, '${SemanticsIds.addKindItem}.income');
    await _fill(tester, 'gaji 5jt');

    expect(textIn(SemanticsIds.addAmountText, 'Rp 5.000.000'), findsOneWidget);
    expect(
      textIn(SemanticsIds.addAccountButton, 'BCA · Harian'),
      findsOneWidget,
    );
    expect(byId(SemanticsIds.addDayChip), findsNothing);
    expect(_note(tester), 'gaji');
    await tapId(tester, SemanticsIds.addSaveButton);
    expect(money.calls.single.method, 'income');
  });

  testWidgets('a Budget name picks the Budget', (tester) async {
    await signedIn(tester, view: _view);
    await tapId(tester, SemanticsIds.navAddButton);
    await _fill(tester, 'makan 10rb');

    expect(textIn(SemanticsIds.addBudgetButton, 'Makan'), findsOneWidget);
    expect(_note(tester), isEmpty);
  });

  testWidgets('the day chip returns to today; a line can say so', (
    tester,
  ) async {
    await signedIn(tester, view: _view);
    await tapId(tester, SemanticsIds.navAddButton);
    await _fill(tester, 'kopi kemarin');
    await tapId(tester, SemanticsIds.addDayChip);
    expect(byId(SemanticsIds.addDayChip), findsNothing);

    await _fill(tester, 'kopi kemarin');
    await _fill(tester, 'teh hari ini');
    expect(byId(SemanticsIds.addDayChip), findsNothing);
  });

  testWidgets('says only the first line is read', (tester) async {
    await signedIn(tester, view: _view);
    await tapId(tester, SemanticsIds.navAddButton);

    expect(find.textContaining('baris pertama'), findsOneWidget);
  });
}
