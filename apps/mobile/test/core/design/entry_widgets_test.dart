import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/core/design/tokens.g.dart';
import 'package:simpul/core/design/widgets/amount_numpad.dart';
import 'package:simpul/core/design/widgets/feedback.dart';
import 'package:simpul/core/design/widgets/monogram.dart';
import 'package:simpul/core/design/widgets/picker_sheet.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

Finder findMoney(String s) => find.byWidgetPredicate(
  (w) => w is Text && w.data?.replaceAll('​', '') == s,
);

Future<void> pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: simpulTheme(Brightness.light),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('numpadPress', () {
    test('appends digits and 000', () {
      expect(numpadPress(numpadPress(0, '1'), '2'), 12);
      expect(numpadPress(12, '000'), 12000);
    });
    test('del removes the last digit; 0 stays 0', () {
      expect(numpadPress(1250, 'del'), 125);
      expect(numpadPress(0, 'del'), 0);
      expect(numpadPress(0, '000'), 0);
      expect(numpadPress(0, '0'), 0);
    });
    test('ignores input past 15 digits', () {
      const max = 999999999999999;
      expect(numpadPress(max, '9'), max);
      expect(numpadPress(max, '000'), max);
    });
  });

  testWidgets('Monogram shows up to two initials', (tester) async {
    await pump(
      tester,
      Monogram(label: 'bank central asia', color: simpulAmplopLight[0]),
    );
    expect(find.text('BC'), findsOneWidget);
  });

  testWidgets('AmountNumpad: USD keys build minor units and show balance', (
    tester,
  ) async {
    var minor = 0;
    await pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => AmountNumpad(
          minor: minor,
          currency: 'USD',
          availableMinor: 500000,
          onChanged: (v) => setState(() => minor = v),
        ),
      ),
    );
    for (final k in ['1', '2', '5', '0']) {
      await tester.tap(find.bySemanticsIdentifier(SemanticsIds.numpadKey(k)));
      await tester.pump();
    }
    expect(minor, 1250);
    expect(findMoney('US\$12,50'), findsOneWidget);
    expect(find.textContaining('Saldo tersedia'), findsOneWidget);
    final key = tester.getSize(
      find.bySemanticsIdentifier(SemanticsIds.numpadKey('1')),
    );
    expect(key.height, greaterThanOrEqualTo(64));
  });

  group('showPickerSheet', () {
    Future<String?> open(WidgetTester tester) async {
      String? picked = 'unset';
      await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => picked = await showPickerSheet<String>(
              context,
              title: 'Pilih Rekening',
              groups: [
                PickerGroup('Bank', [
                  PickerItem(
                    value: 'bca',
                    title: 'BCA Tahapan',
                    subtitle: 'Rp2.500.000',
                    color: simpulAmplopLight[7],
                  ),
                ]),
              ],
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return picked;
    }

    testWidgets('tap returns the value', (tester) async {
      String? result;
      await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showPickerSheet<String>(
              context,
              title: 'Pilih Rekening',
              groups: [
                PickerGroup('Bank', [
                  PickerItem(
                    value: 'bca',
                    title: 'BCA Tahapan',
                    subtitle: 'Rp2.500.000',
                    color: simpulAmplopLight[7],
                  ),
                ]),
              ],
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Bank'), findsOneWidget);
      await tester.tap(find.bySemanticsIdentifier(SemanticsIds.pickerItem(0)));
      await tester.pumpAndSettle();
      expect(result, 'bca');
    });

    testWidgets('Batal returns null', (tester) async {
      await open(tester);
      await tester.tap(
        find.bySemanticsIdentifier(SemanticsIds.pickerCancelButton),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pilih Rekening'), findsNothing);
    });
  });

  testWidgets('undo SnackBar shows Batalkan for 5 s and calls onUndo once', (
    tester,
  ) async {
    var undone = 0;
    await pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showUndoSnackBar(
            context,
            message: 'Transaksi tersimpan',
            onUndo: () => undone++,
          ),
          child: const Text('save'),
        ),
      ),
    );
    await tester.tap(find.text('save'));
    await tester.pumpAndSettle();
    final bar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(bar.duration, const Duration(seconds: 5));
    await tester.tap(find.text('Batalkan'));
    await tester.pump();
    expect(undone, 1);
  });

  testWidgets('ErrorState shows the request id and retries', (tester) async {
    var retried = false;
    await pump(
      tester,
      ErrorState(
        message: 'Gagal memuat Amplop.',
        requestId: 'req_7f3a',
        onRetry: () => retried = true,
      ),
    );
    expect(find.text('Kode: req_7f3a'), findsOneWidget);
    await tester.tap(find.bySemanticsIdentifier(SemanticsIds.errorRetryButton));
    expect(retried, isTrue);
  });

  testWidgets('StaleRateCaption and OfflineBanner use Indonesian copy', (
    tester,
  ) async {
    await pump(
      tester,
      Column(
        children: [
          StaleRateCaption(date: DateTime(2026, 12, 2)),
          const OfflineBanner(),
          const SkeletonList(rows: 3),
        ],
      ),
    );
    expect(find.text('Kurs per 2 Des'), findsOneWidget);
    expect(find.textContaining('Kamu sedang offline'), findsOneWidget);
  });

  testWidgets('picker sheet keeps the caller locale (gallery override)', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: simpulTheme(Brightness.light),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Localizations.override(
            context: context,
            locale: const Locale('id'),
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => showPickerSheet<String>(
                  context,
                  title: 'Pilih',
                  groups: const [],
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Batal'), findsOneWidget);
  });

  testWidgets('numpad digits have accessible names', (tester) async {
    await pump(
      tester,
      AmountNumpad(minor: 0, currency: 'IDR', onChanged: (_) {}),
    );
    expect(find.bySemanticsLabel('1'), findsOneWidget);
    expect(find.bySemanticsLabel('000'), findsOneWidget);
  });
}
