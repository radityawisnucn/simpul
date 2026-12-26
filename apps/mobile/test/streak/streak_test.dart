import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/loading.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/streak/domain/streak.dart';
import 'package:simpul/features/streak/presentation/streak_provider.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';

final _now = DateTime.now();
DateTime _ago(int days) => DateTime(_now.year, _now.month, _now.day - days);

Future<void> _open(WidgetTester tester, List<DateTime> recorded) async {
  final (money, container) = await signedIn(tester);
  money.recorded = recorded;
  // Home read it before the days were set.
  container.invalidate(streakProvider);
  await openPath(tester, '/streak');
}

String _label(WidgetTester tester, String id) =>
    tester.getSemantics(byId(id)).label;

void main() {
  test('a run that reaches yesterday is alive, a missed day ends it', () {
    final today = DateTime(2026, 3, 2);
    Streak of(List<DateTime> days) => Streak.of(days, today);
    expect(of([]).current, 0);
    expect(of([DateTime(2026, 2, 28), DateTime(2026, 3)]).current, 2);
    expect(of([DateTime(2026, 2, 27), DateTime(2026, 2, 28)]).current, 0);
    final s = of([
      DateTime(2026, 2, 10),
      DateTime(2026, 2, 11),
      DateTime(2026, 2, 12),
      DateTime(2026, 3, 2, 9),
      DateTime(2026, 3, 2, 21),
    ]);
    expect((s.current, s.longest, s.total), (1, 3, 4));
    expect(s.recordedToday, isTrue);
  });

  testWidgets('a day short of today asks for an entry and opens Add', (
    tester,
  ) async {
    await _open(tester, [_ago(1), _ago(2), _ago(3)]);
    expect(_label(tester, SemanticsIds.streakCountText), '3 hari beruntun');
    expect(
      find.text('Catat satu transaksi hari ini supaya tidak terputus.'),
      findsOneWidget,
    );
    await tapId(tester, SemanticsIds.streakRecordButton);
    expect(byId(SemanticsIds.addBackButton), findsOneWidget);
  });

  testWidgets('once today is recorded nothing more is asked', (tester) async {
    await _open(tester, [_ago(0), _ago(1)]);
    expect(find.text('Hari ini sudah tercatat. Sampai besok.'), findsOneWidget);
    expect(byId(SemanticsIds.streakRecordButton), findsNothing);
    expect(textIn(SemanticsIds.streakTotalText, '2'), findsOneWidget);
    expect(
      _label(tester, '${SemanticsIds.streakDayItem}.${_now.day}'),
      endsWith('tercatat'),
    );
  });

  testWidgets('the calendar goes back, never past this month', (tester) async {
    await _open(tester, const []);
    expect(find.text('Catat satu transaksi untuk memulai.'), findsOneWidget);
    await tapId(tester, SemanticsIds.streakNextButton);
    expect(byId('${SemanticsIds.streakDayItem}.${_now.day}'), findsOneWidget);
    await tapId(tester, SemanticsIds.streakPrevButton);
    await tapId(tester, SemanticsIds.streakNextButton);
  });

  testWidgets('a month that is loading is not a month without records', (
    tester,
  ) async {
    final (money, container) = await signedIn(tester);
    money.recorded = [_ago(0)];
    container.invalidate(streakProvider);
    await openPath(tester, '/streak');
    final gate = money.streakGate = Completer<void>();
    await tester.ensureVisible(byId(SemanticsIds.streakPrevButton));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.streakPrevButton));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(Loading), findsOneWidget);
    expect(byId('${SemanticsIds.streakDayItem}.1'), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
    expect(byId('${SemanticsIds.streakDayItem}.1'), findsOneWidget);
  });

  testWidgets('a failed load says so and can be tried again', (tester) async {
    final money = FakeMoneyRepository()
      ..recorded = [_ago(0)]
      ..streakError = StateError('down');
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      money: money,
    );
    // Home leaves the count out rather than guess it.
    expect(byId(SemanticsIds.homeStreakButton), findsNothing);
    await openPath(tester, '/streak');
    expect(byId(SemanticsIds.streakErrorText), findsOneWidget);
    money.streakError = null;
    await tapId(tester, SemanticsIds.streakRetryButton);
    expect(_label(tester, SemanticsIds.streakCountText), '1 hari beruntun');
  });
}
