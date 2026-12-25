import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/ask_text_dialog.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../home/presentation/home_blocks.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/domain/money.dart';
import '../../setup/domain/setup_draft.dart';
import '../../setup/presentation/wallet_card.dart';
import 'account_manage.dart';
import 'card_edit_sheet.dart';

/// S91: one Wallet, its Pockets and their Budgets. A server user can also
/// add a Pocket, rename it, set its balance to the real one, or archive it.
class WalletDetailScreen extends ConsumerStatefulWidget {
  const WalletDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<WalletDetailScreen> createState() => _WalletDetailScreenState();
}

class _WalletDetailScreenState extends ConsumerState<WalletDetailScreen>
    with JournalAttempt<WalletDetailScreen>, AccountManage<WalletDetailScreen> {
  Future<void> _pocket() async {
    final l10n = AppLocalizations.of(context);
    final name = await askText(
      context,
      title: l10n.pocketName,
      inputId: SemanticsIds.walletNameInput,
      saveId: SemanticsIds.walletDialogSaveButton,
      maxLength: maxNameLength,
      valid: (t) => t.trim().isNotEmpty,
    );
    if (name == null) return;
    await run(
      ('pocket', name.trim()),
      (repo, key) => repo.createPocket(
        walletId: widget.id,
        name: name.trim(),
        idempotencyKey: key,
      ),
    );
  }

  Future<void> _design(WalletView w) async {
    final look = await showCardEditSheet(
      context,
      skin: institutionFor(w.institutionCode),
      title: w.institutionName,
      balance: formatMoney(
        w.balanceMinor,
        w.currency,
        AppLocalizations.of(context).localeName,
      ),
      design: w.design,
      color: w.color,
      colors: true,
    );
    if (look == null) return;
    await run(
      ('design', look),
      (repo, _) =>
          repo.setCardDesign(w.id, design: look.design, color: look.color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final w = view.wallets.where((w) => w.id == widget.id).firstOrNull;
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
          Builder(
            builder: (context) {
              final row = header(
                l10n.reviewPocket(p.name),
                money(p.balanceMinor),
                // Tracking Wallets have no Dana Bebas.
                w.budgeted
                    ? l10n.freeFundsAmount(money(p.freeFundsMinor))
                    : null,
              );
              final id = p.id;
              if (!serverMode || id == null) return row;
              return Semantics(
                identifier: '${SemanticsIds.walletPocketItem}.$id',
                button: true,
                child: InkWell(
                  onTap: () => context.go('/wallet/${w.id}/pocket/$id'),
                  child: row,
                ),
              );
            },
          ),
          for (final b in p.budgets) BudgetRow(b, money),
        ],
    ];

    return SimpulPage(
      compact: true,
      title: '${w.institutionName} · ${w.name}',
      backId: SemanticsIds.walletDetailBackButton,
      onBack: () => context.go('/wallet'),
      trailing: serverMode
          ? Semantics(
              identifier: SemanticsIds.walletDesignButton,
              child: IconButton.filled(
                icon: const Icon(Icons.palette_outlined),
                tooltip: l10n.walletDesign,
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(44),
                  backgroundColor: theme.colorScheme.surface,
                  foregroundColor: theme.colorScheme.onSurface,
                ),
                onPressed: sending ? null : () => _design(w),
              ),
            )
          : null,
      children: [
        WalletCard(
          skin: institutionFor(w.institutionCode),
          title: w.institutionName,
          balance: money(w.balanceMinor),
          design: w.design,
          color: w.color,
        ),
        if (serverMode) ...[
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              action(SemanticsIds.walletPocketButton, l10n.pocketAdd, _pocket),
              action(
                SemanticsIds.walletRenameButton,
                l10n.walletRename,
                () => rename(w.id, w.name, l10n.walletRenameTitle),
              ),
              // A Wallet with Pockets holds nothing itself (INV-9).
              if (w.pockets.isEmpty)
                action(
                  SemanticsIds.walletAdjustButton,
                  l10n.walletAdjust,
                  () => adjust(w.id, w.balanceMinor, w.currency),
                ),
              action(
                SemanticsIds.walletArchiveButton,
                l10n.walletArchive,
                () => archive(
                  w.id,
                  title: l10n.walletArchiveTitle,
                  body: l10n.walletArchiveBody,
                  leaveTo: '/wallet',
                ),
              ),
              if (request case final r?) ?failureText(r),
            ],
          ),
        ],
        for (final rows in cards)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: RowCard(children: rows),
          ),
      ],
    );
  }
}
