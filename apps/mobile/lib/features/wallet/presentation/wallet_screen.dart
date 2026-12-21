import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../fx/presentation/rate_caption.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/wallet_card.dart';

/// "2 pocket", or that there is none.
String pocketCount(AppLocalizations l10n, WalletView w) => w.pockets.isEmpty
    ? l10n.reviewNoPocket
    : l10n.donePockets(w.pockets.length);

/// S90: the total and every Wallet card.
class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final view = ref.watch(moneyViewProvider);
    final wallets = view.wallets;
    final pockets = wallets.fold(0, (sum, w) => sum + w.pockets.length);
    final budgets = wallets.fold(
      0,
      (sum, w) =>
          sum +
          w.budgets.length +
          w.pockets.fold(0, (s, p) => s + p.budgets.length),
    );

    return SimpulPage(
      title: l10n.navWallet,
      children: wallets.isEmpty
          ? [Text(l10n.walletsNone, style: theme.textTheme.bodyLarge)]
          : [
              Text(l10n.walletsTotal, style: muted),
              Semantics(
                identifier: SemanticsIds.walletTotalText,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    formatMoney(
                      view.totalMinor,
                      view.currency,
                      l10n.localeName,
                    ),
                    style: theme.textTheme.headlineLarge,
                  ),
                ),
              ),
              if (view.fx case final fx?)
                RateCaption(
                  fx: fx,
                  rateId: SemanticsIds.walletRateText,
                  staleId: SemanticsIds.walletRateStaleText,
                  style: muted,
                  align: TextAlign.start,
                ),
              if (view.totalLeavesOutForeign)
                Semantics(
                  identifier: SemanticsIds.walletTotalNoteText,
                  child: Text(l10n.fxTotalPartial, style: muted),
                ),
              Text(
                [
                  l10n.walletsCount(wallets.length),
                  l10n.donePockets(pockets),
                  l10n.doneBudgets(budgets),
                ].join(' · '),
                style: muted,
              ),
              const SizedBox(height: 12),
              if (ref.watch(serverUserProvider) != null)
                Semantics(
                  container: true,
                  identifier: SemanticsIds.walletAddButton,
                  child: OutlinedButton(
                    onPressed: () => context.push('/wallets/new'),
                    child: Text(l10n.walletsAdd),
                  ),
                ),
              const SizedBox(height: 16),
              WalletStack(
                cards: [
                  // The first Wallet lies in front, as in the mockup.
                  for (final w in wallets.reversed)
                    (
                      id: '${SemanticsIds.walletCardItem}.${w.id}',
                      skin: institutionFor(w.institutionCode),
                      title: w.institutionName,
                      name: w.name,
                      balance: formatMoney(
                        w.balanceMinor,
                        w.currency,
                        l10n.localeName,
                      ),
                      note: pocketCount(l10n, w),
                      onTap: () => context.go('/wallet/${w.id}'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(l10n.walletTabHint, style: muted),
            ],
    );
  }
}
