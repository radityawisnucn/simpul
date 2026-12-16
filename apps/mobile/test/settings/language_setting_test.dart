import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/app.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

void main() {
  testWidgets('the language row switches the whole app without a restart', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    tester.platformDispatcher.localesTestValue = const [Locale('id')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final repo = FakeAuthRepository()..restored = fakeSession();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: const SimpulApp(),
      ),
    );
    await tester.pumpAndSettle();
    ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    ).read(routerProvider).go('/settings');
    await tester.pumpAndSettle();

    Locale? chosen() => tester
        .widget<RadioGroup<Locale?>>(find.byType(RadioGroup<Locale?>))
        .groupValue;

    Future<void> tap(String id) async {
      await tester.tap(byId(id));
      await tester.pumpAndSettle();
    }

    expect(
      textIn(SemanticsIds.settingsLanguageButton, 'Bahasa'),
      findsOneWidget,
    );
    expect(
      textIn(SemanticsIds.settingsLanguageButton, 'Ikuti perangkat'),
      findsOneWidget,
    );

    await tap(SemanticsIds.settingsLanguageButton);
    expect(chosen(), isNull);
    await tap(SemanticsIds.settingsLanguageEnOption);
    expect(
      textIn(SemanticsIds.settingsLanguageButton, 'Language'),
      findsOneWidget,
    );
    expect(
      textIn(SemanticsIds.settingsLanguageButton, 'English'),
      findsOneWidget,
    );
    expect(find.text('Settings'), findsOneWidget);
    expect(await const FlutterSecureStorage().read(key: 'locale'), 'en');

    await tap(SemanticsIds.settingsLanguageButton);
    expect(chosen(), const Locale('en'));
    await tap(SemanticsIds.settingsLanguageSystemOption);
    expect(
      textIn(SemanticsIds.settingsLanguageButton, 'Bahasa'),
      findsOneWidget,
    );
    expect(find.text('Pengaturan'), findsOneWidget);
    expect(
      await const FlutterSecureStorage().containsKey(key: 'locale'),
      false,
    );
  });
}
