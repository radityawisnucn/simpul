import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/big_button.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/account_choices.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/money.dart';
import 'setup_controller.dart';
import 'setup_extras.dart';
import 'keep_screen.dart' show LastStep;

/// O07: what was set up, then Home. For a Space that was saved in a session
/// that was there already; the first one ends on [KeepScreen].
class DoneScreen extends ConsumerWidget {
  const DoneScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    // Not watched: the draft goes as this screen leaves.
    final draft = ref.read(setupControllerProvider);
    final extras = ref.watch(setupExtrasProvider);
    String total(Iterable<String> currencies, int Function(String) minor) => [
      for (final c in currencies) exactMoney(minor(c), c, l10n.localeName),
    ].join(', ');

    void home() => ref.read(sessionControllerProvider.notifier).setupFinished();

    final budgetLeaves = draft.budgetLeaves;
    final free = total(
      {for (final l in budgetLeaves) l.wallet.currency},
      (c) => budgetLeaves
          .where((l) => l.wallet.currency == c)
          .fold(0, (sum, l) => sum + draft.freeFunds(l.id)),
    );
    final lines = [
      l10n.doneWallets(
        draft.wallets.length,
        total({for (final w in draft.wallets) w.currency}, draft.totalMinor),
      ),
      if (draft.accountCount > draft.wallets.length)
        l10n.donePockets(draft.accountCount - draft.wallets.length),
      if (draft.activeBudgets.isNotEmpty)
        l10n.doneBudgets(draft.activeBudgets.length),
      if (draft.activeGoals.isNotEmpty)
        l10n.doneExtras(draft.activeGoals.length, l10n.targetsTitle),
      if (budgetLeaves.isNotEmpty) l10n.freeFundsAmount(free),
      // What failed is told below, not here.
      if (extras.unsaved == 0) ...[
        for (final (count, name) in [
          (draft.activeBills.length, l10n.setupPickBills),
          (draft.activeAssets.length, l10n.setupPickAssets),
          (draft.activeCards.length, l10n.moreCards),
        ])
          if (count > 0) l10n.doneExtras(count, name),
      ],
    ];

    return LastStep(
      draft: draft,
      text: lines.join(' · '),
      children: [
        if (extras.unsaved > 0) ...[
          Semantics(
            identifier: SemanticsIds.setupDoneUnsavedText,
            liveRegion: true,
            child: Text(
              l10n.doneUnsaved(extras.unsaved),
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.error),
            ),
          ),
          Semantics(
            identifier: SemanticsIds.setupDoneRetryButton,
            child: TextButton(
              onPressed: extras.sending
                  ? null
                  : ref.read(setupExtrasProvider.notifier).retry,
              child: Text(extras.sending ? l10n.reviewSaving : l10n.moneyRetry),
            ),
          ),
          const SizedBox(height: 10),
        ],
        // Without an account it is asked again here, for a new Space too.
        if (ref.watch(sessionControllerProvider).value?.isDemo ?? false)
          AccountChoices(onAnonymous: extras.sending ? null : home)
        else
          BigButton(
            id: SemanticsIds.setupDoneHomeButton,
            label: l10n.doneHome,
            main: true,
            busy: extras.sending,
            onTap: extras.sending ? null : home,
          ),
      ],
    );
  }
}
