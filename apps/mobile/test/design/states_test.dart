import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
    await _show(tester, const RepaintBoundary(child: KnotLoader(size: 60)));
    await tester.pump(const Duration(milliseconds: 200));
    final early = await _pixels(tester, find.byType(KnotLoader));
    await tester.pump(const Duration(milliseconds: 300));
    final later = await _pixels(tester, find.byType(KnotLoader));
    expect(listEquals(early, later), isFalse);

    await _show(
      tester,
      const RepaintBoundary(child: KnotLoader(size: 60)),
      still: true,
    );
    // Would never settle with a thread that runs.
    await tester.pumpAndSettle();
    final tied = await _pixels(tester, find.byType(KnotLoader));
    expect(_drawn(tied), greaterThan(_drawn(early)));
  });

  testWidgets('a bar is drawn as long as its value, inside its track', (
    tester,
  ) async {
    const ink = Color(0xFFFF0000);
    Future<int> red(double value) async {
      await _show(
        tester,
        RepaintBoundary(
          child: ThreadBar(value, color: ink, track: const Color(0xFF0000FF)),
        ),
      );
      final p = await _pixels(tester, find.byType(ThreadBar));
      var n = 0;
      for (var i = 0; i < p.length; i += 4) {
        if (p[i] > 200 && p[i + 2] < 50) n++;
      }
      return n;
    }

    final none = await red(0);
    final half = await red(0.5);
    final all = await red(1);
    expect(half, greaterThan(none * 2));
    expect(all, greaterThan(half * 1.5));
    expect(await red(-1), none);
    expect(await red(3), all);
  });

  testWidgets('a bar is as wide as there is room, also in a loose column', (
    tester,
  ) async {
    await _show(
      tester,
      const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [ThreadBar(0.5)],
      ),
    );
    expect(tester.getSize(find.byType(ThreadBar)), const Size(360, 10));
  });
}

/// The RGBA of the [RepaintBoundary] right around [of].
Future<Uint8List> _pixels(WidgetTester tester, Finder of) async {
  final box = tester.renderObject<RenderRepaintBoundary>(
    find.ancestor(of: of, matching: find.byType(RepaintBoundary)).first,
  );
  final data = await tester.runAsync(() async {
    final image = await box.toImage();
    final bytes = await image.toByteData();
    image.dispose();
    return bytes!.buffer.asUint8List();
  });
  return data!;
}

/// How much is drawn: the sum of what is not see-through.
int _drawn(Uint8List rgba) {
  var sum = 0;
  for (var i = 3; i < rgba.length; i += 4) {
    sum += rgba[i];
  }
  return sum;
}
