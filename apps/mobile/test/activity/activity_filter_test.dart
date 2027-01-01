import 'dart:async';

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/loading.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/wealth/domain/asset.dart' show shareTenths;
import 'package:simpul/features/activity/presentation/spending_chart.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/report/domain/category_report.dart';
import 'package:simpul/features/report/domain/month_report.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';

const _makan = (
  place: (walletId: 'a1', pocket: null, budget: 'e1'),
  account: 'Jago · Utama',
  budget: 'Makan',
  budgeted: true,
);

ActivityRecord _record(ActivityKind kind, String note) => ActivityRecord(
  kind: kind,
  from: kind == ActivityKind.expense ? _makan : null,
  to: kind == ActivityKind.income ? _makan : null,
  amountMinor: 25000,
  currency: 'IDR',
  occurredAt: DateTime.now(),
  note: note,
);

final _month = (DateTime.now().year, DateTime.now().month);

const _spending = CategoryReport(
  currency: 'IDR',
  items: [
    (code: 'food_drinks', spentMinor: 300000),
    (code: null, spentMinor: 100000),
  ],
);

const _sliceId = '${SemanticsIds.activitySliceItem}.0';
final _slice = byId(_sliceId);

/// Whether the header of the chart says it is open.
bool? _open(WidgetTester tester) => tester
    .widgetList<Semantics>(find.byType(Semantics))
    .firstWhere(
      (s) => s.properties.identifier == SemanticsIds.activityFoldButton,
    )
    .properties
    .expanded;

void main() {
  // A device that has seen the tour, which would cover the page.
  final device = {'tour_seen_${fakeSession().user.id}': '1'};
  setUp(() => FlutterSecureStorage.setMockInitialValues({...device}));

  test('a share is rounded half up, on whole numbers', () {
    expect(shareTenths(1576000, 5274692), 299);
    expect(shareTenths(1, 2000), 1);
    expect(shareTenths(1, 2001), 0);
    expect(shareTenths(5, 5), 1000);
    // Times 1000 this passes 2^53, where doubles stop being exact.
    expect(shareTenths(999999999999999, 2000000000000000), 500);
  });

  test('slices keep the four largest and add up the rest', () {
    final s = slicesOf([
      (label: 'a', minor: 1),
      (label: 'b', minor: 50),
      (label: 'refunded', minor: -20),
      (label: 'c', minor: 40),
      (label: 'd', minor: 30),
      (label: 'e', minor: 20),
      (label: 'f', minor: 2),
    ]);
    expect(s.map((x) => x.label), ['b', 'c', 'd', 'e', null]);
    expect(s.last.minor, 3);
  });

  test('a tap on the ring finds its part, one in the middle none', () {
    const shares = [0.25, 0.25, 0.5];
    expect(ringHit(const Offset(150, 30), 200, shares), 0);
    expect(ringHit(const Offset(150, 170), 200, shares), 1);
    expect(ringHit(const Offset(12, 100), 200, shares), 2);
    expect(ringHit(const Offset(100, 100), 200, shares), isNull);
  });

  testWidgets('the type filter leaves its rows until all types are back', (
    tester,
  ) async {
    await signedIn(
      tester,
      activity: [
        _record(ActivityKind.expense, 'Kopi'),
        _record(ActivityKind.income, 'Gaji'),
      ],
    );
    await tapId(tester, SemanticsIds.navActivityTab);
    await tapId(tester, SemanticsIds.activityFilterButton);
    await tapId(tester, '${SemanticsIds.activityKindItem}.transfer');

    expect(find.text('Gaji'), findsNothing);
    expect(find.text('Kopi'), findsNothing);
    // The chart is of the month, whatever rows are listed.
    expect(find.byType(SpendingChart), findsOneWidget);

    await tapId(tester, SemanticsIds.activityFilterButton);
    await tapId(tester, '${SemanticsIds.activityKindItem}.all');
    expect(find.text('Kopi'), findsOneWidget);
  });

  testWidgets('a filter nothing matches says so', (tester) async {
    await signedIn(tester, activity: [_record(ActivityKind.expense, 'Kopi')]);
    await tapId(tester, SemanticsIds.navActivityTab);
    await tapId(tester, SemanticsIds.activityFilterButton);
    await tapId(tester, '${SemanticsIds.activityKindItem}.transfer');

    expect(find.text('Tidak ada yang cocok'), findsOneWidget);
    await tapId(tester, SemanticsIds.activityClearButton);
    expect(find.text('Tidak ada yang cocok'), findsNothing);
    expect(find.text('Kopi'), findsOneWidget);
  });

  testWidgets('the chart names each part with its amount and share', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    money
      ..categorySpending = const CategoryReport(
        currency: 'IDR',
        items: [
          (code: 'food_drinks', spentMinor: 300000),
          (code: null, spentMinor: 100000),
        ],
      )
      ..reports = {
        _month: const MonthReport(
          currency: 'IDR',
          inflowMinor: 900000,
          outflowMinor: 400000,
        ),
      };
    await tapId(tester, SemanticsIds.navActivityTab);

    expect(find.text('Tanpa kategori'), findsOneWidget);
    expect(find.text('75,0%'), findsOneWidget);
    expect(
      textIn('${SemanticsIds.activityFlowItem}.expense', 'Rp 400.000'),
      findsOneWidget,
    );
    expect(
      textIn('${SemanticsIds.activityFlowItem}.income', 'Rp 900.000'),
      findsOneWidget,
    );

    await tapId(tester, '${SemanticsIds.activitySliceItem}.0');
    // In the list and on the sheet over it; the ring still says the total.
    expect(find.text('Rp 300.000'), findsNWidgets(2));
    await tapId(tester, SemanticsIds.categoryCloseButton);
    expect(find.text('Rp 300.000'), findsOneWidget);

    // A tap on the ring itself shows that part in its middle, and no sheet.
    final ring = find.ancestor(
      of: find.textContaining('per hari'),
      matching: find.byType(CustomPaint),
    );
    await tester.ensureVisible(ring.first);
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(ring.first) + const Offset(92, 0));
    await tester.pumpAndSettle();
    expect(find.text('Rp 300.000'), findsNWidgets(2));
    expect(byId(SemanticsIds.categoryTotalText), findsNothing);

    await tapId(tester, SemanticsIds.activityChartButton);
    expect(find.byType(SpendingChart), findsNothing);
  });

  testWidgets('a chart that fails keeps the list and can be retried', (
    tester,
  ) async {
    final (money, _) = await signedIn(
      tester,
      activity: [_record(ActivityKind.expense, 'Kopi')],
    );
    money.categoryError = DioException(requestOptions: RequestOptions());
    await tapId(tester, SemanticsIds.navActivityTab);
    expect(find.text('Grafik gagal dimuat.'), findsOneWidget);
    expect(find.text('Kopi'), findsOneWidget);

    money.categoryError = null;
    await tapId(tester, SemanticsIds.activityChartRetryButton);
    expect(find.text('Belum ada pengeluaran di periode ini.'), findsOneWidget);
  });

  testWidgets('the chart rounds a share as Overview does', (tester) async {
    final (money, _) = await signedIn(tester);
    money.categorySpending = const CategoryReport(
      currency: 'IDR',
      items: [
        (code: 'transport', spentMinor: 1576000),
        (code: 'food_drinks', spentMinor: 1500000),
        (code: 'shopping', spentMinor: 1300000),
        (code: null, spentMinor: 898692),
      ],
    );
    await tapId(tester, SemanticsIds.navActivityTab);
    expect(find.text('29,9%'), findsOneWidget);

    await openPath(tester, '/overview');
    expect(
      textIn(SemanticsIds.overviewCategoryTile, 'Transportasi · 29,9%'),
      findsOneWidget,
    );
  });

  testWidgets('the chart folds to its title and total, and stays folded', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    money.categorySpending = _spending;
    await tapId(tester, SemanticsIds.navActivityTab);
    expect(_slice, findsOneWidget);
    expect(_open(tester), isTrue);
    expect(
      tester.getSize(byId(SemanticsIds.activityFoldButton)).height,
      greaterThanOrEqualTo(44),
    );

    await tapId(tester, SemanticsIds.activityFoldButton);
    expect(_slice, findsNothing);
    expect(_open(tester), isFalse);
    expect(
      find.descendant(
        of: byId(SemanticsIds.activityFoldButton),
        matching: find.textContaining('Pengeluaran '),
      ),
      findsOneWidget,
    );
    expect(
      textIn(SemanticsIds.activityFoldButton, 'Rp 400.000'),
      findsOneWidget,
    );

    // The app opened again on the same device.
    await tester.pumpWidget(const SizedBox());
    final (again, _) = await signedIn(tester);
    again.categorySpending = _spending;
    await tapId(tester, SemanticsIds.navActivityTab);
    expect(_slice, findsNothing);

    await tapId(tester, SemanticsIds.activityFoldButton);
    expect(_slice, findsOneWidget);
    await tapId(tester, _sliceId);
    expect(byId(SemanticsIds.categoryTotalText), findsOneWidget);
  });

  testWidgets('without animations the chart folds in one frame', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final (money, _) = await signedIn(tester);
    money.categorySpending = _spending;
    await tapId(tester, SemanticsIds.navActivityTab);
    await tester.ensureVisible(byId(SemanticsIds.activityFoldButton));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.activityFoldButton));
    await tester.pump();
    await tester.pump();
    final folded = tester.getSize(find.byType(SpendingChart)).height;
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(SpendingChart)).height, folded);
  });

  testWidgets('folded, a chart that fails says so and opens to a retry', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({
      ...device,
      'chart_folded': 'true',
    });
    final (money, _) = await signedIn(tester);
    money.categoryError = DioException(requestOptions: RequestOptions());
    await tapId(tester, SemanticsIds.navActivityTab);
    expect(
      textIn(SemanticsIds.activityFoldButton, 'Grafik gagal dimuat.'),
      findsOneWidget,
    );
    expect(byId(SemanticsIds.activityChartRetryButton), findsNothing);

    await tapId(tester, SemanticsIds.activityFoldButton);
    money
      ..categoryError = null
      ..categorySpending = _spending;
    await tapId(tester, SemanticsIds.activityChartRetryButton);
    expect(_slice, findsOneWidget);
  });

  testWidgets('a chart still loading can be folded', (tester) async {
    final waiting = Completer<CategoryReport>();
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      money: FakeMoneyRepository(serverView),
      overrides: [
        categoryReportProvider.overrideWith((ref, of) => waiting.future),
      ],
    );
    await tester.tap(byId(SemanticsIds.navActivityTab));
    await tester.pump(const Duration(seconds: 1));
    final skeleton = find.descendant(
      of: find.byType(SpendingChart),
      matching: find.byType(Loading),
    );
    expect(skeleton, findsOneWidget);

    await tester.tap(byId(SemanticsIds.activityFoldButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(skeleton, findsNothing);
    expect(textIn(SemanticsIds.activityFoldButton, '…'), findsOneWidget);

    waiting.complete(_spending);
    await tester.pumpAndSettle();
    expect(
      textIn(SemanticsIds.activityFoldButton, 'Rp 400.000'),
      findsOneWidget,
    );
  });
}
