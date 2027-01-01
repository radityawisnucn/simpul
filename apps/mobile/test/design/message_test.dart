import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/message.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/core/design/thread_bar.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

import '../support/pump_app.dart';

Future<ScaffoldMessengerState> _page(
  WidgetTester tester, {
  double textScale = 1,
  bool still = false,
  bool reader = false,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(
        disableAnimations: still,
        accessibleNavigation: reader,
      );
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('id'),
      theme: simpulTheme(Brightness.dark),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: const Scaffold(
        bottomNavigationBar: SizedBox(height: 80, key: Key('bar')),
      ),
    ),
  );
  return tester.state(find.byType(ScaffoldMessenger));
}

Future<void> _in(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('says what happened above the bar, then goes', (tester) async {
    final messenger = await _page(tester);
    showMessage(messenger, 'Nomor disalin', body: '8801 2276');
    await _in(tester);

    expect(find.text('Nomor disalin'), findsOneWidget);
    expect(find.text('8801 2276'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Berhasil')), findsOneWidget);
    expect(
      tester.getBottomLeft(byId(SemanticsIds.messageCard)).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('bar'))).dy),
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Nomor disalin'), findsNothing);
  });

  testWidgets('a thread runs out while something can still be done', (
    tester,
  ) async {
    var undone = 0;
    final messenger = await _page(tester);
    showMessage(
      messenger,
      'Makan siang',
      actions: [(id: 'undo', label: 'Urungkan', onTap: () => undone++)],
    );
    await _in(tester);
    double left() => tester.widget<ThreadBar>(find.byType(ThreadBar)).value;
    final first = left();
    await tester.pump(const Duration(seconds: 3));
    expect(left(), lessThan(first));
    expect(left(), greaterThan(0));

    await tester.tap(byId('undo'));
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.text('Makan siang'), findsNothing);
  });

  testWidgets('Reduce Motion has no thread, and still leaves', (tester) async {
    final messenger = await _page(tester, still: true);
    showMessage(
      messenger,
      'Makan siang',
      actions: [(id: 'undo', label: 'Urungkan', onTap: () {})],
    );
    await _in(tester);
    expect(find.byType(ThreadBar), findsNothing);
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(find.text('Makan siang'), findsNothing);
  });

  testWidgets('a screen reader has all the time to reach the action', (
    tester,
  ) async {
    final messenger = await _page(tester, reader: true);
    showMessage(
      messenger,
      'Makan siang',
      actions: [(id: 'undo', label: 'Urungkan', onTap: () {})],
    );
    await _in(tester);
    await tester.pump(const Duration(minutes: 1));
    expect(byId('undo'), findsOneWidget);
    expect(find.byType(ThreadBar), findsNothing);
  });

  testWidgets('a failure stays until it is closed', (tester) async {
    final messenger = await _page(tester);
    showFailure(messenger, 'Gagal terhubung ke server.');
    await _in(tester);
    await tester.pump(const Duration(minutes: 1));
    expect(find.text('Belum berhasil'), findsOneWidget);
    expect(find.text('Gagal terhubung ke server.'), findsOneWidget);

    await tester.tap(byId(SemanticsIds.messageCloseButton));
    await tester.pumpAndSettle();
    expect(find.text('Belum berhasil'), findsNothing);
  });

  testWidgets('the next message takes the place of the last', (tester) async {
    final messenger = await _page(tester);
    showFailure(messenger, 'Gagal.');
    await _in(tester);
    showMessage(messenger, 'Nomor disalin');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Gagal.'), findsNothing);
    expect(find.text('Nomor disalin'), findsOneWidget);
  });

  testWidgets('two actions and large text fit', (tester) async {
    final messenger = await _page(tester, textScale: 2);
    showMessage(
      messenger,
      'Makan siang bersama tim kantor',
      body: 'Rp 1.257.000 · Jago · Harian, Makan',
      actions: [
        (id: 'undo', label: 'Urungkan', onTap: () {}),
        (id: 'next', label: 'Tambah dana', onTap: () {}),
      ],
    );
    await _in(tester);
    expect(tester.takeException(), isNull);
    expect(tester.getBottomRight(byId('next')).dx, lessThanOrEqualTo(390 - 16));
  });
}
