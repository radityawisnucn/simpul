import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../home/presentation/home_blocks.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../setup/domain/money.dart';
import 'account_manage.dart';

/// One Pocket: its Budgets, and for a server user rename, set its balance to
/// the real one, or archive it.
class PocketDetailScreen extends ConsumerStatefulWidget {
  const PocketDetailScreen({
    super.key,
    required this.walletId,
    required this.id,
  });

  final String walletId;
  final String id;

  @override
  ConsumerState<PocketDetailScreen> createState() => _PocketDetailScreenState();
}

class _PocketDetailScreenState extends ConsumerState<PocketDetailScreen>
    with JournalAttempt<PocketDetailScreen>, AccountManage<PocketDetailScreen> {
  @override
  AccountIds get ids => AccountIds.pocket;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final w = ref
        .watch(moneyViewProvider)
        .wallets
        .where((w) => w.id == widget.walletId)
        .firstOrNull;
    final p = w?.pockets.where((p) => p.id == widget.id).firstOrNull;
    if (w == null) return const SizedBox.shrink();
    // Archived or gone: back to the Wallet.
    if (p == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/wallet/${w.id}');
      });
      return const SizedBox.shrink();
    }
    String money(int minor) => formatMoney(minor, w.currency, l10n.localeName);
    final back = '/wallet/${w.id}';

    return SimpulPage(
      title: '${w.name} · ${p.name}',
      backId: SemanticsIds.pocketBackButton,
      onBack: () => context.canPop() ? context.pop() : context.go(back),
      children: [
        RowCard(
          children: [
            IconRow(
              icon: Icons.account_balance_wallet_outlined,
              amount: money(p.balanceMinor),
              children: [
                Text(p.name, style: theme.textTheme.titleMedium),
                if (w.budgeted)
                  Text(
                    l10n.freeFundsAmount(money(p.freeFundsMinor)),
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            for (final b in p.budgets) BudgetRow(b, money),
          ],
        ),
        if (serverMode)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                action(
                  SemanticsIds.pocketRenameButton,
                  l10n.walletRename,
                  () => rename(widget.id, p.name, l10n.pocketName, w),
                ),
                action(
                  SemanticsIds.pocketAdjustButton,
                  l10n.walletAdjust,
                  () => adjust(widget.id, p.balanceMinor, w.currency),
                ),
                action(
                  SemanticsIds.pocketArchiveButton,
                  l10n.pocketArchive,
                  () => archive(
                    widget.id,
                    wallet: w,
                    title: l10n.pocketArchiveTitle(p.name),
                    body: l10n.pocketArchiveBody,
                    leaveTo: back,
                  ),
                ),
                if (request case final r?) ?failureText(r, pocket: true),
              ],
            ),
          ),
      ],
    );
  }
}
