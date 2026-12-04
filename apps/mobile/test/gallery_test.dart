import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/design/widgets/free_funds_banner.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

void main() {
  testWidgets('debug build serves /dev/gallery and the dark toggle works', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = buildRouter()..go('/dev/gallery');
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    Brightness brightness() =>
        Theme.of(tester.element(find.byType(FreeFundsBanner).first)).brightness;

    await tester.scrollUntilVisible(find.byType(FreeFundsBanner).first, 300);
    expect(brightness(), Brightness.light);

    await tester.tap(
      find.bySemanticsIdentifier(SemanticsIds.galleryDarkToggle),
    );
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);
  });
}
