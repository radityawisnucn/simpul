import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:simpul/core/design/thread_bar.dart';
import 'package:simpul/core/design/loading.dart';
import 'package:simpul/core/design/sheet.dart';
import 'package:simpul/core/file_sharer.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/streak/domain/streak.dart';
import 'package:simpul/features/streak/presentation/streak_provider.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';

void _screen(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

double _top(WidgetTester tester) =>
    tester.getTopLeft(byId(SemanticsIds.streakCloseButton)).dy;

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

class _Sharer implements FileSharer {
  final files = <({String name, Uint8List bytes, String mimeType})>[];

  @override
  Future<ShareOutcome> shareFile({
    required String name,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    files.add((name: name, bytes: bytes, mimeType: mimeType));
    return ShareOutcome.shared;
  }
}

void main() {
  test('a milestone is dated from the run that is going on', () {
    final today = DateTime(2026, 3, 10);
    final s = Streak.of([
      for (var i = 1; i <= 8; i++) DateTime(2026, 3, 10 - i),
    ], today);
    expect((s.current, s.recordedToday), (8, false));
    expect(s.reachedOn(1), DateTime(2026, 3, 2));
    expect(s.reachedOn(7), DateTime(2026, 3, 8));
    expect(s.reachedOn(30), isNull);
  });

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
    await tapId(tester, SemanticsIds.streakRecordButton);
    expect(byId(SemanticsIds.addBackButton), findsOneWidget);
  });

  testWidgets('once today is recorded nothing more is asked', (tester) async {
    // Tall enough for all of it.
    _screen(tester, const Size(390, 1600));
    await _open(tester, [_ago(0), _ago(1)]);
    expect(byId(SemanticsIds.streakRecordButton), findsNothing);
    expect(
      textIn(SemanticsIds.streakLongestText, 'Terpanjang: 2 hari'),
      findsOneWidget,
    );
    await tapId(tester, SemanticsIds.streakPullButton);
    expect(
      _label(tester, '${SemanticsIds.streakDayItem}.${_now.day}'),
      endsWith('tercatat'),
    );
  });

  testWidgets('the calendar goes back, never past this month', (tester) async {
    // Tall enough for all of it.
    _screen(tester, const Size(390, 1600));
    await _open(tester, const []);
    expect(find.text('Catat satu transaksi untuk memulai.'), findsOneWidget);
    await tapId(tester, SemanticsIds.streakPullButton);
    await tapId(tester, SemanticsIds.streakNextButton);
    expect(byId('${SemanticsIds.streakDayItem}.${_now.day}'), findsOneWidget);
    await tapId(tester, SemanticsIds.streakPrevButton);
    await tapId(tester, SemanticsIds.streakNextButton);
  });

  testWidgets('it opens as tall as the week and is pulled up to the top', (
    tester,
  ) async {
    _screen(tester, const Size(390, 844));
    await _open(tester, [for (var i = 0; i < 37; i++) _ago(i)]);
    final small = _top(tester);
    final week = tester.getRect(byId(SemanticsIds.streakWeekCard));
    expect(small, greaterThan(300));
    expect(week.bottom, closeTo(844 - 16, 1), reason: 'all of the week');
    // Home is still there, above it.
    expect(byId(SemanticsIds.homeStreakButton), findsOneWidget);

    await tester.drag(byId(SemanticsIds.streakWeekCard), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(_top(tester), lessThan(60));
    expect(byId('${SemanticsIds.streakDayItem}.1'), findsOneWidget);
    expect(
      textIn(SemanticsIds.streakMonthText, '${_now.day} dari ${_now.day} hari'),
      findsOneWidget,
    );

    await tester.fling(find.text('Streak'), const Offset(0, 300), 900);
    await tester.pumpAndSettle();
    expect(_top(tester), closeTo(small, 1));

    await tester.fling(find.text('Streak'), const Offset(0, 300), 1500);
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.streakCloseButton), findsNothing);
  });

  testWidgets('the small size follows what is in it', (tester) async {
    _screen(tester, const Size(390, 844));
    final (money, container) = await signedIn(tester);
    money.recorded = [_ago(1)];
    container.invalidate(streakProvider);
    await openPath(tester, '/streak');
    double left(String id) => 844 - tester.getRect(byId(id)).bottom;
    expect(left(SemanticsIds.streakRecordButton), closeTo(16, 1));
    // Moved once, and back.
    await tapId(tester, SemanticsIds.streakPullButton);
    await tapId(tester, SemanticsIds.streakPullButton);
    money.recorded = [_ago(0), _ago(1)];
    container.invalidate(streakProvider);
    await tester.pumpAndSettle();
    expect(left(SemanticsIds.streakWeekCard), closeTo(16, 1));
  });

  testWidgets('the handle opens it and makes it small again', (tester) async {
    await _open(tester, [_ago(0)]);
    final small = _top(tester);
    expect(_label(tester, SemanticsIds.streakPullButton), 'Buka penuh');
    await tapId(tester, SemanticsIds.streakPullButton);
    expect(_top(tester), lessThan(small));
    expect(_label(tester, SemanticsIds.streakPullButton), 'Kecilkan');
    await tapId(tester, SemanticsIds.streakPullButton);
    expect(_top(tester), closeTo(small, 1));
  });

  testWidgets('milestones say what is reached and what is next', (
    tester,
  ) async {
    _screen(tester, const Size(390, 1600));
    String tile(int m) =>
        _label(tester, '${SemanticsIds.streakMilestoneItem}.$m');
    double bar() => tester
        .widget<ThreadBar>(
          find.descendant(
            of: find.byType(DraggableScrollableSheet),
            matching: find.byType(ThreadBar),
          ),
        )
        .value;
    await _open(tester, [for (var i = 0; i < 37; i++) _ago(i)]);
    await tapId(tester, SemanticsIds.streakPullButton);
    expect(
      textIn(SemanticsIds.streakNextText, '63 hari menuju 100'),
      findsOneWidget,
    );
    final on = DateFormat.yMMMMd('id').format(_ago(7));
    expect([tile(30), tile(100)], ['30 hari, tercapai $on', '100 hari']);
    expect(bar(), closeTo(0.1, 0.001));
  });

  testWidgets('a streak is shared as a picture, tall or square', (
    tester,
  ) async {
    final sharer = _Sharer();
    final money = FakeMoneyRepository(serverView)
      ..recorded = [for (var i = 0; i < 9; i++) _ago(i)];
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      money: money,
      overrides: [fileSharerProvider.overrideWithValue(sharer)],
    );
    await openPath(tester, '/streak');
    await tapId(tester, SemanticsIds.streakShareButton);
    final since = DateFormat.yMMMMd('id').format(_ago(8));
    expect(find.text('Sejak $since'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SheetBody),
        matching: find.textContaining('Rp'),
      ),
      findsNothing,
    );
    await tapId(tester, SemanticsIds.streakShareSquareSwitch);

    await tester.ensureVisible(byId(SemanticsIds.streakShareSendButton));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(byId(SemanticsIds.streakShareSendButton));
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pumpAndSettle();
    final file = sharer.files.single;
    expect(file.name, 'simpul-streak-9.png');
    // Width and height in the head of a PNG.
    final head = ByteData.sublistView(file.bytes, 16, 24);
    expect(head.getUint32(0), head.getUint32(4));
  });

  testWidgets('without a streak there is nothing to share', (tester) async {
    await _open(tester, const []);
    expect(byId(SemanticsIds.streakShareButton), findsNothing);
  });

  testWidgets('it fits a small phone with large text', (tester) async {
    _screen(tester, const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(tester, [_ago(1), _ago(2)]);
    await tapId(tester, SemanticsIds.streakPullButton);
    await tester.scrollUntilVisible(
      byId('${SemanticsIds.streakMilestoneItem}.7'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(DraggableScrollableSheet),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a month that is loading is not a month without records', (
    tester,
  ) async {
    // Tall enough for all of it.
    _screen(tester, const Size(390, 1600));
    final (money, container) = await signedIn(tester);
    money.recorded = [_ago(0)];
    container.invalidate(streakProvider);
    await openPath(tester, '/streak');
    await tapId(tester, SemanticsIds.streakPullButton);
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
