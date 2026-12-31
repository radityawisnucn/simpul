import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design/phone_frame.dart';
import '../core/design/simpul_theme.dart';
import '../features/money_view/money_view_provider.dart';
import '../features/tour/presentation/tour_overlay.dart';
import '../l10n/gen/app_localizations.dart';
import 'config.dart';
import 'locale_controller.dart';
import 'router.dart';

class SimpulApp extends ConsumerWidget {
  /// [locale] pins the language (tests); null follows the device.
  const SimpulApp({super.key, this.locale});

  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keeps the money chain listened across sign-out and sign-in: resumed
    // inside the tab shell's build, it would refresh the scope mid-build.
    // Server data still loads only for an onboarded user off the sample.
    ref.listen(moneyLoadProvider, (_, _) {});
    ref.watch(resumeRefreshProvider);
    final staging = ref.watch(stagingBuildProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: locale ?? ref.watch(effectiveLocaleProvider),
      theme: simpulTheme(Brightness.light),
      darkTheme: simpulTheme(Brightness.dark),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        final app = PhoneFrame(child: TourOverlay(child: child!));
        if (!staging) return app;
        // Spec 15.1. Top start: debug builds put their own ribbon at top end.
        return Banner(
          message: AppLocalizations.of(context).stagingBanner,
          location: BannerLocation.topStart,
          child: app,
        );
      },
    );
  }
}
