import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import 'knot_art.dart';
import 'welcome_controller.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final state = ref.watch(welcomeControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: SimpulPage.maxWidth),
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: Semantics(
                                identifier: SemanticsIds.welcomeLoginButton,
                                child: TextButton(
                                  onPressed: () => context.go('/login'),
                                  child: Text(l10n.login),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // 428 is what the rest of the screen needs; the
                            // art takes what is left so "Mulai" stays in view.
                            SizedBox(
                              height: math.max(
                                120,
                                math.min(
                                  KnotArt.size.height,
                                  box.maxHeight - 428,
                                ),
                              ),
                              child: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: KnotArt(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Semantics(
                              header: true,
                              child: Text(
                                l10n.welcomeHeadline,
                                style: theme.textTheme.headlineLarge,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.welcomeBody,
                              style: theme.textTheme.bodyLarge!.copyWith(
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 8,
                            children: [
                              if (state.hasError)
                                Semantics(
                                  identifier: SemanticsIds.welcomeErrorText,
                                  child: Text(
                                    formMessage(l10n, state.error, {
                                      'RATE_LIMITED': l10n.demoRateLimited,
                                    }, const {})!,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: theme.colorScheme.error,
                                    ),
                                  ),
                                ),
                              Semantics(
                                identifier: SemanticsIds.welcomeRegisterButton,
                                child: FilledButton(
                                  onPressed: () => context.go('/register'),
                                  child: Text(l10n.welcomeStart),
                                ),
                              ),
                              Semantics(
                                identifier: SemanticsIds.welcomeTryDemoButton,
                                child: TextButton(
                                  onPressed: state.isLoading
                                      ? null
                                      : () => ref
                                            .read(
                                              welcomeControllerProvider
                                                  .notifier,
                                            )
                                            .startDemo(),
                                  child: Text(l10n.welcomeTryDemo),
                                ),
                              ),
                              Semantics(
                                identifier: SemanticsIds.welcomeNoticeText,
                                child: Text(
                                  l10n.welcomeNotice,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodySmall!.copyWith(
                                    color: muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
