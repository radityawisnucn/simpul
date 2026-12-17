import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/features/welcome/presentation/splash_screen.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

import 'support/fake_auth_repository.dart';
import 'support/pump_app.dart';

Widget _splash({bool reduceMotion = false}) => MaterialApp(
  theme: simpulTheme(Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: child!,
  ),
  home: const SplashScreen(),
);

double _wordmarkOpacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find
          .ancestor(
            of: find.text('Simpul'),
            matching: find.byType(FadeTransition),
          )
          .first,
    )
    .opacity
    .value;

void main() {
  testWidgets('wordmark appears only after the threads are drawn', (
    tester,
  ) async {
    await tester.pumpWidget(_splash());
    expect(_wordmarkOpacity(tester), 0);

    await tester.pump(const Duration(milliseconds: 900));
    expect(_wordmarkOpacity(tester), 0);

    await tester.pump(splashDuration);
    expect(_wordmarkOpacity(tester), 1);
  });

  testWidgets('reduce motion shows the finished splash at once', (
    tester,
  ) async {
    await tester.pumpWidget(_splash(reduceMotion: true));
    expect(_wordmarkOpacity(tester), 1);
  });

  testWidgets('intro stops by itself: no endless animation', (tester) async {
    await tester.pumpWidget(_splash());
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('screen readers hear the app name once', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_splash());
    expect(find.bySemanticsLabel('Simpul'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a fast session restore still lets the intro finish', (
    tester,
  ) async {
    await tester.pumpWidget(appUnderTest(FakeAuthRepository()));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(splashDuration);
    await tester.pumpAndSettle();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Uangmu, diikat jadi satu simpul.'), findsOneWidget);
  });

  testWidgets('reduce motion also skips the minimum splash time', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(appUnderTest(FakeAuthRepository()));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Uangmu, diikat jadi satu simpul.'), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
