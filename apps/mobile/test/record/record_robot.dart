import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';

import '../support/pump_app.dart';

Future<void> tapId(WidgetTester tester, String id) async {
  // A field just typed in scrolls itself into view first.
  await tester.pumpAndSettle();
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

/// Presses keypad keys given apart by spaces, e.g. `25 000 + 5 000`.
Future<void> type(WidgetTester tester, String keys) async {
  for (final word in keys.split(' ')) {
    final each = word == '000' ? [word] : word.split('');
    for (final key in each) {
      await tapId(tester, '${SemanticsIds.addKeyItem}.$key');
    }
  }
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

/// Opens quick add and sends [line], which fills the entry sheet.
Future<void> quickAdd(WidgetTester tester, String line) async {
  await tapId(tester, SemanticsIds.navAddButton);
  await tapId(tester, SemanticsIds.addMenuQuickItem);
  await enter(tester, SemanticsIds.addQuickInput, line);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}
