import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/report/domain/month_report.dart';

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

Future<FakeMoneyRepository> _report(WidgetTester tester) async {
  final (money, _) = await signedIn(tester);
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

  testWidgets('a month with nothing says so', (tester) async {
    final (money, _) = await signedIn(tester);
    await tapId(tester, SemanticsIds.homeAvatarButton);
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
    await tapId(tester, SemanticsIds.moreReportButton);

    expect(
      find.text('Transaksi mata uang asing belum dihitung di laporan ini.'),
      findsOneWidget,
    );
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
    await tapId(tester, SemanticsIds.moreReportButton);

    expect(money.reportAsked, isEmpty);
    expect(byId(SemanticsIds.reportInflowText), findsOneWidget);
    expect(byId(SemanticsIds.reportPrevButton), findsNothing);
  });
}
