import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';

import 'support/fake_auth_repository.dart';
import 'support/pump_app.dart';

void main() {
  testWidgets('welcome shows try demo button and notice in Indonesian', (
    tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository());

    expect(find.text('Coba tanpa akun'), findsOneWidget);
    expect(
      find.text(
        'Pencatat keuangan pribadi. Bukan bank. Tidak ada uang yang berpindah.',
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsIdentifier(SemanticsIds.welcomeTryDemoButton),
      findsOneWidget,
    );
    expect(
      find.bySemanticsIdentifier(SemanticsIds.welcomeNoticeText),
      findsOneWidget,
    );
    expect(textIn(SemanticsIds.welcomeLoginButton, 'Masuk'), findsOneWidget);
    expect(
      textIn(SemanticsIds.welcomeRegisterButton, 'Daftar'),
      findsOneWidget,
    );
  });

  testWidgets('welcome shows English copy for en locale', (tester) async {
    await pumpApp(tester, FakeAuthRepository(), locale: const Locale('en'));

    expect(find.text('Try without an account'), findsOneWidget);
    expect(textIn(SemanticsIds.welcomeLoginButton, 'Log in'), findsOneWidget);
    expect(
      textIn(SemanticsIds.welcomeRegisterButton, 'Sign up'),
      findsOneWidget,
    );
  });

  testWidgets('debug builds link from Welcome to the design gallery', (
    tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository());

    await tester.tap(
      find.bySemanticsIdentifier(SemanticsIds.welcomeGalleryButton),
    );
    await tester.pumpAndSettle();
    expect(find.text('Galeri desain'), findsOneWidget);
  });
}
