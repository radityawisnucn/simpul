import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../welcome/presentation/welcome_controller.dart';
import '../domain/setup_draft.dart';
import 'setup_controller.dart';
import 'setup_step.dart';

enum _Keep { account, login, anonymous }

/// The last step before Home for someone without a session: how to keep what
/// was filled in. Signing in leads the router on to save it (ADR-0034).
class KeepScreen extends ConsumerStatefulWidget {
  const KeepScreen({super.key});

  @override
  ConsumerState<KeepScreen> createState() => _KeepScreenState();
}

class _KeepScreenState extends ConsumerState<KeepScreen> {
  var _keep = _Keep.account;

  void _next() {
    ref.read(setupControllerProvider.notifier).keeping = true;
    switch (_keep) {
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
    final state = ref.watch(welcomeControllerProvider);
    // A demo that cannot take the draft would strand it: say so before.
    final tooMuch =
        _keep == _Keep.anonymous &&
        !ref.watch(setupControllerProvider).fitsDemo;
    return SetupStep(
      title: l10n.keepTitle,
      backId: SemanticsIds.setupBackButton,
      onBack: () => context.go('/setup/review'),
      actions: [
        Semantics(
          identifier: SemanticsIds.setupNextButton,
          child: FilledButton(
            onPressed: state.isLoading || tooMuch ? null : _next,
            child: Text(l10n.next),
          ),
        ),
      ],
      children: [
        for (final (keep, id, title, hint) in [
          (
            _Keep.account,
            SemanticsIds.setupKeepAccountItem,
            l10n.keepAccount,
            l10n.keepAccountHint,
          ),
          (
            _Keep.login,
            SemanticsIds.setupKeepLoginItem,
            l10n.login,
            l10n.keepLoginHint,
          ),
          (
            _Keep.anonymous,
            SemanticsIds.setupKeepAnonymousItem,
            l10n.keepAnonymous,
            l10n.keepAnonymousHint,
          ),
        ])
          SetupChoice(
            id: id,
            title: title,
            hint: hint,
            selected: _keep == keep,
            onTap: () => setState(() => _keep = keep),
          ),
        if (tooMuch || state.hasError && _keep == _Keep.anonymous) ...[
          const SizedBox(height: 16),
          Semantics(
            identifier: SemanticsIds.setupKeepErrorText,
            liveRegion: true,
            child: Text(
              tooMuch
                  ? l10n.keepDemoLimit(demoMaxAccounts, demoMaxBudgets)
                  : demoMessage(l10n, state.error!),
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ],
    );
  }
}
