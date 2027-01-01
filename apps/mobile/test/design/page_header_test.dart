import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/check_card.dart';
import 'package:simpul/core/design/simpul_page.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

import '../support/pump_app.dart';

Future<void> _show(WidgetTester tester, Widget page, {double text = 1}) async {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    MaterialApp(
      theme: simpulTheme(Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: page,
    ),
  );
}

void main() {
  const action = SizedBox.square(key: ValueKey('action'), dimension: 44);

  testWidgets('the title stands beside the back button, actions at the right', (
    tester,
  ) async {
    await _show(
      tester,
      SimpulPage(
        title: 'Tagihan',
        backId: 'back',
        onBack: () {},
        trailing: action,
        children: const [Text('isi')],
      ),
    );
    final back = tester.getRect(byId('back'));
    final title = tester.getRect(find.text('Tagihan'));
    final end = tester.getRect(find.byKey(const ValueKey('action')));
    expect(title.center.dy, closeTo(back.center.dy, 1));
    expect(title.left - back.right, inInclusiveRange(4, 16));
    expect(end.right, 304);
    expect(
      tester.getTopLeft(find.text('isi')).dy,
      inInclusiveRange(back.bottom, back.bottom + 24),
    );
  });

  testWidgets('a page that closes with a cross is still a page', (
    tester,
  ) async {
    await _show(
      tester,
      SimpulPage(
        title: 'Baru',
        backIcon: Icons.close,
        backId: 'back',
        onBack: () {},
        children: const [],
      ),
    );
    // Beside the cross and at 20, not small in the middle.
    final title = tester.widget<Text>(find.text('Baru'));
    expect((title.textAlign, title.style!.fontSize), (null, 20));
  });

  for (final centered in [false, true]) {
    testWidgets('a long title in large text keeps the actions on the screen, '
        'centred: $centered', (tester) async {
      await _show(
        tester,
        text: 2,
        SimpulPage(
          title: 'Bank Rakyat Indonesia · Tabungan bersama keluarga',
          centered: centered,
          backId: 'back',
          onBack: () {},
          trailing: action,
          children: const [],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byKey(const ValueKey('action'))).right,
        lessThanOrEqualTo(320),
      );
    });
  }

  testWidgets('a step of setup asks on the row of the back button', (
    tester,
  ) async {
    await _show(
      tester,
      SimpulPage(
        centered: true,
        title: 'Kapan gajian?',
        backId: 'back',
        onBack: () {},
        children: const [],
      ),
    );
    final title = tester.getRect(find.text('Kapan gajian?'));
    expect(title.center.dx, closeTo(160, 1));
    expect(title.center.dy, closeTo(tester.getCenter(byId('back')).dy, 1));
  });

  testWidgets('a box is rounded and in the accent, also one that is fixed', (
    tester,
  ) async {
    await _show(
      tester,
      Scaffold(
        body: CheckCard(
          rows: [
            (id: 'a', label: 'Bank', on: true, onTap: () {}),
            (id: 'b', label: 'Kas', on: true, onTap: null),
          ],
        ),
      ),
    );
    final theme = Theme.of(tester.element(find.byType(CheckCard)));
    final box = theme.checkboxTheme;
    expect(
      box.shape,
      isA<RoundedRectangleBorder>().having(
        (s) => s.borderRadius,
        'radius',
        BorderRadius.circular(6),
      ),
    );
    Color? fill(Set<WidgetState> states) => box.fillColor?.resolve(states);
    expect(fill({WidgetState.selected}), theme.colorScheme.primary);
    expect(
      fill({WidgetState.selected, WidgetState.disabled})?.withValues(alpha: 1),
      theme.colorScheme.primary,
    );
  });
}
