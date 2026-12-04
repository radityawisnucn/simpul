import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';

import 'support/fake_auth_repository.dart';
import 'support/pump_app.dart';

void main() {
  testWidgets(
    'register shows the password field error from VALIDATION_FAILED',
    (tester) async {
      final repo = FakeAuthRepository(
        () => throw UnimplementedError(),
        () => throw UnimplementedError(),
        () async => throw problemError(
          422,
          'VALIDATION_FAILED',
          errors: [
            {'field': 'password', 'code': 'TOO_COMMON'},
          ],
        ),
      );
      await pumpApp(tester, repo);
      await tester.tap(byId(SemanticsIds.welcomeRegisterButton));
      await tester.pumpAndSettle();
      await enter(tester, SemanticsIds.registerNameField, 'Rina');
      await enter(tester, SemanticsIds.registerEmailField, 'rina@example.com');
      await enter(tester, SemanticsIds.registerPasswordField, 'password123');
      await tester.tap(byId(SemanticsIds.registerSubmitButton));
      await tester.pumpAndSettle();

      expect(
        textIn(
          SemanticsIds.registerPasswordField,
          'Kata sandi ini terlalu umum. Pilih yang lain.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('register shows registerFailed on EMAIL_TAKEN', (tester) async {
    final repo = FakeAuthRepository(
      () => throw UnimplementedError(),
      () => throw UnimplementedError(),
      () async => throw problemError(409, 'EMAIL_TAKEN'),
    );
    await pumpApp(tester, repo);
    await tester.tap(byId(SemanticsIds.welcomeRegisterButton));
    await tester.pumpAndSettle();
    await enter(tester, SemanticsIds.registerNameField, 'Rina');
    await enter(tester, SemanticsIds.registerEmailField, 'rina@example.com');
    await enter(
      tester,
      SemanticsIds.registerPasswordField,
      'a long passphrase',
    );
    await tester.tap(byId(SemanticsIds.registerSubmitButton));
    await tester.pumpAndSettle();

    expect(
      textIn(
        SemanticsIds.registerErrorText,
        'Tidak bisa mendaftar dengan email ini.',
      ),
      findsOneWidget,
    );
  });
}
