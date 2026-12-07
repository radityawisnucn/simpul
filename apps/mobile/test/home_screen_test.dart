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

  testWidgets('set password form is hidden when the user has a password', (
    tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
    expect(byId(SemanticsIds.homeNewPasswordInput), findsNothing);
    expect(byId(SemanticsIds.homeSetPasswordButton), findsNothing);
  });

  testWidgets('set password form is hidden for a demo user', (tester) async {
    await pumpApp(
      tester,
      FakeAuthRepository()
        ..restored = fakeSession(hasPassword: false, isDemo: true),
    );
    expect(byId(SemanticsIds.homeLogoutButton), findsOneWidget);
    expect(byId(SemanticsIds.homeNewPasswordInput), findsNothing);
    expect(byId(SemanticsIds.homeSetPasswordButton), findsNothing);
  });

  testWidgets('set password success shows passwordSaved', (tester) async {
    String? sent;
    final repo = FakeAuthRepository()
      ..restored = fakeSession(hasPassword: false)
      ..onSetPassword = (p) async => sent = p;
    await pumpApp(tester, repo);

    await enter(tester, SemanticsIds.homeNewPasswordInput, 'short');
    await tester.tap(byId(SemanticsIds.homeSetPasswordButton));
    await tester.pumpAndSettle();
    expect(
      textIn(
        SemanticsIds.homeNewPasswordInput,
        'Kata sandi minimal 10 karakter.',
      ),
      findsOneWidget,
    );
    expect(sent, isNull);

    await enter(
      tester,
      SemanticsIds.homeNewPasswordInput,
      'correct horse battery',
    );
    await tester.tap(byId(SemanticsIds.homeSetPasswordButton));
    await tester.pumpAndSettle();

    expect(sent, 'correct horse battery');
    expect(byId(SemanticsIds.homePasswordSavedText), findsOneWidget);
    expect(byId(SemanticsIds.homeNewPasswordInput), findsNothing);
  });

  testWidgets('set password shows the server field error', (tester) async {
    final repo = FakeAuthRepository()
      ..restored = fakeSession(hasPassword: false)
      ..onSetPassword = (_) async => throw problemError(
        400,
        'VALIDATION_FAILED',
        errors: [
          {'field': 'newPassword', 'code': 'TOO_COMMON'},
        ],
      );
    await pumpApp(tester, repo);

    await enter(tester, SemanticsIds.homeNewPasswordInput, 'password1234');
    await tester.tap(byId(SemanticsIds.homeSetPasswordButton));
    await tester.pumpAndSettle();

    expect(
      textIn(
        SemanticsIds.homeNewPasswordInput,
        'Kata sandi ini terlalu umum. Pilih yang lain.',
      ),
      findsOneWidget,
    );
  });
}
