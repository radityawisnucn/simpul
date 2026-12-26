import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../../money_view/money_view_provider.dart';

/// S23: the profile and the places without a tab of their own.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
    final me = ref.watch(sessionControllerProvider).value;
    final name = me?.displayName ?? '';
    final email = me?.email;
    final wallets = ref.watch(moneyViewProvider).wallets.length;

    return SimpulPage(
      compact: true,
      title: l10n.navMore,
      backId: SemanticsIds.moreBackButton,
      onBack: context.canPop() ? () => context.pop() : null,
      children: [
        SimpulCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: MergeSemantics(
              child: Row(
                spacing: 12,
                children: [
                  ExcludeSemantics(
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: colors.primaryContainer,
                      child: Text(
                        name.characters.take(1).toString().toUpperCase(),
                        textScaler: TextScaler.noScaling,
                        style: theme.textTheme.titleMedium!.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: theme.textTheme.titleMedium),
                        if (email != null && email.isNotEmpty)
                          Text(email, style: muted),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        RowCard(
          children: [
            NavRow(
              id: SemanticsIds.moreWalletButton,
              label: l10n.navWallet,
              value: '$wallets',
              onTap: () => context.go('/wallet'),
            ),
            NavRow(
              id: SemanticsIds.moreOverviewButton,
              label: l10n.overviewTitle,
              onTap: () => context.push('/overview'),
            ),
            NavRow(
              id: SemanticsIds.moreReportButton,
              label: l10n.moreReport,
              onTap: () => context.push('/report'),
            ),
            NavRow(
              id: SemanticsIds.moreBillsButton,
              label: l10n.moreBills,
              onTap: () => context.push('/bills'),
            ),
            NavRow(
              id: SemanticsIds.moreCardsButton,
              label: l10n.moreCards,
              onTap: () => context.push('/cards'),
            ),
            NavRow(
              id: SemanticsIds.moreSettingsButton,
              label: l10n.settings,
              onTap: () => context.push('/settings'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(l10n.noMoneyMoves, textAlign: TextAlign.center, style: muted),
      ],
    );
  }
}
