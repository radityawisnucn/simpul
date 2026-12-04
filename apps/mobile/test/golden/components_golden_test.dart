@Tags(['golden'])
library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/core/design/widgets/amount_numpad.dart';
import 'package:simpul/core/design/widgets/amplop_row.dart';
import 'package:simpul/core/design/widgets/feedback.dart';
import 'package:simpul/core/design/widgets/monogram.dart';
import 'package:simpul/core/design/widgets/empty_state.dart';
import 'package:simpul/core/design/widgets/free_funds_banner.dart';
import 'package:simpul/features/gallery/presentation/mockups/home_mockup.dart';
import 'package:simpul/features/gallery/presentation/mockups/onboarding_mockup.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

/// Loads every bundled font (Plus Jakarta Sans, Material icons) so goldens
/// show real glyphs instead of the Ahem test font.
Future<void> loadBundledFonts() async {
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final family in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final f in (family['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(f['asset'] as String));
    }
    await loader.load();
  }
}

Widget components(BuildContext context) {
  final amplop = Theme.of(context).extension<SimpulColors>()!.amplop;
  final segments = [
    (color: amplop[0], minor: 1500000),
    (color: amplop[1], minor: 900000),
    (color: amplop[2], minor: 600000),
  ];
  Widget banner(int amount) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
    child: FreeFundsBanner(
      amountMinor: amount,
      currency: 'IDR',
      segments: segments,
      onAllocate: () {},
      onFix: () {},
    ),
  );
  return Column(
    children: [
      banner(1240000),
      banner(0),
      banner(-45000),
      AmplopRow(
        name: 'Makan harian',
        color: amplop[1],
        spentMinor: 650000,
        budgetMinor: 1500000,
        currency: 'IDR',
      ),
      AmplopRow(
        name: 'Transport',
        color: amplop[2],
        spentMinor: 1100000,
        budgetMinor: 1000000,
        currency: 'IDR',
      ),
      AmplopRow(
        name: 'Dana darurat',
        color: amplop[6],
        spentMinor: 0,
        budgetMinor: 1234567890123,
        currency: 'IDR',
      ),
      Padding(
        padding: const EdgeInsets.all(20),
        child: EmptyState(
          line1: 'Belum ada Amplop.',
          line2: 'Buat Amplop pertamamu.',
          actionLabel: 'Buat Amplop',
          actionId: 'golden.emptyState.button',
          onAction: () {},
        ),
      ),
    ],
  );
}

Widget entry(BuildContext context) {
  final amplop = Theme.of(context).extension<SimpulColors>()!.amplop;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            for (final (i, name) in [
              'Bank Central Asia',
              'GoPay',
              'Tunai',
            ].indexed)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Monogram(label: name, color: amplop[i * 3]),
              ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: AmountNumpad(
          minor: 1250000,
          currency: 'IDR',
          availableMinor: 2500000,
          onChanged: (_) {},
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(20),
        child: StaleRateCaption(date: DateTime(2026, 12, 2)),
      ),
      const OfflineBanner(),
      const SkeletonList(rows: 2),
      ErrorState(
        message: 'Gagal memuat Amplop.',
        requestId: 'req_7f3a',
        onRetry: () {},
      ),
    ],
  );
}

void main() {
  setUpAll(loadBundledFonts);

  for (final (prefix, builder) in [
    ('components', components),
    ('entry', entry),
  ]) {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 2.0]) {
        final name = '${prefix}_${brightness.name}_${scale.toInt()}x';
        testWidgets(name, (tester) async {
          tester.view.physicalSize = Size(
            390 * 3,
            (scale == 1 ? 1300 : 2900) * 3,
          );
          tester.view.devicePixelRatio = 3;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: simpulTheme(brightness),
              locale: const Locale('id'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                body: SafeArea(child: Builder(builder: builder)),
              ),
            ),
          );
          await expectLater(
            find.byType(Scaffold),
            matchesGoldenFile('goldens/$name.png'),
          );
        });
      }
    }
  }

  for (final (prefix, screen) in [
    ('onboarding', const OnboardingMockup()),
    ('home', const HomeMockup()),
  ]) {
    for (final brightness in Brightness.values) {
      final name = 'mockup_${prefix}_${brightness.name}';
      testWidgets(name, (tester) async {
        tester.view.physicalSize = const Size(375 * 3, 812 * 3);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: simpulTheme(brightness),
            locale: const Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: screen,
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/$name.png'),
        );
      });
    }
  }
}
