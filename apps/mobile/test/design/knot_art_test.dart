import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/simpul_theme.dart';
import 'package:simpul/core/design/tokens.dart';
import 'package:simpul/core/design/knot_art.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('knot art paints four threads and a knot, ${brightness.name}', (
      tester,
    ) async {
      final theme = simpulTheme(brightness);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // Tied and still hanging from its threads.
          home: const Center(child: KnotArt(t: AlwaysStoppedAnimation(0.5))),
        ),
      );
      final colors = theme.colorScheme;

      // Dot centres come from each parsed path, so they check the parser too.
      expect(
        find.descendant(
          of: find.byType(KnotArt),
          matching: find.byType(CustomPaint),
        ),
        paints
          ..path(color: colors.onSurface, strokeWidth: 3)
          ..circle(x: 5, y: 5, radius: 5, color: colors.onSurface)
          ..path(color: colors.primary, strokeWidth: 3)
          ..circle(x: 323, y: 27, radius: 5, color: colors.primary)
          ..path(color: Palet.amethyst300, strokeWidth: 3)
          ..circle(x: 9, y: 377, radius: 5, color: Palet.amethyst300)
          ..path(color: colors.onSurfaceVariant, strokeWidth: 3)
          ..circle(x: 319, y: 363, radius: 5, color: colors.onSurfaceVariant)
          ..path(color: colors.primary, strokeWidth: 4),
      );
    });
  }

  testWidgets('knot art ends on the logo alone', (tester) async {
    final theme = simpulTheme(Brightness.light);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Center(child: KnotArt(t: AlwaysStoppedAnimation(1))),
      ),
    );

    expect(find.byType(Text), findsNothing);
    final art = find.descendant(
      of: find.byType(KnotArt),
      matching: find.byType(CustomPaint),
    );
    expect(art, paints..path(color: theme.colorScheme.primary, strokeWidth: 9));
    expect(art, isNot(paints..circle()));
  });
}
