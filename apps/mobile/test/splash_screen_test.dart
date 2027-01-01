import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/features/welcome/presentation/cards_art.dart';
import 'package:simpul/features/welcome/presentation/splash_screen.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

import 'support/fake_auth_repository.dart';
import 'support/pump_app.dart';

Widget _splash({
  bool reduceMotion = false,
  bool played = false,
  VoidCallback? onDone,
  bool Function()? ready,
}) => MaterialApp(
  theme: simpulTheme(Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: child!,
  ),
  home: SplashScreen(onDone: onDone ?? () {}, played: played, ready: ready),
);

/// How far the cards are on their way to the knot.
double _played(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((p) => p.painter)
    .whereType<CardsArt>()
    .single
    .t
    .value;

const _welcome = 'Uangmu, satu simpul.';

void main() {
  testWidgets('it ends on the knot, without words', (tester) async {
    await tester.pumpWidget(_splash());
    expect(_played(tester), 0);
    await pumpFrames(tester, splashDuration + const Duration(milliseconds: 50));
    expect(_played(tester), 1);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('it says when the intro is over', (tester) async {
    var done = 0;
    await tester.pumpWidget(_splash(onDone: () => done++));
    await pumpFrames(tester, const Duration(milliseconds: 1000));
    expect(done, 0);

    await pumpFrames(tester, const Duration(milliseconds: 1100));
    expect(done, 1);
  });

  testWidgets('reduce motion only fades the finished logo in', (tester) async {
    var done = 0;
    await tester.pumpWidget(_splash(reduceMotion: true, onDone: () => done++));
    expect(_played(tester), 1, reason: 'nothing moves');
    expect(done, 0);
    await pumpFrames(tester, splashFade + const Duration(milliseconds: 50));
    expect(done, 1);
  });

  testWidgets('a tap skips the rest, but not before the app is ready', (
    tester,
  ) async {
    var done = 0;
    var ready = false;
    await tester.pumpWidget(_splash(onDone: () => done++, ready: () => ready));
    await pumpFrames(tester, const Duration(milliseconds: 200));
    await tester.tap(find.byType(SplashScreen));
    await pumpFrames(tester, const Duration(milliseconds: 100));
    expect(done, 0);
    ready = true;
    await pumpFrames(tester, const Duration(milliseconds: 50));
    expect(done, 1);
  });

  testWidgets('on the web the page has played it: only the end shows', (
    tester,
  ) async {
    var done = 0;
    await tester.pumpWidget(_splash(played: true, onDone: () => done++));
    expect(_played(tester), 1);
    expect(done, 1);
  });

  testWidgets('one slow frame cannot skip the intro', (tester) async {
    var done = 0;
    await tester.pumpWidget(_splash(onDone: () => done++));
    // A device that stalls for seconds while it starts up.
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(seconds: 6));
    expect(_played(tester), lessThan(0.5));
    expect(done, 0);

    await pumpFrames(tester, splashDuration);
    expect(_played(tester), 1);
    expect(done, 1);
  });

  testWidgets('intro stops by itself: no endless animation', (tester) async {
    await tester.pumpWidget(_splash());
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('screen readers hear the app name once', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(_splash());
      expect(find.bySemanticsLabel('Simpul'), findsOneWidget);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('a fast session restore still lets the intro finish', (
    tester,
  ) async {
    await tester.pumpWidget(appUnderTest(FakeAuthRepository()));
    await pumpFrames(tester, const Duration(milliseconds: 500));
    expect(find.byType(SplashScreen), findsOneWidget);

    await pumpFrames(tester, splashDuration);
    await tester.pumpAndSettle();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text(_welcome), findsOneWidget);
  });

  testWidgets('the knot flies into the first picture once', (tester) async {
    await tester.pumpWidget(appUnderTest(FakeAuthRepository()));
    await pumpFrames(
      tester,
      splashDuration + const Duration(milliseconds: 300),
    );
    expect(find.text(_welcome), findsOneWidget);
    // The cards do not go round a second time.
    expect(
      tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .where((p) => p.painter is CardsArt),
      isEmpty,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the app waits for the intro itself, not for a clock', (
    tester,
  ) async {
    await tester.pumpWidget(appUnderTest(FakeAuthRepository()));
    await tester.pump(const Duration(milliseconds: 16));
    // The first frames took far longer than the intro does.
    await tester.pump(const Duration(seconds: 6));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text(_welcome), findsNothing);

    await pumpFrames(
      tester,
      splashDuration + const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();
    expect(find.text(_welcome), findsOneWidget);
  });

  testWidgets('reduce motion also skips most of the minimum splash time', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(appUnderTest(FakeAuthRepository()));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text(_welcome), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
