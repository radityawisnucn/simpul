import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';

import '../support/pump_app.dart';

/// The calculator lies over a new entry until it is told to go.
Future<void> closeCalculator(WidgetTester tester) async {
  final done = byId(SemanticsIds.calcDoneButton);
  if (done.evaluate().isEmpty) return;
  await tester.tap(done);
  await tester.pumpAndSettle();
}

Future<void> tapId(WidgetTester tester, String id) async {
  // A field just typed in scrolls itself into view first.
  await tester.pumpAndSettle();
  if (!id.startsWith('calc.') && !id.startsWith(SemanticsIds.addKeyItem)) {
    await closeCalculator(tester);
  }
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

/// A screen that holds a whole list: rows further down are not built yet.
void tallScreen(WidgetTester tester, {double height = 2400}) {
  tester.view.physicalSize = Size(800, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Presses calculator keys given apart by spaces, e.g. `25 000 + 5 000`, and
/// closes it. Opens it on the amount when it is not there yet.
Future<void> type(WidgetTester tester, String keys) async {
  await tester.pumpAndSettle();
  if (byId(SemanticsIds.calcDoneButton).evaluate().isEmpty) {
    await tapId(
      tester,
      byId(SemanticsIds.addAmountText).evaluate().isNotEmpty
          ? SemanticsIds.addAmountText
          : SemanticsIds.transferAmountOutButton,
    );
  }
  for (final word in keys.split(' ')) {
    final each = word == '000' || word == 'back' ? [word] : word.split('');
    for (final key in each) {
      await tapId(tester, '${SemanticsIds.addKeyItem}.$key');
    }
  }
  await tapId(tester, SemanticsIds.calcDoneButton);
}

/// Opens the row [button] and picks [option] from what it offers.
Future<void> pickId(WidgetTester tester, String button, String option) async {
  await tapId(tester, button);
  await tapId(tester, option);
}

/// Drags the knob of the swipe tagged [id] to its end.
Future<void> swipeId(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.dragFrom(
    tester.getTopLeft(byId(id)) + const Offset(30, 30),
    const Offset(600, 0),
  );
  await tester.pumpAndSettle();
}

/// Whether the choice tagged [id] is marked as the selected one.
bool isSelected(WidgetTester tester, String id) =>
    tester
        .widgetList<Semantics>(find.byType(Semantics))
        .firstWhere((s) => s.properties.identifier == id)
        .properties
        .selected ??
    false;

/// Opens the form, and there a typed [line] that fills it.
Future<void> quickAdd(WidgetTester tester, String line) async {
  await tapId(tester, SemanticsIds.navAddButton);
  await tapId(tester, SemanticsIds.addQuickButton);
  await enter(tester, SemanticsIds.addQuickInput, line);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}
