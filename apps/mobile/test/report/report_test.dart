import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/report/domain/month_report.dart';
import 'package:simpul/features/report/domain/month_trend.dart';
import 'package:simpul/features/report/domain/ratio_report.dart';
import 'package:simpul_api/simpul_api.dart' show EnvelopeKind;

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';

final _now = DateTime.now();
final _thisMonth = (_now.year, _now.month);
final _lastMonth = _now.month == 1
    ? (_now.year - 1, 12)
    : (_now.year, _now.month - 1);

Future<FakeMoneyRepository> _report(
  WidgetTester tester, {
  MonthTrend? trend,
}) async {
  final (money, _) = await signedIn(tester);
  money.trend = trend;
  money.reports = {
    _thisMonth: const MonthReport(
      currency: 'IDR',
      inflowMinor: 3000000,
      outflowMinor: 150000,
    ),
    _lastMonth: const MonthReport(
      currency: 'IDR',
      inflowMinor: 2000000,
      outflowMinor: 2500000,
    ),
  };
  await tapId(tester, SemanticsIds.homeAvatarButton);
  await tapId(tester, SemanticsIds.spaceMoreButton);
  await tapId(tester, SemanticsIds.moreReportButton);
  return money;
}

void main() {
  testWidgets('this month shows what came in, went out and the difference', (
    tester,
  ) async {
    final money = await _report(tester);

    expect(money.reportAsked, [_thisMonth]);
    expect(
      textIn(SemanticsIds.reportInflowText, 'Rp 3.000.000'),
      findsOneWidget,
    );
    expect(
      textIn(SemanticsIds.reportOutflowText, 'Rp 150.000'),
      findsOneWidget,
    );
    expect(textIn(SemanticsIds.reportNetText, '+Rp 2.850.000'), findsOneWidget);
  });

  testWidgets('the arrow goes back a month, and never past this one', (
    tester,
  ) async {
    final money = await _report(tester);
    expect(
      tester
          .widget<IconButton>(
            find.descendant(
              of: byId(SemanticsIds.reportNextButton),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );

    await tapId(tester, SemanticsIds.reportPrevButton);

    expect(money.reportAsked.last, _lastMonth);
    expect(textIn(SemanticsIds.reportNetText, '-Rp 500.000'), findsOneWidget);
    await tapId(tester, SemanticsIds.reportNextButton);
    expect(money.reportAsked.last, _thisMonth);
  });

  testWidgets('a failure says so and retry loads again', (tester) async {
    final (money, _) = await signedIn(tester);
    money.reportError = DioException(requestOptions: RequestOptions());
    await tapId(tester, SemanticsIds.homeAvatarButton);
    await tapId(tester, SemanticsIds.spaceMoreButton);
    await tapId(tester, SemanticsIds.moreReportButton);
    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsOneWidget);

    money
      ..reportError = null
      ..reports = {
        _thisMonth: const MonthReport(
          currency: 'IDR',
          inflowMinor: 10,
          outflowMinor: 0,
        ),
      };
    await tapId(tester, SemanticsIds.reportRetryButton);

    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsNothing);
    expect(textIn(SemanticsIds.reportInflowText, 'Rp 10'), findsOneWidget);
  });

  for (final path in ['/report', '/wallet/class/money']) {
    testWidgets('$path holds large amounts at twice the text size', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final (money, _) = await signedIn(tester);
      final now = DateTime.now();
      money.reports = {
        (now.year, now.month): const MonthReport(
          currency: 'IDR',
          inflowMinor: 987654321000,
          outflowMinor: 123456789000,
        ),
      };
      await openPath(tester, path);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a month with nothing says so', (tester) async {
    final (money, _) = await signedIn(tester);
    await tapId(tester, SemanticsIds.homeAvatarButton);
    await tapId(tester, SemanticsIds.spaceMoreButton);
    await tapId(tester, SemanticsIds.moreReportButton);

    expect(money.reportAsked, [_thisMonth]);
    expect(find.text('Tidak ada pemasukan atau pengeluaran.'), findsOneWidget);
  });

  testWidgets('foreign currency journals left out are flagged', (tester) async {
    final (money, _) = await signedIn(tester);
    money.reports = {
      _thisMonth: const MonthReport(
        currency: 'IDR',
        inflowMinor: 10,
        outflowMinor: 0,
        foreignExcluded: true,
      ),
    };
    await tapId(tester, SemanticsIds.homeAvatarButton);
    await tapId(tester, SemanticsIds.spaceMoreButton);
    await tapId(tester, SemanticsIds.moreReportButton);

    expect(
      find.text(
        'Transaksi mata uang asing belum punya kurs, jadi belum dihitung di laporan ini.',
      ),
      findsOneWidget,
    );
  });

  RatioReport ratio({int needs = 600, int wants = 300, int savings = 100}) =>
      RatioReport(
        currency: 'IDR',
        unassignedMinor: 0,
        kinds: [
          RatioKind(EnvelopeKind.NEEDS, needs * 1000, needs, 50),
          RatioKind(EnvelopeKind.WANTS, wants * 1000, wants, 30),
          RatioKind(EnvelopeKind.SAVINGS, savings * 1000, savings, 20),
        ],
      );

  testWidgets('the ratio card shows each kind against its target', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    money.ratio = RatioReport(
      currency: 'IDR',
      unassignedMinor: 40000,
      kinds: [
        RatioKind(EnvelopeKind.NEEDS, 600000, 667, 50),
        RatioKind(EnvelopeKind.WANTS, 300000, 300, 30),
        RatioKind(EnvelopeKind.SAVINGS, 33000, 33, 20),
      ],
    );
    await tapId(tester, SemanticsIds.homeAvatarButton);
    await tapId(tester, SemanticsIds.spaceMoreButton);
    await tapId(tester, SemanticsIds.moreReportButton);

    expect(
      textIn(SemanticsIds.reportRatioNeedsText, '66,7% · target 50%'),
      findsOneWidget,
    );
    expect(
      textIn(SemanticsIds.reportRatioWantsText, '30% · target 30%'),
      findsOneWidget,
    );
    expect(
      textIn(SemanticsIds.reportRatioSavingsText, '3,3% · target 20%'),
      findsOneWidget,
    );
    expect(
      textIn(SemanticsIds.reportRatioUnassignedText, 'Rp 40.000'),
      findsOneWidget,
    );
    // Savings are set aside, not spent (BR-39).
    expect(find.text('Rp 600.000'), findsOneWidget);
    expect(find.text('Rp 33.000 disisihkan'), findsOneWidget);
  });

  testWidgets('the ratio card ignores the month arrows', (tester) async {
    final money = await _report(tester);
    money.ratio = ratio();
    await tapId(tester, SemanticsIds.reportPrevButton);

    expect(money.ratioAsked, 1);
  });

  testWidgets('no spending in the period says so, with no bars', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    money.ratio = ratio(needs: 0, wants: 0, savings: 0);
    await tapId(tester, SemanticsIds.homeAvatarButton);
    await tapId(tester, SemanticsIds.spaceMoreButton);
    await tapId(tester, SemanticsIds.moreReportButton);

    expect(
      find.text(
        'Belum ada pengeluaran atau tabungan di periode penghasilan ini.',
      ),
      findsOneWidget,
    );
    expect(byId(SemanticsIds.reportRatioNeedsText), findsNothing);
  });

  testWidgets('a failed ratio keeps the month and retries on its own', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    money.ratioError = DioException(requestOptions: RequestOptions());
    await tapId(tester, SemanticsIds.homeAvatarButton);
    await tapId(tester, SemanticsIds.spaceMoreButton);
    await tapId(tester, SemanticsIds.moreReportButton);

    expect(byId(SemanticsIds.reportInflowText), findsOneWidget);
    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsOneWidget);

    money
      ..ratioError = null
      ..ratio = ratio();
    await tapId(tester, SemanticsIds.reportRatioRetryButton);

    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsNothing);
    expect(byId(SemanticsIds.reportRatioNeedsText), findsOneWidget);
  });

  String key(int y, int m) => '$y-${m.toString().padLeft(2, '0')}';

  /// Six months ending now, each one's inflow ten times its index.
  MonthTrend trend() {
    var (y, m) = _thisMonth;
    final months = <MonthFlow>[];
    for (var i = 5; i >= 0; i--) {
      months.add(MonthFlow(y, m, (i + 1) * 1000, 0));
      m--;
      if (m == 0) (y, m) = (y - 1, 12);
    }
    return MonthTrend(currency: 'IDR', months: months.reversed.toList());
  }

  testWidgets('the trend shows six months and asks once for them', (
    tester,
  ) async {
    final money = await _report(tester, trend: trend());
    await tapId(tester, SemanticsIds.reportPrevButton);
    await tapId(tester, SemanticsIds.reportNextButton);

    expect(money.trendAsked, [_thisMonth]);
    final months = trend().months;
    for (final m in months) {
      expect(
        byId('${SemanticsIds.reportTrendMonthItem}.${key(m.year, m.month)}'),
        findsOneWidget,
      );
    }
  });

  testWidgets('tapping a month in the trend opens that month', (tester) async {
    final money = await _report(tester, trend: trend());

    await tapId(
      tester,
      '${SemanticsIds.reportTrendMonthItem}.${key(_lastMonth.$1, _lastMonth.$2)}',
    );

    expect(money.reportAsked.last, _lastMonth);
    expect(textIn(SemanticsIds.reportNetText, '-Rp 500.000'), findsOneWidget);
  });

  testWidgets('six empty months say so instead of drawing bars', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    money.trend = MonthTrend(
      currency: 'IDR',
      months: [
        for (final m in trend().months) MonthFlow(m.year, m.month, 0, 0),
      ],
    );
    await tapId(tester, SemanticsIds.homeAvatarButton);
    await tapId(tester, SemanticsIds.spaceMoreButton);
    await tapId(tester, SemanticsIds.moreReportButton);

    expect(
      find.text('Tidak ada pemasukan atau pengeluaran dalam enam bulan ini.'),
      findsOneWidget,
    );
    expect(
      byId(
        '${SemanticsIds.reportTrendMonthItem}.${key(_thisMonth.$1, _thisMonth.$2)}',
      ),
      findsNothing,
    );
  });

  testWidgets('a failed trend keeps the month and retries on its own', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    money.trendError = DioException(requestOptions: RequestOptions());
    await tapId(tester, SemanticsIds.homeAvatarButton);
    await tapId(tester, SemanticsIds.spaceMoreButton);
    await tapId(tester, SemanticsIds.moreReportButton);

    expect(byId(SemanticsIds.reportInflowText), findsOneWidget);
    expect(byId(SemanticsIds.reportTrendRetryButton), findsOneWidget);

    money
      ..trendError = null
      ..trend = trend();
    await tapId(tester, SemanticsIds.reportTrendRetryButton);

    expect(byId(SemanticsIds.reportTrendRetryButton), findsNothing);
    expect(
      byId(
        '${SemanticsIds.reportTrendMonthItem}.${key(_thisMonth.$1, _thisMonth.$2)}',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the month says how many foreign journals it left out', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    money.reports = {
      _thisMonth: const MonthReport(
        currency: 'IDR',
        inflowMinor: 10,
        outflowMinor: 0,
        foreignExcluded: true,
        excludedCount: 3,
      ),
    };
    await tapId(tester, SemanticsIds.homeAvatarButton);
    await tapId(tester, SemanticsIds.spaceMoreButton);
    await tapId(tester, SemanticsIds.moreReportButton);

    expect(
      find.text(
        '3 transaksi mata uang asing belum punya kurs, jadi belum dihitung di laporan ini.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the ratio card flags foreign journals on its own', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    money.ratio = RatioReport(
      currency: 'IDR',
      unassignedMinor: 0,
      foreignExcluded: true,
      excludedCount: 2,
      kinds: ratio().kinds,
    );
    await tapId(tester, SemanticsIds.homeAvatarButton);
    await tapId(tester, SemanticsIds.spaceMoreButton);
    await tapId(tester, SemanticsIds.moreReportButton);

    expect(
      find.text(
        '2 transaksi mata uang asing belum punya kurs, jadi belum dihitung di laporan ini.',
      ),
      findsOneWidget,
    );
  });

  group('exchange rate notes', () {
    const approx = 'Sebagian jumlah memakai kurs terdekat yang tersedia.';
    const excluded =
        '2 transaksi mata uang asing belum punya kurs, jadi belum dihitung di laporan ini.';
    final cases = <(String, bool, int)>[
      ('approximated', true, 0),
      ('excluded', false, 2),
      ('both', true, 2),
      ('neither', false, 0),
    ];

    for (final (name, approximated, count) in cases) {
      void expectNotes(int each) {
        expect(
          find.text(approx),
          approximated ? findsNWidgets(each) : findsNothing,
        );
        expect(
          find.text(excluded),
          count > 0 ? findsNWidgets(each) : findsNothing,
        );
      }

      testWidgets('month card, $name', (tester) async {
        final (money, _) = await signedIn(tester);
        money.reports = {
          _thisMonth: MonthReport(
            currency: 'IDR',
            inflowMinor: 10,
            outflowMinor: 0,
            foreignExcluded: count > 0,
            excludedCount: count,
            approximated: approximated,
          ),
        };
        await tapId(tester, SemanticsIds.homeAvatarButton);
        await tapId(tester, SemanticsIds.spaceMoreButton);
        await tapId(tester, SemanticsIds.moreReportButton);

        expectNotes(1);
      });

      testWidgets('ratio card, $name', (tester) async {
        final (money, _) = await signedIn(tester);
        money.ratio = RatioReport(
          currency: 'IDR',
          unassignedMinor: 0,
          foreignExcluded: count > 0,
          excludedCount: count,
          approximated: approximated,
          kinds: ratio().kinds,
        );
        await tapId(tester, SemanticsIds.homeAvatarButton);
        await tapId(tester, SemanticsIds.spaceMoreButton);
        await tapId(tester, SemanticsIds.moreReportButton);

        expectNotes(1);
      });
    }

    testWidgets('trend card says it when approximated', (tester) async {
      final (money, _) = await signedIn(tester);
      money.trend = MonthTrend(
        currency: 'IDR',
        approximated: true,
        months: trend().months,
      );
      await tapId(tester, SemanticsIds.homeAvatarButton);
      await tapId(tester, SemanticsIds.spaceMoreButton);
      await tapId(tester, SemanticsIds.moreReportButton);

      expect(find.text(approx), findsOneWidget);
    });

    testWidgets('an empty trend still says it was approximated', (
      tester,
    ) async {
      final (money, _) = await signedIn(tester);
      money.trend = MonthTrend(
        currency: 'IDR',
        approximated: true,
        months: const [],
      );
      await tapId(tester, SemanticsIds.homeAvatarButton);
      await tapId(tester, SemanticsIds.spaceMoreButton);
      await tapId(tester, SemanticsIds.moreReportButton);

      expect(find.text(approx), findsOneWidget);
    });

    testWidgets('trend card is quiet when exact', (tester) async {
      final (money, _) = await signedIn(tester);
      money.trend = trend();
      await tapId(tester, SemanticsIds.homeAvatarButton);
      await tapId(tester, SemanticsIds.spaceMoreButton);
      await tapId(tester, SemanticsIds.moreReportButton);

      expect(find.text(approx), findsNothing);
    });
  });

  testWidgets('the sample reports its own figures and calls nothing', (
    tester,
  ) async {
    final money = FakeMoneyRepository();
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      money: money,
    );
    ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(sampleDataProvider.notifier).use();
    await tester.pumpAndSettle();
    await tapId(tester, SemanticsIds.homeAvatarButton);
    await tapId(tester, SemanticsIds.spaceMoreButton);
    await tapId(tester, SemanticsIds.moreReportButton);

    expect(money.reportAsked, isEmpty);
    expect(money.ratioAsked, 0);
    expect(money.trendAsked, isEmpty);
    expect(byId(SemanticsIds.reportRatioNeedsText), findsNothing);
    expect(byId(SemanticsIds.reportInflowText), findsOneWidget);
    expect(byId(SemanticsIds.reportPrevButton), findsNothing);
  });
}
