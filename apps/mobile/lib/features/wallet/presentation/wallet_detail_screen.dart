import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/ask_text_dialog.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../home/presentation/home_blocks.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/domain/money.dart';
import '../../setup/domain/setup_draft.dart';
import '../../setup/presentation/wallet_card.dart';
import 'wallet_screen.dart';

/// S91: one Wallet, its Pockets and their Budgets. A server user can also
/// add a Pocket, rename it, set its balance to the real one, or archive it.
class WalletDetailScreen extends ConsumerStatefulWidget {
  const WalletDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<WalletDetailScreen> createState() => _WalletDetailScreenState();
}

class _WalletDetailScreenState extends ConsumerState<WalletDetailScreen>
    with JournalAttempt<WalletDetailScreen> {
  Object? _request;

  Future<void> _run(
    Object request,
    Future<JournalOutcome> Function(MoneyRepository repo, String key) send, {
    bool leave = false,
  }) async {
    _request = request;
    final outcome = await post(
      request,
      null,
      (repo, key, _) => send(repo, key),
    );
    if (outcome != null && leave && mounted) context.go('/wallet');
  }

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
    await _run(
      ('pocket', name.trim()),
      (repo, key) => repo.createPocket(
        walletId: widget.id,
        name: name.trim(),
        idempotencyKey: key,
      ),
    );
  }

  Future<void> _rename(WalletView w) async {
    final l10n = AppLocalizations.of(context);
    final name = await askText(
      context,
      title: l10n.walletRenameTitle,
      inputId: SemanticsIds.walletNameInput,
      saveId: SemanticsIds.walletDialogSaveButton,
      initial: w.name,
      maxLength: maxNameLength,
      valid: (t) => t.trim().isNotEmpty,
    );
    if (name == null) return;
    await _run((
      'rename',
      name.trim(),
    ), (repo, _) => repo.renameAccount(w.id, name.trim()));
  }

  Future<void> _adjust(WalletView w) async {
    final l10n = AppLocalizations.of(context);
    final text = await askText(
      context,
      title: l10n.walletAdjustTitle,
      inputId: SemanticsIds.walletBalanceInput,
      saveId: SemanticsIds.walletDialogSaveButton,
      initial: plainMoney(w.balanceMinor, w.currency),
      numeric: true,
      valid: (t) => parseMoney(t, w.currency) != null,
    );
    if (text == null) return;
    final balance = parseMoney(text, w.currency)!;
    await _run(
      ('adjust', balance),
      (repo, key) => repo.adjustAccount(
        accountId: w.id,
        balanceMinor: balance,
        idempotencyKey: key,
      ),
    );
  }

  Future<void> _archive() async {
    final l10n = AppLocalizations.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.walletArchiveTitle),
        content: Text(l10n.walletArchiveBody),
        actions: [
          Semantics(
            container: true,
            identifier: SemanticsIds.walletArchiveCancelButton,
            child: TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
          ),
          Semantics(
            container: true,
            identifier: SemanticsIds.walletArchiveConfirmButton,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.walletArchiveConfirm),
            ),
          ),
        ],
      ),
    );
    if (sure != true) return;
    await _run(
      ('archive', widget.id),
      (repo, _) => repo.archiveAccount(widget.id),
      leave: true,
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

    Widget action(String id, String label, VoidCallback onTap) => Semantics(
      container: true,
      identifier: id,
      child: OutlinedButton(
        onPressed: sending ? null : onTap,
        child: Text(label),
      ),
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
                () => _rename(w),
              ),
              // A Wallet with Pockets holds nothing itself (INV-9).
              if (w.pockets.isEmpty)
                action(
                  SemanticsIds.walletAdjustButton,
                  l10n.walletAdjust,
                  () => _adjust(w),
                ),
              action(
                SemanticsIds.walletArchiveButton,
                l10n.walletArchive,
                _archive,
              ),
              if (_request case final r?) ?failureText(r),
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
