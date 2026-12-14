import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';

import '../support/pump_app.dart';

Future<void> tapId(WidgetTester tester, String id) async {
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
