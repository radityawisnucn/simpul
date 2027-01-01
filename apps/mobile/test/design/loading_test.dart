import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/loading.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

import '../support/pump_app.dart';

Future<void> _show(
  WidgetTester tester, {
  VoidCallback? onRetry,
  bool still = false,
}) => tester.pumpWidget(
  MediaQuery(
    data: MediaQueryData(disableAnimations: still),
    child: MaterialApp(
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Loading(
          onRetry: onRetry ?? () {},
          child: const Column(children: [Bone(width: 120), SkeletonRows(2)]),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('bones shimmer and are read as one word', (tester) async {
    await _show(tester);
    expect(find.byType(Bone), findsWidgets);
    expect(tester.hasRunningAnimations, isTrue);
    expect(find.bySemanticsLabel('Memuat'), findsOneWidget);
  });

  testWidgets('with reduced motion they stand still', (tester) async {
    await _show(tester, still: true);
    expect(find.byType(Bone), findsWidgets);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('after seven seconds there is a way out, and the skeleton '
      'starts again', (tester) async {
    var asked = 0;
    await _show(tester, onRetry: () => asked++);
    await tester.pump(const Duration(milliseconds: 6900));
    expect(byId(SemanticsIds.loadingSlowText), findsNothing);
    await tester.pump(const Duration(milliseconds: 200));
    expect(byId(SemanticsIds.loadingSlowText), findsOneWidget);
    expect(find.byType(Bone), findsNothing);
    expect(asked, 0, reason: 'it never asks by itself');

    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    expect(asked, 1);
    expect(find.byType(Bone), findsWidgets);
    await tester.pump(const Duration(milliseconds: 6900));
    expect(byId(SemanticsIds.loadingSlowText), findsNothing);
    await tester.pump(const Duration(milliseconds: 200));
    expect(byId(SemanticsIds.loadingSlowText), findsOneWidget);
  });

  testWidgets('leaving before that leaves nothing behind', (tester) async {
    await _show(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 8));
    expect(tester.takeException(), isNull);
  });
}
