import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul/app/locale_controller.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/welcome/presentation/intro_art.dart';
import 'package:simpul/features/welcome/presentation/intro_seen.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

import 'support/fake_auth_repository.dart';
import 'support/pump_app.dart';

const _titles = [
  'Semua uangmu di satu tempat.',
  'Setiap rupiah punya tujuan.',
  'Catat dalam tiga langkah.',
  'Pencatat, bukan bank.',
];
const _welcome = 'Uangmu, diikat jadi satu simpul.';

Future<void> _launch(
  WidgetTester tester, {
  bool seen = false,
  FakeAuthRepository? repo,
}) async {
  await pumpApp(
    tester,
    repo ?? FakeAuthRepository(),
    storage: {if (seen) 'intro_seen': '1'},
  );
}

/// A keystore that answers late, as a slow device does.
class _SlowStorage extends FlutterSecureStorage {
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return null;
  }
}

class _BrokenStorage extends FlutterSecureStorage {
  Never _fail() => throw Exception('storage down');

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _fail();

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _fail();
}

/// A real second launch: the first app and its state are gone.
Future<void> _relaunch(WidgetTester tester) async {
  // The same device: its storage keeps what the first launch wrote.
  final stored = await const FlutterSecureStorage().readAll();
  await tester.pumpWidget(const SizedBox.shrink());
  await pumpApp(tester, FakeAuthRepository(), storage: stored);
}

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

double _opacityOf(WidgetTester tester, String text) => tester
    .widget<Opacity>(
      find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first,
    )
    .opacity;

void main() {
  testWidgets('first launch lands on the first slide, not on welcome', (
    tester,
  ) async {
    await _launch(tester);
    expect(find.text(_titles[0]), findsOneWidget);
    expect(find.text(_welcome), findsNothing);
  });

  testWidgets('Next walks the four slides, then welcome, once only', (
    tester,
  ) async {
    await _launch(tester);
    for (final title in _titles.skip(1)) {
      await _tap(tester, SemanticsIds.introNextButton);
      expect(find.text(title), findsOneWidget);
    }
    await _tap(tester, SemanticsIds.introNextButton);
    expect(find.text(_welcome), findsOneWidget);

    await _relaunch(tester);
    expect(find.text(_welcome), findsOneWidget);
    expect(find.text(_titles[0]), findsNothing);
  });

  testWidgets('Skip goes to welcome and remembers it', (tester) async {
    await _launch(tester);
    await _tap(tester, SemanticsIds.introSkipButton);
    expect(find.text(_welcome), findsOneWidget);

    await _relaunch(tester);
    expect(find.text(_welcome), findsOneWidget);
  });

  testWidgets('a seen intro goes straight to welcome', (tester) async {
    await _launch(tester, seen: true);
    expect(find.text(_welcome), findsOneWidget);
  });

  testWidgets('a signed-in user never sees the intro', (tester) async {
    await _launch(tester, repo: FakeAuthRepository()..restored = fakeSession());
    expect(find.text(_titles[0]), findsNothing);
  });

  testWidgets('the page dots say where you are', (tester) async {
    final handle = tester.ensureSemantics();
    await _launch(tester);
    expect(find.bySemanticsLabel('Slide 1 dari 4'), findsOneWidget);
    await _tap(tester, SemanticsIds.introNextButton);
    expect(find.bySemanticsLabel('Slide 2 dari 4'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('screen readers hear the three facts of the last slide', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _launch(tester);
    for (var i = 0; i < 3; i++) {
      await _tap(tester, SemanticsIds.introNextButton);
    }
    for (final fact in [
      'Tanpa akses ke rekening bank',
      'Tidak ada uang yang berpindah',
      'Hapus akun kapan saja',
    ]) {
      expect(find.bySemanticsLabel(fact), findsOneWidget);
    }
    handle.dispose();
  });

  testWidgets('a slow keystore does not skip the intro, even with no hold', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await pumpApp(
      tester,
      FakeAuthRepository(),
      overrides: [localeStorageProvider.overrideWithValue(_SlowStorage())],
    );
    // Reduce motion leaves nothing animating, so time is moved by hand.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text(_titles[0]), findsOneWidget);
  });

  testWidgets('step order follows the record flow: amount, Wallet, Budget', (
    tester,
  ) async {
    await _launch(tester);
    await _tap(tester, SemanticsIds.introNextButton);
    await _tap(tester, SemanticsIds.introNextButton);
    final y = [
      for (final label in ['Jumlah', 'Wallet', 'Budget'])
        tester.getTopLeft(find.text(label).first).dy,
    ];
    expect(y[0] < y[1] && y[1] < y[2], isTrue);
  });

  group('intro flag storage', () {
    test('an unreadable store counts as seen', () async {
      final container = ProviderContainer(
        overrides: [localeStorageProvider.overrideWithValue(_BrokenStorage())],
      );
      addTearDown(container.dispose);
      expect(await container.read(introSeenProvider.future), isTrue);
    });

    test('a failed write still skips the intro for this session', () async {
      FlutterSecureStorage.setMockInitialValues({});
      final container = ProviderContainer(
        overrides: [localeStorageProvider.overrideWithValue(_BrokenStorage())],
      );
      addTearDown(container.dispose);
      await container.read(introSeenProvider.future);
      await container.read(introSeenProvider.notifier).markSeen();
      expect(container.read(introSeenProvider).value, isTrue);
    });
  });

  testWidgets('the drawings play once and then stop', (tester) async {
    await _launch(tester);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('reduce motion shows the first drawing finished', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(appUnderTest(FakeAuthRepository(), storage: {}));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text(_titles[0]), findsOneWidget);
    expect(_opacityOf(tester, 'Listrik'), 1);
  });

  testWidgets('large text on a small phone never overflows', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _launch(tester);
    for (var i = 0; i < _titles.length; i++) {
      expect(find.text(_titles[i]), findsOneWidget);
      expect(tester.takeException(), isNull);
      if (i < _titles.length - 1) {
        await _tap(tester, SemanticsIds.introNextButton);
      }
    }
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
        MaterialApp(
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
      t.value = 1;
      await tester.pump();
      expect(find.text('Dana Bebas'), findsOneWidget);
      expect(find.text('Makan'), findsOneWidget);
    });
  });
}
