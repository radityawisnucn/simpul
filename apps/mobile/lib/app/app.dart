import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/gen/app_localizations.dart';
import 'router.dart';

class SimpulApp extends StatefulWidget {
  /// [locale] pins the language (tests); null follows the device.
  const SimpulApp({super.key, this.locale});

  final Locale? locale;

  @override
  State<SimpulApp> createState() => _SimpulAppState();
}

class _SimpulAppState extends State<SimpulApp> {
  final GoRouter _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: widget.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
    );
  }
}
