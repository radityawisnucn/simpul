import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/setup/presentation/wallet_card.dart';

import '../support/pump_app.dart';
import 'record_robot.dart';
import 'server_fixture.dart';

String _option(String key) => '${SemanticsIds.addAccountOption}.$key';

void main() {
  testWidgets('recording: the panel opens under the Wallet, in groups', (
    tester,
  ) async {
    await signedIn(tester);
    await openPath(tester, '/add');
    await tapId(tester, SemanticsIds.addAccountButton);

    // Of the fixture: two bank accounts and cash.
    expect(find.text('Bank'), findsOneWidget);
    // Its plain card says so too.
    expect(find.text('Tunai'), findsNWidgets(2));
    expect(find.text('E-wallet'), findsNothing);
    expect(find.byType(PopupMenuItem<Object>), findsNothing);
    // The last of the pills, which wrap in the wide test font.
    final pill = tester.getRect(byId(SemanticsIds.addBudgetButton));
    expect(
      tester.getTopLeft(find.text('Bank')).dy,
      inInclusiveRange(pill.bottom, pill.bottom + 40),
    );
    // The keypad makes room and comes back.
    expect(byId('${SemanticsIds.addKeyItem}.5'), findsNothing);
    await tapId(tester, SemanticsIds.addAccountButton);
    expect(byId('${SemanticsIds.addKeyItem}.5'), findsOneWidget);
  });

  testWidgets('a choice is a card, a name and its balance under it', (
    tester,
  ) async {
    await signedIn(tester);
    await openPath(tester, '/add');
    await tapId(tester, SemanticsIds.addAccountButton);
    final row = byId(_option('a1'));
    final name = tester.getRect(
      find.descendant(of: row, matching: find.textContaining('·')),
    );
    final balance = tester.getRect(
      find.descendant(of: row, matching: find.textContaining('Saldo Rp')),
    );
    expect(balance.top, greaterThanOrEqualTo(name.bottom - 1));
    expect(balance.left, name.left);
    expect(
      find.descendant(of: row, matching: find.byType(WalletSwatch)),
      findsOneWidget,
    );
  });

  testWidgets('a bill opens it in the form, not over it', (tester) async {
    await signedIn(tester);
    await openPath(tester, '/bills/new');
    double gap() =>
        tester.getTopLeft(byId(SemanticsIds.billFormCycleButton)).dy -
        tester.getTopLeft(byId(SemanticsIds.billFormWalletButton)).dy;
    final closed = gap();
    await tapId(tester, SemanticsIds.billFormWalletButton);
    expect(
      gap(),
      greaterThan(closed + 100),
      reason: 'the rest of the form moves down',
    );
    await tapId(tester, '${SemanticsIds.billFormWalletItem}.a1');
    expect(gap(), closed);
  });

  testWidgets('it fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await signedIn(tester);
    await openPath(tester, '/add');
    await tapId(tester, SemanticsIds.addAccountButton);
    expect(tester.takeException(), isNull);
  });
}
