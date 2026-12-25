import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/welcome/presentation/welcome_screen.dart';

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
      await enter(tester, SemanticsIds.registerNameInput, 'Rina');
      await enter(tester, SemanticsIds.registerEmailInput, 'rina@example.com');
      await enter(tester, SemanticsIds.registerPasswordInput, 'password123');
      await tester.ensureVisible(byId(SemanticsIds.registerSubmitButton));
      await tester.pumpAndSettle();
      await tester.tap(byId(SemanticsIds.registerSubmitButton));
      await tester.pumpAndSettle();

      expect(
        textIn(
          SemanticsIds.registerPasswordInput,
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
    await enter(tester, SemanticsIds.registerNameInput, 'Rina');
    await enter(tester, SemanticsIds.registerEmailInput, 'rina@example.com');
    await enter(
      tester,
      SemanticsIds.registerPasswordInput,
      'a long passphrase',
    );
    await tester.ensureVisible(byId(SemanticsIds.registerSubmitButton));
    await tester.pumpAndSettle();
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

  testWidgets('a server field error clears when that field is edited', (
    tester,
  ) async {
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
    await enter(tester, SemanticsIds.registerNameInput, 'Rina');
    await enter(tester, SemanticsIds.registerEmailInput, 'rina@example.com');
    await enter(tester, SemanticsIds.registerPasswordInput, 'password123');
    await tester.ensureVisible(byId(SemanticsIds.registerSubmitButton));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.registerSubmitButton));
    await tester.pumpAndSettle();
    const common = 'Kata sandi ini terlalu umum. Pilih yang lain.';
    expect(textIn(SemanticsIds.registerPasswordInput, common), findsOneWidget);

    await enter(tester, SemanticsIds.registerPasswordInput, 'password1234');
    await tester.pump();

    expect(find.text(common), findsNothing);
  });

  testWidgets('register shows the mockup copy and can reveal the password', (
    tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository());
    await tester.tap(byId(SemanticsIds.welcomeRegisterButton));
    await tester.pumpAndSettle();

    expect(find.text('Buat akun'), findsOneWidget);
    expect(
      find.text('Bisa dibuka di perangkat lain dengan akun yang sama.'),
      findsOneWidget,
    );
    expect(find.text('Minimal 10 karakter.'), findsOneWidget);

    await tester.tap(byId(SemanticsIds.registerPasswordToggle));
    await tester.pump();

    final password = tester.widget<TextField>(
      find.descendant(
        of: byId(SemanticsIds.registerPasswordInput),
        matching: find.byType(TextField),
      ),
    );
    expect(password.obscureText, isFalse);
  });

  testWidgets('register lies over Welcome and leaves with it', (tester) async {
    final repo = FakeAuthRepository(
      () => throw UnimplementedError(),
      () => throw UnimplementedError(),
      () async => fakeSession(isOnboarded: false),
    );
    await pumpApp(tester, repo);
    await tester.tap(byId(SemanticsIds.welcomeRegisterButton));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);

    await enter(tester, SemanticsIds.registerNameInput, 'Rina');
    await enter(tester, SemanticsIds.registerEmailInput, 'rina@example.com');
    await enter(tester, SemanticsIds.registerPasswordInput, 'panjang sekali 1');
    await tester.ensureVisible(byId(SemanticsIds.registerSubmitButton));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.registerSubmitButton));
    await tester.pumpAndSettle();

    expect(byId(SemanticsIds.registerSubmitButton), findsNothing);
    expect(find.byType(WelcomeScreen), findsNothing);
    expect(byId(SemanticsIds.setupNextButton), findsOneWidget);
  });

  testWidgets('register back button lands on welcome', (tester) async {
    await pumpApp(tester, FakeAuthRepository());
    await tester.tap(byId(SemanticsIds.welcomeRegisterButton));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.registerBackButton));
    await tester.pumpAndSettle();

    expect(byId(SemanticsIds.welcomeTryDemoButton), findsOneWidget);
  });
}
