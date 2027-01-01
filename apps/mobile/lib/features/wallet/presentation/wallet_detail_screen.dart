import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/motion.dart';
import '../../../core/design/drop_menu.dart';
import '../../../core/design/ask_text_sheet.dart';
import '../../../core/design/joined_group.dart' show AmountText;
import '../../../core/design/row_card.dart';
import '../../../core/design/select_field.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../activity/presentation/account_history.dart';
import '../../activity/presentation/session_transactions.dart';
import '../../home/presentation/home_blocks.dart';
import '../../money/data/money_mapper.dart' show activityOf;
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/domain/money.dart';
import '../../setup/domain/setup_draft.dart';
import '../../setup/presentation/wallet_card.dart';
import 'account_manage.dart';
import 'card_edit_sheet.dart';

/// S91: one Wallet, its Pockets, their Budgets and its last journals, as a
/// sheet over the tab (ADR-0039). A server user can also add a Pocket, rename
/// it, set its balance to the real one, or archive it, from the menu.
class WalletDetailScreen extends ConsumerStatefulWidget {
  const WalletDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<WalletDetailScreen> createState() => _WalletDetailScreenState();
}

class _WalletDetailScreenState extends ConsumerState<WalletDetailScreen>
    with JournalAttempt<WalletDetailScreen>, AccountManage<WalletDetailScreen> {
  /// Journals shown before "See all".
  static const _recent = 5;

  @override
  AccountIds get ids => AccountIds.wallet;

  Future<void> _pocket() async {
    final l10n = AppLocalizations.of(context);
    final name = await askText(
      context,
      ideas: accountNames(l10n),
      title: l10n.pocketName,
      inputId: AccountIds.pocket.name,
      saveId: AccountIds.pocket.save,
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

  Widget _menu(AppLocalizations l10n, WalletView w) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      identifier: SemanticsIds.walletMenuButton,
      child: DropMenu<VoidCallback>(
        enabled: !sending,
        tooltip: l10n.walletMenu,
        icon: const Icon(Icons.more_horiz),
        style: IconButton.styleFrom(
          fixedSize: const Size.square(44),
          backgroundColor: colors.surface,
          foregroundColor: colors.onSurface,
        ),
        onSelected: (act) => act(),
        itemBuilder: (context) => [
          for (final (id, label, act, danger) in [
            (SemanticsIds.walletPocketButton, l10n.pocketAdd, _pocket, false),
            (
              SemanticsIds.walletDesignButton,
              l10n.walletDesign,
              () => _design(w),
              false,
            ),
            (
              SemanticsIds.walletRenameButton,
              l10n.walletRename,
              () => rename(w.id, w.name, l10n.walletRenameTitle, w),
              false,
            ),
            // A Wallet with Pockets holds nothing itself (INV-9).
            if (w.pockets.isEmpty)
              (
                SemanticsIds.walletAdjustButton,
                l10n.walletAdjust,
                () => adjust(w.id, w.balanceMinor, w.currency),
                false,
              ),
            (
              SemanticsIds.walletArchiveButton,
              l10n.walletArchive,
              () => archive(
                w.id,
                wallet: w,
                title: l10n.walletArchiveTitle(w.name),
                body: l10n.walletArchiveBody,
                leaveTo: '/wallet',
              ),
              true,
            ),
          ])
            PopupMenuItem(
              value: act,
              child: MenuRow(
                id: id,
                label: label,
                color: danger ? colors.error : null,
              ),
            ),
        ],
      ),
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
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final free = w.pockets.isEmpty
        ? w.freeFundsMinor
        : w.pockets.fold(0, (sum, p) => sum + p.freeFundsMinor);

    Widget pocket(PocketView p) {
      final row = IconRow(
        icon: Icons.savings_outlined,
        amount: money(p.balanceMinor),
        children: [
          Text(l10n.reviewPocket(p.name), style: theme.textTheme.titleMedium),
          // Tracking Wallets have no Dana Bebas.
          if (w.budgeted)
            Text(l10n.freeFundsAmount(money(p.freeFundsMinor)), style: muted),
        ],
      );
      final id = p.id;
      if (!serverMode || id == null) return row;
      return Semantics(
        identifier: '${SemanticsIds.walletPocketItem}.$id',
        button: true,
        child: PressScale(
          child: InkWell(
            onTap: () => context.push('/wallet/${w.id}/pocket/$id'),
            child: row,
          ),
        ),
      );
    }

    // A Wallet without Pockets has only Dana Bebas and its own Budgets.
    final cards = [
      if (w.pockets.isEmpty && w.budgets.isNotEmpty)
        [for (final b in w.budgets) BudgetRow(b, money)],
      for (final p in w.pockets)
        [pocket(p), for (final b in p.budgets) BudgetRow(b, money)],
    ];
    final history = serverMode
        ? ref
              .watch(
                accountHistoryProvider((
                  account: w.id,
                  type: null,
                  search: '',
                  named: '',
                  span: null,
                )),
              )
              .value
              ?.items
        : null;
    final recent = history == null
        ? const <TransactionView>[]
        : sessionTransactions(
            activityOf(history.take(_recent).toList(), view),
            l10n,
          );

    Widget title(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.titleMedium),
      ),
    );

    return SimpulPage(
      title: '${w.institutionName} · ${w.name}',
      backId: SemanticsIds.walletDetailBackButton,
      onBack: () => context.canPop() ? context.pop() : context.go('/wallet'),
      trailing: serverMode ? _menu(l10n, w) : null,
      children: [
        ExcludeSemantics(
          child: WalletCard(
            skin: institutionFor(w.institutionCode),
            title: w.institutionName,
            design: w.design,
            color: w.color,
          ),
        ),
        const SizedBox(height: 12),
        SimpulCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(l10n.transferBalance, style: muted),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: AmountText(
                        money(w.balanceMinor),
                        style: theme.textTheme.headlineLarge!.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (w.budgeted) ...[
                NavRow(label: l10n.freeFunds, value: money(free)),
                NavRow(
                  label: l10n.walletInBudgets,
                  value: money(w.balanceMinor - free),
                ),
              ],
            ],
          ),
        ),
        if (request case final r?) ?failureText(r),
        const SizedBox(height: 12),
        Semantics(
          container: true,
          identifier: SemanticsIds.walletTransferButton,
          child: OutlinedButton.icon(
            onPressed: () => context.push('/transfer'),
            icon: const Icon(Icons.swap_horiz, size: 20),
            label: Text(l10n.addTransfer),
          ),
        ),
        for (final rows in cards)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: RowCard(children: rows),
          ),
        if (recent.isNotEmpty) ...[
          Row(
            children: [
              Expanded(child: title(l10n.walletRecent)),
              Semantics(
                identifier: SemanticsIds.walletHistoryButton,
                child: TextButton(
                  onPressed: () => context.go('/activity'),
                  child: Text(l10n.seeAll),
                ),
              ),
            ],
          ),
          TransactionCard(recent),
        ],
      ],
    );
  }
}
