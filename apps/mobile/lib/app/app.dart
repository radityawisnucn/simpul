import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design/simpul_theme.dart';
import '../l10n/gen/app_localizations.dart';
import 'locale_controller.dart';
import 'router.dart';

class SimpulApp extends ConsumerWidget {
  /// [locale] pins the language (tests); null follows the device.
  const SimpulApp({super.key, this.locale});

  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: locale ?? ref.watch(localeControllerProvider).value,
      theme: simpulTheme(Brightness.light),
      darkTheme: simpulTheme(Brightness.dark),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
