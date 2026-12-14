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

    await _tap(tester, SemanticsIds.navActivityTab);
    expect(byId(SemanticsIds.comingSoonText), findsOneWidget);
    expect(find.text('Aktivitas'), findsOneWidget);

    await _tap(tester, SemanticsIds.navAddButton);
    expect(find.text('Catat'), findsOneWidget);
    await _tap(tester, SemanticsIds.comingSoonBackButton);
    expect(find.text('Aktivitas'), findsOneWidget);

    await _tap(tester, SemanticsIds.navHomeTab);
    expect(byId(SemanticsIds.comingSoonText), findsNothing);
  });
}
