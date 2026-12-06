import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/config.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'welcome_controller.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(welcomeControllerProvider);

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
                    onPressed: state.isLoading
                        ? null
                        : () => ref
                              .read(welcomeControllerProvider.notifier)
                              .startDemo(),
                    child: Text(l10n.welcomeTryDemo),
                  ),
                ),
                const SizedBox(height: 8),
                Semantics(
                  identifier: SemanticsIds.welcomeLoginButton,
                  child: OutlinedButton(
                    onPressed: () => context.go('/login'),
                    child: Text(l10n.login),
                  ),
                ),
                const SizedBox(height: 8),
                Semantics(
                  identifier: SemanticsIds.welcomeRegisterButton,
                  child: OutlinedButton(
                    onPressed: () => context.go('/register'),
                    child: Text(l10n.register),
                  ),
                ),
                if (state.hasError) ...[
                  const SizedBox(height: 16),
                  Semantics(
                    identifier: SemanticsIds.welcomeErrorText,
                    child: Text(l10n.errorGeneric),
                  ),
                ],
                const SizedBox(height: 24),
                Semantics(
                  identifier: SemanticsIds.welcomeNoticeText,
                  child: Text(l10n.welcomeNotice, textAlign: TextAlign.center),
                ),
                // Debug builds only (ADR-0014); literal label, users never see it.
                if (galleryEnabled) ...[
                  const SizedBox(height: 24),
                  Semantics(
                    identifier: SemanticsIds.welcomeGalleryButton,
                    child: TextButton(
                      onPressed: () => context.go('/dev/gallery'),
                      child: const Text('Buka galeri desain (debug)'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
