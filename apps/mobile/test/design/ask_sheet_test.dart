import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/ask_text_sheet.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

import '../support/pump_app.dart';

Widget _app(List<String?> said, {ThemeMode mode = ThemeMode.dark}) =>
    MaterialApp(
      locale: const Locale('id'),
      theme: simpulTheme(Brightness.light),
      darkTheme: simpulTheme(Brightness.dark),
      themeMode: mode,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => said.add(
              await askText(
                context,
                title: 'Nama Wallet',
                inputId: 'name',
                saveId: 'save',
                initial: 'Utama',
                maxLength: 40,
                ideas: const ['Harian', 'Gaji'],
                valid: (t) => t.trim().isNotEmpty,
              ),
            ),
            child: const Text('buka'),
          ),
        ),
      ),
    );

void main() {
  testWidgets('an idea fills the field, and nothing cannot be saved', (
    tester,
  ) async {
    final said = <String?>[];
    await tester.pumpWidget(_app(said));
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();

    await enter(tester, 'name', ' ');
    await tester.pump();
    await tester.tap(byId('save'));
    await tester.pumpAndSettle();
    expect(said, isEmpty);

    await tester.tap(byId('${SemanticsIds.askIdeaItem}.1'));
    await tester.pump();
    await tester.tap(byId('save'));
    await tester.pumpAndSettle();
    expect(said, ['Gaji']);
  });

  testWidgets('closing it says nothing', (tester) async {
    final said = <String?>[];
    await tester.pumpWidget(_app(said));
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.askCloseButton));
    await tester.pumpAndSettle();
    expect(said, [null]);
  });

  testWidgets('an open sheet follows a change of light and dark', (
    tester,
  ) async {
    Color ground() => tester
        .widgetList<Material>(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(Material),
          ),
        )
        .first
        .color!;
    await tester.pumpWidget(_app([]));
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    expect(ground().computeLuminance(), lessThan(0.1));

    await tester.pumpWidget(_app([], mode: ThemeMode.light));
    await tester.pumpAndSettle();
    expect(ground().computeLuminance(), greaterThan(0.8));
  });
}
