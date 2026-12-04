import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/core/design/widgets/free_funds_banner.dart';
import 'package:simpul/core/design/widgets/nav_pill.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/gallery/presentation/mockups/home_mockup.dart';
import 'package:simpul/features/gallery/presentation/mockups/onboarding_mockup.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

Future<void> pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1125, 2436); // 375 x 812 pt
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: simpulTheme(Brightness.light),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'onboarding: Lanjut moves through 3 slides, last says Buat akun',
    (tester) async {
      await pump(tester, const OnboardingMockup());
      expect(find.text('Lanjut'), findsOneWidget);
      for (var i = 0; i < 2; i++) {
        await tester.tap(
          find.bySemanticsIdentifier(SemanticsIds.onboardingNextButton),
        );
        await tester.pumpAndSettle();
      }
      expect(find.text('Buat akun'), findsOneWidget);
      expect(
        find.bySemanticsIdentifier(SemanticsIds.onboardingSignInButton),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('home: hero banner, stat tiles, labeled nav and add button', (
    tester,
  ) async {
    await pump(tester, const HomeMockup());
    expect(find.byType(FreeFundsBanner), findsOneWidget);
    expect(find.text('Rata-rata per hari'), findsOneWidget);
    expect(find.byType(NavPill), findsOneWidget);
    expect(
      find.bySemanticsIdentifier(SemanticsIds.navAddButton),
      findsOneWidget,
    );
    await tester.tap(find.text('Amplop').last);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
