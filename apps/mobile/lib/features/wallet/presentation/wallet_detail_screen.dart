import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../home/presentation/home_blocks.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/wallet_card.dart';
import 'wallet_screen.dart';

/// S91: one Wallet, its Pockets and their Budgets.
class WalletDetailScreen extends ConsumerWidget {
  const WalletDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final w = view.wallets.where((w) => w.id == id).firstOrNull;
    // The data can change under the route, e.g. on logout.
    if (w == null) return const SizedBox.shrink();
    String money(int minor) => formatMoney(minor, w.currency, l10n.localeName);

    Widget header(String name, String amount, [String? detail]) => IconRow(
      icon: Icons.account_balance_wallet_outlined,
      color: tileColor(context, 0),
      amount: amount,
      children: [
        Text(name, style: theme.textTheme.titleMedium),
        if (detail != null)
          Text(
            detail,
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );

    // A Wallet without Pockets has only Dana Bebas and its own Budgets.
    final cards = [
      if (w.pockets.isEmpty && w.budgeted)
        [
          header(l10n.freeFunds, money(w.freeFundsMinor)),
          for (final b in w.budgets) BudgetRow(b, money),
        ],
      for (final p in w.pockets)
        [
          header(
            l10n.reviewPocket(p.name),
            money(p.balanceMinor),
            // Tracking Wallets have no Dana Bebas.
            w.budgeted ? l10n.freeFundsAmount(money(p.freeFundsMinor)) : null,
          ),
          for (final b in p.budgets) BudgetRow(b, money),
        ],
    ];

    return SimpulPage(
      compact: true,
      title: '${w.institutionName} · ${w.name}',
      backId: SemanticsIds.walletDetailBackButton,
      onBack: () => context.go('/wallet'),
      children: [
        WalletCard(
          skin: institutionFor(w.institutionCode),
          title: w.institutionName,
          name: w.name,
          balance: money(w.balanceMinor),
          note: pocketCount(l10n, w),
          minHeight: 180,
        ),
        for (final rows in cards)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: RowCard(children: rows),
          ),
      ],
    );
  }
}
