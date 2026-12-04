import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/core/design/tokens.g.dart';
import 'package:simpul/core/design/widgets/amplop_row.dart';
import 'package:simpul/core/design/widgets/empty_state.dart';
import 'package:simpul/core/design/widgets/free_funds_banner.dart';
import 'package:simpul/core/design/widgets/nav_pill.dart';
import 'package:simpul/core/design/widgets/stat_tile.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: simpulTheme(Brightness.light),
    locale: const Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  ),
);

/// Finds a Text whose content equals [s] once wrap hints (U+200B) are removed.
Finder findMoney(String s) => find.byWidgetPredicate(
  (w) => w is Text && w.data?.replaceAll('\u200B', '') == s,
);

FreeFundsBanner banner(int amount) => FreeFundsBanner(
  amountMinor: amount,
  currency: 'IDR',
  segments: [(color: simpulAmplopLight[0], minor: 500000)],
  onAllocate: () {},
  onFix: () {},
);

void main() {
  group('FreeFundsBanner', () {
    testWidgets('above zero: indigo hero card, yellow amount (D-60)', (
      tester,
    ) async {
      await pump(tester, banner(1240000));
      expect(tester.widget<Card>(find.byType(Card)).color, simpulLight.hero);
      final amount = tester.widget<Text>(findMoney('Rp1.240.000'));
      expect(amount.style!.color, simpulLight.accent);
    });

    testWidgets('above zero shows amount and only Alokasikan', (tester) async {
      await pump(tester, banner(1240000));
      expect(findMoney('Rp1.240.000'), findsOneWidget);
      expect(
        find.bySemanticsIdentifier(SemanticsIds.homeAllocateButton),
        findsOneWidget,
      );
      expect(
        find.bySemanticsIdentifier(SemanticsIds.homeFixFreeFundsButton),
        findsNothing,
      );
    });

    testWidgets('zero says everything has an Amplop, no button', (
      tester,
    ) async {
      await pump(tester, banner(0));
      expect(find.text('Semua uang sudah punya Amplop'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('negative shows minus, warning text and Perbaiki', (
      tester,
    ) async {
      await pump(tester, banner(-45000));
      expect(findMoney('\u2212Rp45.000'), findsOneWidget);
      expect(find.text('Ada Amplop yang lebih dari uangnya'), findsOneWidget);
      expect(
        find.bySemanticsIdentifier(SemanticsIds.homeFixFreeFundsButton),
        findsOneWidget,
      );
      final card = tester.widget<Card>(find.byType(Card));
      expect(card.color, simpulLight.overspentContainer);
    });
  });

  group('AmplopRow', () {
    testWidgets('shows spent of budget and the remaining amount', (
      tester,
    ) async {
      await pump(
        tester,
        AmplopRow(
          name: 'Makan harian',
          color: simpulAmplopLight[1],
          spentMinor: 300000,
          budgetMinor: 1000000,
          currency: 'IDR',
        ),
      );
      expect(findMoney('Rp300.000 dari Rp1.000.000'), findsOneWidget);
      expect(findMoney('Rp700.000'), findsOneWidget);
      expect(find.text('MH'), findsOneWidget);
    });

    testWidgets('overspent says Lebih in the overspent color', (tester) async {
      await pump(
        tester,
        AmplopRow(
          name: 'Transport',
          color: simpulAmplopLight[2],
          spentMinor: 1100000,
          budgetMinor: 1000000,
          currency: 'IDR',
        ),
      );
      final label = tester.widget<Text>(find.text('Lebih'));
      final amount = tester.widget<Text>(findMoney('Rp100.000'));
      expect(label.style!.color, simpulLight.overspent);
      expect(amount.style!.color, simpulLight.overspent);
      // Flush right: the amount ends at the row's right padding.
      final width =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      expect(
        tester.getRect(findMoney('Rp100.000')).right,
        closeTo(width - 20, 1),
      );
    });

    testWidgets('at 2x text the amount stacks under the name', (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await pump(
        tester,
        MediaQuery.withClampedTextScaling(
          minScaleFactor: 2,
          maxScaleFactor: 2,
          child: AmplopRow(
            name: 'Makan harian',
            color: simpulAmplopLight[1],
            spentMinor: 300000,
            budgetMinor: 1000000,
            currency: 'IDR',
          ),
        ),
      );
      final name = tester.getRect(find.text('Makan harian'));
      final amount = tester.getRect(findMoney('Rp700.000'));
      expect(amount.top, greaterThan(name.bottom));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a 13-digit amount does not squeeze the name at 375 pt', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1125, 2436);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await pump(
        tester,
        AmplopRow(
          name: 'Dana darurat',
          color: simpulAmplopLight[6],
          spentMinor: 0,
          budgetMinor: 1234567890123,
          currency: 'IDR',
        ),
      );
      final amount = tester.getSize(findMoney('Rp1.234.567.890.123'));
      expect(amount.width, lessThanOrEqualTo(375 * 0.4));
    });

    testWidgets('zero budget renders without dividing by zero', (tester) async {
      await pump(
        tester,
        AmplopRow(
          name: 'Baru',
          color: simpulAmplopLight[3],
          spentMinor: 0,
          budgetMinor: 0,
          currency: 'IDR',
        ),
      );
      expect(tester.takeException(), isNull);
      expect(findMoney('Rp0 dari Rp0'), findsOneWidget);
    });
  });

  testWidgets('EmptyState: two-tone lines and one action', (tester) async {
    var tapped = false;
    await pump(
      tester,
      EmptyState(
        line1: 'Belum ada Amplop.',
        line2: 'Buat Amplop pertamamu.',
        actionLabel: 'Buat Amplop',
        actionId: SemanticsIds.galleryEmptyStateButton,
        onAction: () => tapped = true,
      ),
    );
    final l1 = tester.widget<Text>(find.text('Belum ada Amplop.'));
    final l2 = tester.widget<Text>(find.text('Buat Amplop pertamamu.'));
    expect(l1.style!.color, simpulLight.textSecondary);
    expect(l2.style!.color, simpulLight.textPrimary);
    await tester.tap(find.text('Buat Amplop'));
    expect(tapped, isTrue);
  });

  testWidgets('StatTile: lavender tile with label and value', (tester) async {
    await pump(
      tester,
      const StatTile(
        icon: Icons.today_outlined,
        label: 'Rata-rata per hari',
        value: 'Rp85.000',
      ),
    );
    expect(find.text('Rata-rata per hari'), findsOneWidget);
    final box = tester.widget<Container>(
      find
          .ancestor(of: find.text('Rp85.000'), matching: find.byType(Container))
          .first,
    );
    expect(
      (box.decoration! as BoxDecoration).color,
      simpulLight.primaryContainer,
    );
  });

  testWidgets('NavPill: every tab labeled, active is yellow, tap selects', (
    tester,
  ) async {
    var selected = 0;
    await pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => NavPill(
          labels: const ['Home', 'Amplop', 'Kekayaan', 'Lainnya'],
          icons: const [
            Icons.home_outlined,
            Icons.mail_outline,
            Icons.account_balance_wallet_outlined,
            Icons.more_horiz,
          ],
          selected: selected,
          onSelect: (i) => setState(() => selected = i),
        ),
      ),
    );
    for (final l in ['Home', 'Amplop', 'Kekayaan', 'Lainnya']) {
      expect(find.text(l), findsOneWidget);
    }
    await tester.tap(find.text('Amplop'));
    await tester.pump();
    expect(selected, 1);
    final active = tester.widget<AnimatedContainer>(
      find.ancestor(
        of: find.text('Amplop'),
        matching: find.byType(AnimatedContainer),
      ),
    );
    expect((active.decoration! as BoxDecoration).color, simpulLight.accent);
  });
}
