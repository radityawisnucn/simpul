import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/activity/presentation/spending_chart.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/report/domain/category_report.dart';
import 'package:simpul/features/report/domain/month_report.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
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

void main() {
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

  testWidgets('the type filter leaves its rows and its chip takes it off', (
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
    await tapId(tester, '${SemanticsIds.activityKindItem}.income');

    expect(find.text('Gaji'), findsOneWidget);
    expect(find.text('Kopi'), findsNothing);
    // The chart is of the month, whatever rows are listed.
    expect(find.byType(SpendingChart), findsOneWidget);

    await tapId(tester, SemanticsIds.activityKindChip);
    expect(find.text('Kopi'), findsOneWidget);
    expect(byId(SemanticsIds.activityKindChip), findsNothing);
  });

  testWidgets('a filter nothing matches says so', (tester) async {
    await signedIn(tester, activity: [_record(ActivityKind.expense, 'Kopi')]);
    await tapId(tester, SemanticsIds.navActivityTab);
    await tapId(tester, SemanticsIds.activityFilterButton);
    await tapId(tester, '${SemanticsIds.activityKindItem}.transfer');

    expect(
      find.text('Tidak ada yang cocok dengan filter ini.'),
      findsOneWidget,
    );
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
      textIn(SemanticsIds.activitySpentText, 'Rp 400.000'),
      findsOneWidget,
    );
    expect(
      textIn(SemanticsIds.activityIncomeText, 'Rp 900.000'),
      findsOneWidget,
    );

    await tapId(tester, '${SemanticsIds.activitySliceItem}.0');
    // In the list, in the middle of the ring and on the sheet over it.
    expect(find.text('Rp 300.000'), findsNWidgets(3));
    await tapId(tester, SemanticsIds.categoryCloseButton);
    expect(find.text('Rp 300.000'), findsOneWidget);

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
    expect(find.text('Belum ada pengeluaran bulan ini.'), findsOneWidget);
  });
}
