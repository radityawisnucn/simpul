import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/motion.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../welcome/presentation/welcome_controller.dart';
import '../domain/setup_draft.dart';
import 'keep_art.dart';
import 'setup_controller.dart';

enum _Keep { account, login, anonymous }

/// The last step before Home for someone without a session: how to keep what
/// was filled in. Signing in leads the router on to save it (ADR-0034).
class KeepScreen extends ConsumerStatefulWidget {
  const KeepScreen({super.key});

  @override
  ConsumerState<KeepScreen> createState() => _KeepScreenState();
}

class _KeepScreenState extends ConsumerState<KeepScreen> {
  /// The one tapped last, for its message.
  _Keep? _keep;

  void _pick(_Keep keep, {required bool fits}) {
    setState(() => _keep = keep);
    // A demo that cannot take the draft would strand it: say so instead.
    if (keep == _Keep.anonymous && !fits) return;
    ref.read(setupControllerProvider.notifier).keeping = true;
    switch (keep) {
      case _Keep.account:
        context.push('/register');
      case _Keep.login:
        context.push('/login');
      case _Keep.anonymous:
        ref.read(welcomeControllerProvider.notifier).startDemo();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final state = ref.watch(welcomeControllerProvider);
    final draft = ref.watch(setupControllerProvider);
    final fits = draft.fitsDemo;
    final tooMuch = _keep == _Keep.anonymous && !fits;
    final busy = state.isLoading;

    return SimpulPage(
      centered: true,
      backId: SemanticsIds.setupBackButton,
      onBack: () => context.go('/setup/review'),
      children: [
        KeepArt(draft: draft),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text.rich(
            TextSpan(
              text: '${l10n.keepHeadline} ',
              children: [
                TextSpan(
                  text: l10n.keepHeadlineAccent,
                  style: TextStyle(color: colors.primary),
                ),
              ],
            ),
            style: theme.textTheme.headlineLarge,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.keepTitle,
          style: theme.textTheme.bodyLarge!.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        for (final (keep, id, icon, title, hint) in [
          (
            _Keep.account,
            SemanticsIds.setupKeepAccountItem,
            Icons.person_add_alt_1_outlined,
            l10n.keepAccount,
            l10n.keepAccountHint,
          ),
          (
            _Keep.login,
            SemanticsIds.setupKeepLoginItem,
            Icons.login,
            l10n.login,
            l10n.keepLoginHint,
          ),
          (
            _Keep.anonymous,
            SemanticsIds.setupKeepAnonymousItem,
            Icons.hourglass_bottom,
            l10n.keepAnonymous,
            l10n.keepAnonymousHint,
          ),
        ])
          _KeepCard(
            id: id,
            icon: icon,
            title: title,
            hint: hint,
            // The one that keeps everything stands out.
            main: keep == _Keep.account,
            busy: busy && keep == _Keep.anonymous,
            onTap: busy ? null : () => _pick(keep, fits: fits),
          ),
        if (tooMuch || state.hasError && _keep == _Keep.anonymous)
          Semantics(
            identifier: SemanticsIds.setupKeepErrorText,
            liveRegion: true,
            child: Text(
              tooMuch
                  ? l10n.keepDemoLimit(demoMaxAccounts, demoMaxBudgets)
                  : demoMessage(l10n, state.error!),
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.error),
            ),
          ),
      ],
    );
  }
}

/// One way on, as wide as the screen; a tap takes it.
class _KeepCard extends StatelessWidget {
  const _KeepCard({
    required this.id,
    required this.icon,
    required this.title,
    required this.hint,
    required this.main,
    required this.busy,
    required this.onTap,
  });

  final String id;
  final IconData icon;
  final String title;
  final String hint;
  final bool main;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ink = main ? colors.surface : colors.onSurface;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MergeSemantics(
        child: Semantics(
          identifier: id,
          button: true,
          enabled: onTap != null,
          child: PressScale(
            child: Material(
              color: main ? colors.onSurface : colors.surface,
              borderRadius: BorderRadius.circular(28),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  child: Row(
                    spacing: 16,
                    children: [
                      SizedBox.square(
                        dimension: 24,
                        child: busy
                            ? CircularProgressIndicator(
                                strokeWidth: 2,
                                color: ink,
                              )
                            : Icon(icon, color: ink),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            Text(
                              title,
                              style: theme.textTheme.titleMedium!.copyWith(
                                color: ink,
                              ),
                            ),
                            Text(
                              hint,
                              style: theme.textTheme.bodySmall!.copyWith(
                                color: main
                                    ? colors.surface.withValues(alpha: 0.75)
                                    : colors.onSurfaceVariant,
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
    );
  }
}
