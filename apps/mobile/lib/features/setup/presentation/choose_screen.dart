import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/appear.dart';
import '../../../core/design/big_button.dart';
import '../../../core/design/button_flight.dart';
import '../../../core/design/motion.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../../spaces/presentation/space_menu.dart';
import '../domain/setup_draft.dart';
import '../domain/setup_path.dart';
import 'setup_controller.dart';

(IconData, String, String) _about(AppLocalizations l10n, SetupPick p) =>
    switch (p) {
      SetupPick.wallets => (
        Icons.account_balance_wallet_outlined,
        l10n.setupPickWallets,
        l10n.setupPickWalletsHint,
      ),
      SetupPick.budgets => (
        Icons.pie_chart_outline,
        l10n.setupPickBudgets,
        l10n.setupPickBudgetsHint,
      ),
      SetupPick.goals => (
        Icons.flag_outlined,
        l10n.targetsTitle,
        l10n.setupPickGoalsHint,
      ),
      SetupPick.bills => (
        Icons.receipt_long_outlined,
        l10n.setupPickBills,
        l10n.setupPickBillsHint,
      ),
      SetupPick.assets => (
        Icons.show_chart,
        l10n.setupPickAssets,
        l10n.setupPickAssetsHint,
      ),
      SetupPick.cards => (
        Icons.card_membership,
        l10n.moreCards,
        l10n.setupPickCardsHint,
      ),
    };

/// The first question: what to set up now (ADR-0069). The steps follow in the
/// order of the cards.
class ChooseScreen extends ConsumerWidget {
  const ChooseScreen({super.key});

  static const path = '/setup/choose';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final picks = ref.watch(setupControllerProvider.select((d) => d.picks));
    final me = ref.watch(sessionControllerProvider).value;
    final big = theme.textTheme.headlineLarge!;

    return SimpulPage(
      centered: true,
      backId: SemanticsIds.setupBackButton,
      onBack: me == null ? () => context.go('/welcome') : null,
      actions: [
        FlightTarget(
          child: BigButton(
            id: SemanticsIds.setupNextButton,
            label: l10n.next,
            main: true,
            onTap: () => context.go(stepAfter(path, picks)),
          ),
        ),
        // The way back from a new Space, and to the sample data.
        if (me != null)
          Semantics(
            identifier: SemanticsIds.setupSpaceButton,
            child: Builder(
              builder: (button) => TextButton(
                onPressed: () => showSpaceMenu(button, more: false),
                child: Text(l10n.spacesTitle),
              ),
            ),
          ),
        // Without it a signed-in user cannot leave setup.
        if (me != null)
          Semantics(
            identifier: SemanticsIds.setupLogoutButton,
            child: TextButton(
              onPressed: () async {
                ref.read(setupControllerProvider.notifier).drop();
                await ref.read(sessionControllerProvider.notifier).logout();
                // Setup is open to a signed-out user too.
                if (context.mounted) context.go('/welcome');
              },
              child: Text(l10n.logout),
            ),
          ),
      ],
      children: [
        Appear(
          index: 0,
          child: Semantics(
            header: true,
            child: Text.rich(
              TextSpan(
                text: '${l10n.setupChooseTitle}\n',
                children: [
                  TextSpan(
                    text: l10n.setupChooseTitleRest,
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
              style: big,
            ),
          ),
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, box) {
            // Large text needs the whole width.
            final single =
                box.maxWidth < MediaQuery.textScalerOf(context).scale(280);
            final rows = [
              for (var i = 0; i < SetupPick.values.length; i += single ? 1 : 2)
                SetupPick.values.skip(i).take(single ? 1 : 2),
            ];
            return Column(
              spacing: 10,
              children: [
                for (final (i, row) in rows.indexed)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 10,
                      children: [
                        for (final (j, p) in row.indexed)
                          Expanded(
                            child: Appear(
                              index: 2 + 2 * i + j,
                              child: _PickCard(
                                pick: p,
                                on: picks.contains(p),
                                // Everything else sits in a Wallet.
                                onTap: p == SetupPick.wallets
                                    ? null
                                    : () => ref
                                          .read(
                                            setupControllerProvider.notifier,
                                          )
                                          .apply(
                                            (d) => d.copyWith(
                                              picks: picks.contains(p)
                                                  ? ({...picks}..remove(p))
                                                  : {...picks, p},
                                            ),
                                          ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        Text(
          l10n.setupChooseHint,
          style: theme.textTheme.bodySmall!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _PickCard extends StatelessWidget {
  const _PickCard({required this.pick, required this.on, required this.onTap});

  final SetupPick pick;
  final bool on;

  /// Null for the one that is always on.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (icon, title, hint) = _about(AppLocalizations.of(context), pick);
    final ink = on ? colors.surface : colors.onSurface;
    final card = AnimatedContainer(
      duration: motionOf(context),
      curve: motionCurve,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: on ? colors.onSurface : colors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: on
                            ? colors.surface.withValues(alpha: 0.16)
                            : colors.secondaryContainer,
                      ),
                      child: Icon(icon, size: 20, color: ink),
                    ),
                    AnimatedSwitcher(
                      duration: motionOf(context),
                      switchInCurve: Curves.easeOutBack,
                      transitionBuilder: (child, t) =>
                          ScaleTransition(scale: t, child: child),
                      child: Icon(
                        on ? Icons.check_circle : Icons.radio_button_unchecked,
                        key: ValueKey(on),
                        color: on ? colors.surface : colors.outline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const Spacer(),
                Text(
                  title,
                  style: theme.textTheme.titleMedium!.copyWith(color: ink),
                ),
                Text(
                  hint,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: on
                        ? colors.surface.withValues(alpha: 0.75)
                        : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        identifier: '${SemanticsIds.setupPickItem}.${pick.name}',
        checked: on,
        enabled: onTap != null,
        child: onTap == null ? card : PressScale(child: card),
      ),
    );
  }
}
