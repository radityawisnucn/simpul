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
  'Uangmu, diikat jadi satu simpul.',
  'Semua uangmu di satu tempat.',
  'Setiap rupiah punya tujuan.',
  'Catat dalam tiga langkah.',
  'Pencatat, bukan bank.',
];

String _dot(int i) => '${SemanticsIds.welcomeDotButton}.$i';

Future<void> _goTo(WidgetTester tester, int slide) async {
  await tester.tap(byId(_dot(slide)));
  await tester.pumpAndSettle();
}

void _expectActions() {
  for (final id in [
    SemanticsIds.welcomeRegisterButton,
    SemanticsIds.welcomeLoginButton,
    SemanticsIds.welcomeTryDemoButton,
    SemanticsIds.welcomeNoticeText,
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

  testWidgets('Log in is a link below the main actions, not at the top', (
    tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository());
    final register = tester.getTopLeft(
      byId(SemanticsIds.welcomeRegisterButton),
    );
    final demo = tester.getTopLeft(byId(SemanticsIds.welcomeTryDemoButton));
    final login = tester.getTopLeft(byId(SemanticsIds.welcomeLoginButton));
    expect(login.dy, greaterThan(register.dy));
    expect(login.dy, greaterThan(demo.dy));
    expect(find.text('Sudah punya akun?'), findsOneWidget);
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

  testWidgets('screen readers hear the three facts of the last slide', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await pumpApp(tester, FakeAuthRepository());
      await _goTo(tester, 4);
      for (final fact in [
        'Tanpa akses ke rekening bank',
        'Tidak ada uang yang berpindah',
        'Hapus akun kapan saja',
      ]) {
        expect(find.bySemanticsLabel(fact), findsOneWidget);
      }
    } finally {
      handle.dispose();
    }
  });

  testWidgets('the drawings play once and then stop', (tester) async {
    await pumpApp(tester, FakeAuthRepository());
    await _goTo(tester, 1);
    expect(tester.hasRunningAnimations, isFalse);
    expect(_opacityOf(tester, 'Listrik'), 1);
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
    expect(_opacityOf(tester, 'Listrik'), 1);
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
    expect(_opacityOf(tester, 'Listrik'), lessThan(1));
    await tester.pumpAndSettle();
    expect(_opacityOf(tester, 'Listrik'), 1);
  });

  testWidgets('step order follows the record flow: amount, Wallet, Budget', (
    tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository());
    await _goTo(tester, 3);
    final y = [
      for (final label in ['Jumlah', 'Wallet', 'Budget'])
        tester.getTopLeft(find.text(label).first).dy,
    ];
    expect(y[0] < y[1] && y[1] < y[2], isTrue);
  });

  testWidgets('a tall phone shows the whole panel without scrolling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, FakeAuthRepository());
    final notice = tester.getBottomRight(byId(SemanticsIds.welcomeNoticeText));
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
    await tester.ensureVisible(byId(SemanticsIds.welcomeNoticeText));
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

    testWidgets('cards: the example chips float in after the cards', (
      tester,
    ) async {
      final t = await pumpArt(tester, (t) => IntroCardsArt(t: t));
      expect(_opacityOf(tester, 'Makan siang'), 0);
      t.value = 1;
      await tester.pump();
      expect(_opacityOf(tester, 'Makan siang'), 1);
      expect(_opacityOf(tester, 'Listrik'), 1);
    });

    testWidgets('record: the amount is typed digit by digit', (tester) async {
      final t = await pumpArt(tester, (t) => IntroRecordArt(t: t));
      expect(find.text('Rp 45.000'), findsNothing);
      t.value = 0.2;
      await tester.pump();
      final partial = find.textContaining('Rp');
      expect(partial, findsOneWidget);
      expect(find.text('Rp 45.000'), findsNothing);
      t.value = 1;
      await tester.pump();
      expect(find.text('Rp 45.000'), findsOneWidget);
    });

    testWidgets('bank: every fact is on screen when the drawing ends', (
      tester,
    ) async {
      final t = await pumpArt(tester, (t) => IntroBankArt(t: t));
      t.value = 1;
      await tester.pump();
      for (final fact in [
        'Tanpa akses ke rekening bank',
        'Tidak ada uang yang berpindah',
        'Hapus akun kapan saja',
      ]) {
        expect(find.text(fact), findsOneWidget);
        expect(_opacityOf(tester, fact), 1);
      }
    });

    testWidgets('budgets: Dana Bebas is the last bar to fill', (tester) async {
      final t = await pumpArt(tester, (t) => IntroBudgetsArt(t: t));
      double factor(int bar) => tester
          .widget<FractionallySizedBox>(
            find.byType(FractionallySizedBox).at(bar),
          )
          .widthFactor!;

      t.value = 0.5;
      await tester.pump();
      expect(factor(0), greaterThan(0));
      expect(factor(3), 0);

      t.value = 1;
      await tester.pump();
      expect(factor(3), closeTo(0.30, 0.001));
    });
  });
}
