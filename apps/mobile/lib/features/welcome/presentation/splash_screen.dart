import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';

/// Shown while the session restores. No logo until the owner supplies one.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.primary,
      body: Center(
        child: Text(
          AppLocalizations.of(context).appTitle,
          style: theme.textTheme.headlineLarge!.copyWith(
            color: theme.colorScheme.onPrimary,
          ),
        ),
      ),
    );
  }
}
