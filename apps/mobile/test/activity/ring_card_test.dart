import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/features/activity/presentation/spending_chart.dart';
import 'package:simpul/features/report/domain/category_report.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

void main() {
  Future<void> show(WidgetTester tester, List<Slice> slices) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: simpulTheme(Brightness.light),
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: RingCard(
              key: ValueKey(slices.length),
              title: 'Keluar',
              slices: slices,
              currency: 'IDR',
              sliceId: 'x.item',
              empty: '',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('one part is as thick a ring as two, with as large a figure', (
    tester,
  ) async {
    final figure = find.text('Rp 5.000');
    final ring = find.byWidgetPredicate(
      (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_Ring',
    );
    await show(tester, [(label: 'Makan', minor: 5000)]);
    // All of the 24 that two parts take up with their round corners.
    expect(ring, paints..circle(radius: 92, strokeWidth: 24));
    final alone = tester.getRect(figure.first);

    await show(tester, [
      (label: 'Makan', minor: 4000),
      (label: 'Ongkos', minor: 1000),
    ]);
    expect(tester.getRect(figure.first).height, alone.height);
    expect(ring, isNot(paints..circle()));
  });
}
