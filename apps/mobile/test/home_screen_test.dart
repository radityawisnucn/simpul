import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';

import 'support/fake_auth_repository.dart';
import 'support/pump_app.dart';

void main() {
  testWidgets('home logout returns to welcome', (tester) async {
    final repo = FakeAuthRepository()
      ..restored = fakeSession(displayName: 'Rina');
    await pumpApp(tester, repo);
    expect(textIn(SemanticsIds.homeGreetingText, 'Halo, Rina'), findsOneWidget);

    await tester.tap(byId(SemanticsIds.homeLogoutButton));
    await tester.pumpAndSettle();

    expect(repo.logoutCalls, 1);
    expect(byId(SemanticsIds.welcomeTryDemoButton), findsOneWidget);
  });

  testWidgets('a failed restore lands on welcome without logging out', (
    tester,
  ) async {
    final repo = FakeAuthRepository()..restoreError = Exception('offline');
    await pumpApp(tester, repo);

    expect(byId(SemanticsIds.welcomeTryDemoButton), findsOneWidget);
    expect(repo.logoutCalls, 0);
  });
}
