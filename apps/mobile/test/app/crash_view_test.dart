import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:simpul/app/crash_view.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('a screen that fails to build says so and can be reloaded', (
    tester,
  ) async {
    final builder = ErrorWidget.builder;
    ErrorWidget.builder = (_) => const CrashView();
    var broken = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          routerProvider.overrideWith(
            (ref) => GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) => Builder(
                    builder: (_) => broken
                        ? throw StateError('broken')
                        : const Text('back'),
                  ),
                ),
              ],
            ),
          ),
        ],
        child: Consumer(
          builder: (_, ref, _) => MaterialApp.router(
            locale: const Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: ref.watch(routerProvider),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    ErrorWidget.builder = builder;
    expect(tester.takeException(), isStateError);
    expect(byId(SemanticsIds.crashText), findsOneWidget);

    broken = false;
    await tester.tap(byId(SemanticsIds.crashReloadButton));
    await tester.pumpAndSettle();
    expect(find.text('back'), findsOneWidget);
  });
}
