import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/confirm_sheet.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

import '../support/pump_app.dart';

Future<List<bool>> _ask(WidgetTester tester, {double textScale = 1}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final said = <bool>[];
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('id'),
      theme: simpulTheme(Brightness.dark),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => said.add(
              await confirmSheet(
                context,
                subject: const SizedBox(key: Key('card'), height: 90),
                title: 'Hapus kartu Indomaret?',
                body: 'Nomornya ikut terhapus dan tidak bisa dikembalikan.',
                confirmLabel: 'Hapus kartu',
                confirmId: 'yes',
                cancelId: 'no',
              ),
            ),
            child: const Text('buka'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('buka'));
  await tester.pumpAndSettle();
  return said;
}

void main() {
  testWidgets('shows what goes, and both ways are as large', (tester) async {
    final said = await _ask(tester);
    expect(find.byKey(const Key('card')), findsOneWidget);
    expect(find.text('Hapus kartu Indomaret?'), findsOneWidget);
    expect(tester.getSize(byId('yes')), tester.getSize(byId('no')));

    await tester.tap(byId('yes'));
    await tester.pumpAndSettle();
    expect(said, [true]);
  });

  testWidgets('cancel and a tap beside it change nothing', (tester) async {
    final said = await _ask(tester);
    await tester.tap(byId('no'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(195, 40));
    await tester.pumpAndSettle();
    expect(said, [false, false]);
  });

  testWidgets('fits with large text', (tester) async {
    await _ask(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    expect(byId('no').hitTestable(), findsOneWidget);
  });
}
