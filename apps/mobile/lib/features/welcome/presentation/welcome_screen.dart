import 'package:flutter/material.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  identifier: SemanticsIds.welcomeTryDemoButton,
                  child: FilledButton(
                    onPressed: () {},
                    child: Text(l10n.welcomeTryDemo),
                  ),
                ),
                const SizedBox(height: 24),
                Text(l10n.welcomeNotice, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
