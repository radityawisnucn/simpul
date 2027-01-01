import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/core/semantics_ids.dart';

import 'record/record_robot.dart';
import 'support/pump_app.dart';
import 'record/server_fixture.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

void main() {
  test('a snackbar action reads on the snackbar in both themes', () {
    for (final brightness in Brightness.values) {
      final c = simpulTheme(brightness).colorScheme;
      expect(
        _contrast(c.inversePrimary, c.inverseSurface),
        greaterThanOrEqualTo(4.5),
        reason: '$brightness',
      );
    }
  });

  testWidgets('the snackbar with Alokasikan goes away by itself', (
    tester,
  ) async {
    await signedIn(tester);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await tapId(tester, SemanticsIds.addKindButton);
    await tapId(tester, '${SemanticsIds.addKindItem}.income');
    await type(tester, '100 000');
    await tapId(tester, SemanticsIds.addSaveButton);
    expect(byId(SemanticsIds.savedNextButton), findsOneWidget);

    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
  });
}
