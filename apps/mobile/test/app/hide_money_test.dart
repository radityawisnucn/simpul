import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/setup/domain/money.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/pump_app.dart';

/// Any amount in rupiah on screen, rich text included.
Finder _amounts() => find.byWidgetPredicate(
  (w) =>
      w is Text &&
      RegExp(r'Rp ?\d').hasMatch(w.data ?? w.textSpan?.toPlainText() ?? ''),
);

void main() {
  tearDown(() => moneyHidden = false);

  test('a hidden amount gives away neither its size nor its digits', () {
    moneyHidden = true;
    expect(formatMoney(5, 'IDR', 'id'), 'Rp ••••');
    expect(formatMoney(999999999, 'IDR', 'id'), 'Rp ••••');
    expect(formatMoney(-1050, 'USD', 'en'), r'-$••••');
    expect(exactMoney(-1050, 'USD', 'en'), r'-$10.50');
  });

  testWidgets('the eye on Home hides every page and shows them again', (
    tester,
  ) async {
    await signedIn(tester);
    expect(_amounts(), findsWidgets);

    await tapId(tester, SemanticsIds.homeHideButton);
    expect(textIn(SemanticsIds.homeTotalText, 'Rp ••••'), findsOneWidget);
    expect(_amounts(), findsNothing);
    for (final tab in [
      SemanticsIds.navWalletTab,
      SemanticsIds.navActivityTab,
      SemanticsIds.navGoalsTab,
    ]) {
      await tapId(tester, tab);
      expect(_amounts(), findsNothing, reason: tab);
    }
    for (final path in ['/overview', '/bills', '/budgets', '/wallet/assets']) {
      await openPath(tester, path);
      expect(_amounts(), findsNothing, reason: path);
    }

    await openPath(tester, '/home');
    await tapId(tester, SemanticsIds.homeHideButton);
    expect(_amounts(), findsWidgets);
  });

  testWidgets('what is typed stays readable, the balance beside it not', (
    tester,
  ) async {
    await signedIn(tester);
    await tapId(tester, SemanticsIds.homeHideButton);
    await openPath(tester, '/add');
    await tapId(tester, '${SemanticsIds.addKeyItem}.2');
    await tapId(tester, '${SemanticsIds.addKeyItem}.5');

    expect(find.text('Rp 25'), findsOneWidget);
    expect(find.textContaining('Rp ••••'), findsWidgets);
  });

  testWidgets('the switch is in Settings too', (tester) async {
    await signedIn(tester);
    await openPath(tester, '/settings');
    await tapId(tester, SemanticsIds.settingsHideSwitch);
    await openPath(tester, '/home');

    expect(textIn(SemanticsIds.homeTotalText, 'Rp ••••'), findsOneWidget);
  });
}
