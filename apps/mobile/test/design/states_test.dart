import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/knot_loader.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/core/design/states.dart';
import 'package:simpul/core/design/thread_bar.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

import '../support/pump_app.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  double textScale = 1,
  bool still = false,
}) async {
  tester.view.physicalSize = const Size(360, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('id'),
      theme: simpulTheme(Brightness.dark),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: still,
          ),
          child: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('a page that failed says why and tries again', (tester) async {
    var tries = 0;
    await _show(
      tester,
      FailedView(
        text: 'Tagihan gagal dimuat.',
        textId: 'why',
        retryId: 'again',
        onRetry: () => tries++,
      ),
      textScale: 2,
    );
    expect(find.text('Belum bisa dimuat'), findsOneWidget);
    expect(textIn('why', 'Tagihan gagal dimuat.'), findsOneWidget);
    await tester.tap(byId('again'));
    expect(tries, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a part that failed is one line, 44 high to the finger', (
    tester,
  ) async {
    var tries = 0;
    await _show(
      tester,
      SizedBox(
        width: 120,
        child: FailedLine(
          text: 'Grafik gagal dimuat.',
          retryId: 'again',
          onRetry: () => tries++,
        ),
      ),
      textScale: 2,
    );
    expect(tester.getSize(byId('again')).height, greaterThanOrEqualTo(44));
    await tester.tap(byId('again'));
    expect(tries, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an empty page has a way on, and its example is silent', (
    tester,
  ) async {
    var added = 0;
    await _show(
      tester,
      EmptyView(
        title: 'Belum ada tagihan',
        body: 'Tambahkan yang rutin.',
        actions: [(id: 'add', label: 'Tambah tagihan', onTap: () => added++)],
      ),
      textScale: 2,
    );
    await tester.ensureVisible(byId('add'));
    await tester.tap(byId('add'));
    expect(added, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the knot ties itself, and holds still with Reduce Motion', (
    tester,
  ) async {
    await _show(tester, const KnotLoader());
    expect(tester.hasRunningAnimations, isTrue);
    await _show(tester, const KnotLoader(), still: true);
    // Would never settle with a thread that runs.
    await tester.pumpAndSettle();
  });

  testWidgets('a bar never leaves its track', (tester) async {
    for (final value in [-1.0, 0.0, 0.5, 1.0, 3.0]) {
      await _show(tester, ThreadBar(value));
      expect(tester.takeException(), isNull);
      expect(
        tester.widget<ThreadBar>(find.byType(ThreadBar)).shown,
        inInclusiveRange(0, 1),
      );
    }
  });
}
