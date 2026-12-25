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
}
