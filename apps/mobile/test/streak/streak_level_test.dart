import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/streak/domain/streak.dart';
import 'package:simpul/features/streak/presentation/flame.dart';
import 'package:simpul/features/streak/presentation/streak_provider.dart';

import '../record/server_fixture.dart';
import '../support/pump_app.dart';

final _now = DateTime.now();
DateTime _ago(int days) => DateTime(_now.year, _now.month, _now.day - days);

Future<void> _open(
  WidgetTester tester,
  int days, {
  String at = '/streak',
}) async {
  final (money, container) = await signedIn(tester);
  money.recorded = [for (var i = 0; i < days; i++) _ago(i)];
  container.invalidate(streakProvider);
  await openPath(tester, at);
}

List<StreakLevel?> _flames(WidgetTester tester, String within) => [
  for (final f in tester.widgetList<Flame>(
    find.descendant(of: byId(within), matching: find.byType(Flame)),
  ))
    f.level,
];

void main() {
  test('a level starts on its day and holds until the next', () {
    StreakLevel? of(int days) => StreakLevel.of(days);
    expect(of(0), isNull);
    expect([of(1), of(6)], everyElement(StreakLevel.spark));
    expect([of(7), of(29)], everyElement(StreakLevel.flame));
    expect([of(30), of(99)], everyElement(StreakLevel.blaze));
    expect([of(100), of(4000)], everyElement(StreakLevel.star));
    expect(StreakLevel.spark.next, StreakLevel.flame);
    expect(StreakLevel.star.next, isNull);
  });

  test('a day knows how long its run was then', () {
    final today = DateTime(2026, 3, 10);
    final days = {for (var i = 0; i < 9; i++) DateTime(2026, 3, 10 - i)};
    // The server counted 40, of which only these days were sent.
    final s = Streak(
      today: today,
      current: 40,
      longest: 40,
      total: 45,
      days: {...days, DateTime(2026, 2, 25), DateTime(2026, 2, 26)},
    );
    expect(s.runAt(today), 40);
    expect(s.runAt(DateTime(2026, 3, 2)), 32);
    expect(s.runAt(DateTime(2026, 2, 26)), 25 + 3);
    expect(s.runAt(DateTime(2026, 3, 11)), 0);

    final yesterday = Streak(
      today: today,
      current: 3,
      longest: 9,
      total: 12,
      days: {
        for (final d in [9, 8, 7, 4, 3]) DateTime(2026, 3, d),
      },
    );
    expect(yesterday.runAt(DateTime(2026, 3, 9)), 3);
    expect(yesterday.runAt(DateTime(2026, 3, 7)), 1);
    expect(yesterday.runAt(DateTime(2026, 3, 4)), 2);
  });

  testWidgets('recorded days are flames, never ticks', (tester) async {
    await _open(tester, 1);
    expect(find.byIcon(Icons.check_rounded), findsNothing);
    // Today, then the way to the next one.
    expect(_flames(tester, SemanticsIds.streakWeekCard), [
      StreakLevel.spark,
      StreakLevel.spark,
      StreakLevel.flame,
    ]);
  });

  testWidgets('the week says how far the next flame is', (tester) async {
    await _open(tester, 5);
    expect(textIn(SemanticsIds.streakNextText, '2 hari lagi'), findsOneWidget);
    expect(_flames(tester, SemanticsIds.streakNextText), [
      StreakLevel.spark,
      StreakLevel.flame,
    ]);
  });

  testWidgets('without a streak, and at the last level, nothing is next', (
    tester,
  ) async {
    await _open(tester, 0);
    expect(byId(SemanticsIds.streakNextText), findsNothing);
    await _open(tester, 101);
    expect(byId(SemanticsIds.streakNextText), findsNothing);
  });

  testWidgets('the chip on Home has the flame and keeps its size', (
    tester,
  ) async {
    await _open(tester, 1, at: '/home');
    final small = tester.getSize(
      find.descendant(
        of: byId(SemanticsIds.homeStreakButton),
        matching: find.byType(Flame),
      ),
    );
    expect(_flames(tester, SemanticsIds.homeStreakButton), [StreakLevel.spark]);
    await _open(tester, 30, at: '/home');
    expect(_flames(tester, SemanticsIds.homeStreakButton), [StreakLevel.blaze]);
    expect(
      tester.getSize(
        find.descendant(
          of: byId(SemanticsIds.homeStreakButton),
          matching: find.byType(Flame),
        ),
      ),
      small,
    );
  });

  test('every flame stands out from what it lies on', () {
    double ratio(Color a, Color b) {
      final (x, y) = (a.computeLuminance(), b.computeLuminance());
      return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
    }

    for (final mode in Brightness.values) {
      final surface = simpulTheme(mode).colorScheme.surface;
      for (final level in StreakLevel.values) {
        expect(
          ratio(flameColor(level, mode), surface),
          greaterThanOrEqualTo(3),
          reason: '$level on $mode',
        );
      }
    }
  });
}
