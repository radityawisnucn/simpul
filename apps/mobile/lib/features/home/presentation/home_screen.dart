import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';

/// Placeholder until onboarding (TKT-07).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(sessionControllerProvider).value;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (me != null)
                Semantics(
                  identifier: SemanticsIds.homeGreetingText,
                  child: Text(l10n.homeGreeting(me.displayName)),
                ),
              const SizedBox(height: 24),
              Semantics(
                identifier: SemanticsIds.homeLogoutButton,
                child: OutlinedButton(
                  onPressed: () =>
                      ref.read(sessionControllerProvider.notifier).logout(),
                  child: Text(l10n.logout),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
