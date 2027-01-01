import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/range_calendar.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('a day row opens its calendar in place and takes one day', (
    tester,
  ) async {
    var day = DateTime(2026, 12, 9);
    await tester.pumpWidget(
      MaterialApp(
        theme: simpulTheme(Brightness.light),
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => DayRow(
              id: 'x.date',
              dayPrefix: 'x.day',
              label: 'Tanggal',
              day: day,
              first: DateTime(2026, 11, 20),
              last: DateTime(2027, 1, 15),
              onPick: (d) => setState(() => day = d),
            ),
          ),
        ),
      ),
    );
    Future<void> tap(String id) async {
      await tester.tap(byId(id));
      await tester.pumpAndSettle();
    }

    expect(byId('x.day.2026-12-09'), findsNothing);
    await tap('x.date');
    expect(find.byType(Dialog), findsNothing);
    await tap('x.day.2026-12-20');
    expect(day, DateTime(2026, 12, 20));
    // Still open: a slip is one more tap.
    await tap('x.day.2026-12-05');
    expect(day, DateTime(2026, 12, 5));

    // Nothing before the first day or after the last.
    final open = tester.getSize(find.byType(DayRow));
    await tap('x.day.prev');
    await tap('x.day.2026-11-19');
    expect(day, DateTime(2026, 12, 5));
    await tap('x.day.prev');
    expect(byId('x.day.2026-11-20'), findsOneWidget);
    await tap('x.day.2026-11-20');
    expect(day, DateTime(2026, 11, 20));
    expect(tester.getSize(find.byType(DayRow)), open, reason: 'any month');

    // The name of the month opens the months of a year.
    await tap('x.day.months');
    expect(byId('x.day.2026-11-20'), findsNothing);
    await tap('x.day.prev');
    expect(byId('x.day.2026-11'), findsOneWidget, reason: 'no 2025 here');
    await tap('x.day.next');
    await tap('x.day.2027-02');
    expect(byId('x.day.2027-02'), findsOneWidget, reason: 'after the last day');
    await tap('x.day.2027-01');
    await tap('x.day.2027-01-15');
    expect(day, DateTime(2027, 1, 15));

    await tap('x.date');
    expect(byId('x.day.2026-11-20'), findsNothing);
  });
}
