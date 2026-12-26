import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the bar switches tabs and Add opens above them', (tester) async {
    await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());

    await _tap(tester, SemanticsIds.navGoalsTab);
    expect(byId(SemanticsIds.goalsEmptyText), findsOneWidget);

    await _tap(tester, SemanticsIds.navAddButton);

    await _tap(tester, SemanticsIds.addMenuManualItem);
    expect(byId(SemanticsIds.addBackButton), findsOneWidget);
    await _tap(tester, SemanticsIds.addBackButton);
    expect(byId(SemanticsIds.goalsEmptyText), findsOneWidget);

    await _tap(tester, SemanticsIds.navHomeTab);
    expect(byId(SemanticsIds.goalsEmptyText), findsNothing);
  });

  testWidgets('a recurring bill can be added from the menu', (tester) async {
    await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());

    await _tap(tester, SemanticsIds.navAddButton);
    await _tap(tester, SemanticsIds.addMenuBillItem);

    expect(byId(SemanticsIds.billFormNameInput), findsOneWidget);
  });

  testWidgets('the bead slides to the tab that was picked', (tester) async {
    await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
    double bead() => tester
        .getCenter(
          find.descendant(
            of: find.byType(AnimatedPositioned),
            matching: find.byType(DecoratedBox),
          ),
        )
        .dx;
    double tab(String id) => tester.getCenter(byId(id)).dx;

    expect(bead(), closeTo(tab(SemanticsIds.navHomeTab), 1));
    await tester.tap(byId(SemanticsIds.navGoalsTab));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(bead(), greaterThan(tab(SemanticsIds.navHomeTab) + 5));
    expect(bead(), lessThan(tab(SemanticsIds.navGoalsTab) - 5));
    await tester.pumpAndSettle();
    expect(bead(), closeTo(tab(SemanticsIds.navGoalsTab), 1));
  });
}
