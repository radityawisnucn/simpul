import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/welcome/presentation/intro_art.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

import 'support/fake_auth_repository.dart';
import 'support/pump_app.dart';

const _titles = [
  'Uangmu, satu simpul.',
  'Semua rekening rapi.',
  'Tahu yang boleh dipakai.',
  'Catat sekali ucap.',
  'Lihat uangmu tumbuh.',
];

String _dot(int i) => '${SemanticsIds.welcomeDotButton}.$i';

Future<void> _goTo(WidgetTester tester, int slide) async {
  await tester.tap(byId(_dot(slide)));
  await tester.pumpAndSettle();
}

void _expectActions() {
  for (final id in [
    SemanticsIds.welcomeStartButton,
    SemanticsIds.welcomeLoginButton,
    SemanticsIds.welcomeTryDemoButton,
  ]) {
    expect(byId(id), findsOneWidget, reason: id);
  }
}

double _opacityOf(WidgetTester tester, String text) => tester
    .widget<Opacity>(
      find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first,
    )
    .opacity;

void main() {
  testWidgets('welcome opens on the knot, with the actions below it', (
    tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository());
    expect(find.text(_titles[0]), findsOneWidget);
    _expectActions();
  });

  testWidgets('logging in and the sample are links under the buttons', (
    tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository());
    final register = tester.getTopLeft(byId(SemanticsIds.welcomeStartButton));
    final demo = tester.getTopLeft(byId(SemanticsIds.welcomeTryDemoButton));
    final login = tester.getTopLeft(byId(SemanticsIds.welcomeLoginButton));
    expect(login.dy, greaterThan(register.dy));
    // One line where both fit; the test's font is too wide for that.
    expect(demo.dy, greaterThanOrEqualTo(login.dy));
  });

  testWidgets('the dots walk through the five slides, actions always there', (
    tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository());
    for (var i = 1; i < _titles.length; i++) {
      await _goTo(tester, i);
      expect(find.text(_titles[i]), findsOneWidget);
      _expectActions();
    }
  });

  testWidgets('a swipe moves to the next slide', (tester) async {
    await pumpApp(tester, FakeAuthRepository());
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.text(_titles[1]), findsOneWidget);
  });

  testWidgets('the page dots say where you are', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await pumpApp(tester, FakeAuthRepository());
      expect(find.bySemanticsLabel('Slide 1 dari 5'), findsOneWidget);
      await _goTo(tester, 1);
      expect(find.bySemanticsLabel('Slide 2 dari 5'), findsOneWidget);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('the drawings play once and then stop', (tester) async {
    await pumpApp(tester, FakeAuthRepository());
    await _goTo(tester, 1);
    expect(tester.hasRunningAnimations, isFalse);
    expect(_opacityOf(tester, 'Total saldo'), 1);
  });

  testWidgets('reduce motion shows a drawing finished as the slide opens', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await pumpApp(tester, FakeAuthRepository());
    await tester.tap(byId(_dot(1)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(_opacityOf(tester, 'Total saldo'), 1);
  });

  testWidgets('jumping across slides plays only the one you land on', (
    tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository());
    // Frames at 60 fps, so the slides in between really go by.
    await tester.tap(byId(_dot(4)));
    await pumpFrames(tester, const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    // Slide 2 was passed on the way, not seen: its drawing has not played.
    await tester.tap(byId(_dot(1)));
    await pumpFrames(tester, const Duration(milliseconds: 450));
    expect(_opacityOf(tester, 'Total saldo'), lessThan(1));
    await tester.pumpAndSettle();
    expect(_opacityOf(tester, 'Total saldo'), 1);
  });

  testWidgets('a tall phone shows the whole panel without scrolling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, FakeAuthRepository());
    final notice = tester.getBottomRight(byId(SemanticsIds.welcomeLoginButton));
    expect(notice.dy, lessThanOrEqualTo(844));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a short phone shows a slide title and the first action', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, FakeAuthRepository());
    for (var i = 0; i < _titles.length; i++) {
      if (i > 0) await _goTo(tester, i);
      final title = tester.getTopLeft(find.text(_titles[i]));
      expect(title.dy, lessThan(667 - 276), reason: 'slide $i');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('large text on a small phone never overflows', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpApp(tester, FakeAuthRepository());
    for (var i = 0; i < _titles.length; i++) {
      if (i > 0) await _goTo(tester, i);
      await tester.ensureVisible(find.text(_titles[i]));
      expect(tester.takeException(), isNull, reason: 'slide $i');
    }
    await tester.ensureVisible(byId(SemanticsIds.welcomeLoginButton));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  group('drawings', () {
    Future<AnimationController> pumpArt(
      WidgetTester tester,
      Widget Function(Animation<double>) art,
    ) async {
      final t = AnimationController(
        vsync: tester,
        duration: const Duration(seconds: 1),
      );
      addTearDown(t.dispose);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: simpulTheme(Brightness.light),
            locale: const Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Center(
                child: AnimatedBuilder(animation: t, builder: (_, _) => art(t)),
              ),
            ),
          ),
        ),
      );
      return t;
    }

    testWidgets('every picture ends with what it is about', (tester) async {
      for (final (art, words)
          in <(Widget Function(Animation<double>), List<String>)>[
            ((t) => IntroCardsArt(t: t), ['Rp 29.800.000']),
            ((t) => IntroBudgetsArt(t: t), ['Dana Bebas', 'Rp 2.400.000']),
            (
              (t) => IntroRecordArt(t: t),
              ['kopi 25rb pakai gopay', 'Rp 25.000'],
            ),
            ((t) => IntroGrowthArt(t: t), ['Liburan', 'Bitcoin', 'Listrik']),
          ]) {
        final t = await pumpArt(tester, art);
        t.value = 1;
        await tester.pump();
        for (final w in words) {
          expect(find.text(w), findsOneWidget, reason: w);
        }
      }
    });

    testWidgets('record: the sentence is typed before it is filled in', (
      tester,
    ) async {
      final t = await pumpArt(tester, (t) => IntroRecordArt(t: t));
      t.value = 0.3;
      await tester.pump();
      expect(find.text('kopi 25rb pakai gopay'), findsNothing);
      expect(find.textContaining('kopi'), findsOneWidget);
      expect(_opacityOf(tester, 'Rp 25.000'), 0);
    });
  });
}
