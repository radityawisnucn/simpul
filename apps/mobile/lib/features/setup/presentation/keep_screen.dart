import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/accented.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/account_choices.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../welcome/presentation/welcome_controller.dart';
import '../domain/setup_draft.dart';
import 'keep_art.dart';
import 'setup_controller.dart';

/// The last step before Home for someone without a session: how to keep what
/// was filled in. Signing in leads the router on to save it (ADR-0034).
class KeepScreen extends ConsumerStatefulWidget {
  const KeepScreen({super.key});

  @override
  ConsumerState<KeepScreen> createState() => _KeepScreenState();
}

class _KeepScreenState extends ConsumerState<KeepScreen> {
  var _anonymous = false;

  void _keep() => ref.read(setupControllerProvider.notifier).keeping = true;

  void _goOn({required bool fits}) {
    setState(() => _anonymous = true);
    // A demo that cannot take the draft would strand it: say so instead.
    if (!fits) return;
    _keep();
    ref.read(welcomeControllerProvider.notifier).startDemo();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(welcomeControllerProvider);
    final draft = ref.watch(setupControllerProvider);
    final fits = draft.fitsDemo;

    return LastStep(
      draft: draft,
      onBack: () => context.go('/setup/review'),
      text: l10n.keepTitle,
      children: [
        AccountChoices(
          onAccount: _keep,
          onAnonymous: () => _goOn(fits: fits),
          busy: state.isLoading,
        ),
        if (_anonymous && (!fits || state.hasError))
          Semantics(
            identifier: SemanticsIds.setupKeepErrorText,
            liveRegion: true,
            child: Text(
              !fits
                  ? l10n.keepDemoLimit(demoMaxAccounts, demoMaxBudgets)
                  : demoMessage(l10n, state.error!),
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}

/// How setup ends, with an account or without one, in the first Space or in a
/// new one: the picture, a headline, and the way on (ADR-0072).
class LastStep extends StatelessWidget {
  const LastStep({
    super.key,
    required this.draft,
    required this.text,
    required this.children,
    this.onBack,
  });

  final SetupDraft draft;
  final String text;
  final List<Widget> children;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SimpulPage(
      centered: true,
      backId: SemanticsIds.setupBackButton,
      onBack: onBack,
      children: [
        KeepArt(draft: draft),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Accented(AppLocalizations.of(context).keepHeadline),
        ),
        const SizedBox(height: 6),
        Text(
          text,
          style: theme.textTheme.bodyLarge!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        ...children,
      ],
    );
  }
}
