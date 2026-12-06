import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'support/fake_auth_repository.dart';
import 'package:simpul/core/design/widgets/free_funds_banner.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

Widget _galleryApp(Locale locale) => ProviderScope(
  overrides: [authRepositoryProvider.overrideWithValue(FakeAuthRepository())],
  child: Consumer(
    builder: (context, ref, _) {
      final router = ref.watch(routerProvider);
      // Skip the splash redirect: the gallery route ignores the session.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => router.go('/dev/gallery'),
      );
      return MaterialApp.router(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      );
    },
  ),
);

void main() {
  testWidgets('debug build serves /dev/gallery and the dark toggle works', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_galleryApp(const Locale('id')));
    await tester.pumpAndSettle();

    Brightness brightness() =>
        Theme.of(tester.element(find.byType(FreeFundsBanner).first)).brightness;

    await tester.scrollUntilVisible(find.byType(FreeFundsBanner).first, 300);
    expect(brightness(), Brightness.light);

    await tester.tap(
      find.bySemanticsIdentifier(SemanticsIds.galleryDarkToggle),
    );
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);
  });

  testWidgets('gallery defaults to Indonesian even on an English device', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_galleryApp(const Locale('en')));
    await tester.pumpAndSettle();
    expect(find.text('Dana Bebas'), findsWidgets);

    await tester.tap(
      find.bySemanticsIdentifier(SemanticsIds.galleryEnglishToggle),
    );
    await tester.pumpAndSettle();
    expect(find.text('Free Funds'), findsWidgets);
  });
}
