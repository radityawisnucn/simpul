import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/calc.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/journal.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import 'accounts.dart';
import 'journal_attempt.dart';
import 'keypad.dart';

/// S37, S38 and S40: move money between Budgets or Wallets, review, confirm.
class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key});

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends ConsumerState<TransferScreen>
    with JournalAttempt<TransferScreen> {
  var _keys = '';
  var _reviewing = false;

  /// Null until picked.
  Place? _from;
  Place? _to;

  void _close() => context.canPop() ? context.pop() : context.go('/home');

  /// Inside one account the server moves between two cells, Dana Bebas by
  /// its id; across accounts a budgeted target names Dana Bebas too, so the
  /// server does not pick another Budget (BR-14).
  Future<JournalOutcome?> _post(
    MoneyView view,
    Place from,
    Place to,
    int amount,
  ) {
    final all = accountsOf(view);
    Account of(Place p) =>
        all.firstWhere((a) => a.walletId == p.walletId && a.pocket == p.pocket);
    ActivitySide side(Place p) {
      final a = of(p);
      return (
        place: p,
        account: a.label,
        budget: a.budgets.where((b) => b.key == p.budget).firstOrNull?.name,
        budgeted: a.budgeted,
      );
    }

    final source = of(from);
    final target = of(to);
    final sameAccount =
        from.walletId == to.walletId && from.pocket == to.pocket;
    final fromId = source.pocket ?? source.walletId;
    final toId = target.pocket ?? target.walletId;
    final free = view.freeFundsId;
    return post(
      (from, to, amount),
      (at) => ActivityRecord(
        kind: sameAccount
            ? ActivityKind.transferBudgets
            : ActivityKind.transferAccounts,
        from: side(from),
        to: side(to),
        amountMinor: amount,
        currency: source.currency,
        occurredAt: at,
      ),
      (repo, key, at) => sameAccount
          ? repo.transferBudgets(
              accountId: fromId,
              fromBudgetId: from.budget ?? free!,
              toBudgetId: to.budget ?? free!,
              amountMinor: amount,
              idempotencyKey: key,
              occurredAt: at,
            )
          : repo.transferAccounts(
              fromAccountId: fromId,
              fromBudgetId: from.budget,
              toAccountId: toId,
              toBudgetId: to.budget ?? (target.budgeted ? free : null),
              amountMinor: amount,
              idempotencyKey: key,
              occurredAt: at,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final server = serverMode;
    final accounts = accountsOf(view);
    if (accounts.isEmpty) {
      return SimpulPage(
        compact: true,
        title: l10n.addTransfer,
        backId: SemanticsIds.addBackButton,
        onBack: _close,
        children: [Text(l10n.walletsNone)],
      );
    }

    Account accountOf(Place? place, Account fallback) =>
        accounts
            .where(
              (a) => a.walletId == place?.walletId && a.pocket == place?.pocket,
            )
            .firstOrNull ??
        fallback;
    Place placeOf(Account a, String? budget) => (
      walletId: a.walletId,
      pocket: a.pocket,
      budget: a.budgeted && a.budgets.any((b) => b.key == budget)
          ? budget
          : null,
    );

    final source = accountOf(_from, accounts.first);
    final from = placeOf(source, _from?.budget);
    final target = accountOf(
      _to,
      accounts.length > 1 ? accounts[1] : accounts.first,
    );
    // The same Budget on the other side, unless picked (BR-14).
    final to = placeOf(target, _to == null ? from.budget : _to!.budget);

    String money(int minor) =>
        formatMoney(minor, source.currency, l10n.localeName);
    String budgetName(Account a, Place p) => p.budget == null
        ? l10n.freeFunds
        : a.budgets.firstWhere((b) => b.key == p.budget).name;
    String cellName(Account a, Place p) =>
        a.budgeted ? budgetName(a, p) : a.label;
    final sameAccount =
        from.walletId == to.walletId && from.pocket == to.pocket;
    final amount = evaluate(_keys);
    final entry = Entry(
      from: from,
      to: to,
      amountMinor: amount ?? 0,
      title: sameAccount
          ? l10n.transferTitle(cellName(source, from), cellName(target, to))
          : l10n.transferTitle(source.label, target.label),
      detail: l10n.transferNotSpent,
    );
    final error = checkEntry(view, entry);
    final warning = amount == null
        ? l10n.addBadAmount
        : amount == 0
        ? null
        : switch (error) {
            EntryError.insufficient => l10n.addShort(
              source.label,
              money(amount - source.balanceMinor),
            ),
            EntryError.samePlace => l10n.transferSame,
            EntryError.currency => l10n.transferCurrency,
            _ => null,
          };
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    /// What the cell holds, in [accounts] before or after the move.
    int cellOf(List<Account> all, Place p) {
      final a = all.firstWhere(
        (a) => a.walletId == p.walletId && a.pocket == p.pocket,
      );
      if (!a.budgeted) return a.balanceMinor;
      return p.budget == null
          ? a.freeFundsMinor
          : a.budgets.firstWhere((b) => b.key == p.budget).remainingMinor;
    }

    Widget amountText() => Semantics(
      identifier: SemanticsIds.addAmountText,
      liveRegion: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(money(amount ?? 0), style: theme.textTheme.displaySmall),
      ),
    );

    if (_reviewing) {
      final after = accountsOf(applyEntry(view, entry));
      Widget side(String label, Account a, Place p) => SimpulCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(label, style: muted),
              Text(a.label, style: theme.textTheme.titleMedium),
              if (a.budgeted) Text(cellName(a, p)),
              Text(
                l10n.transferAfter(money(cellOf(after, p))),
                style: theme.textTheme.titleLarge,
              ),
            ],
          ),
        ),
      );
      return SimpulPage(
        compact: true,
        title: l10n.transferReview,
        backId: SemanticsIds.addBackButton,
        onBack: () => setState(() => _reviewing = false),
        actions: [
          Semantics(
            identifier: SemanticsIds.transferConfirmButton,
            child: FilledButton(
              onPressed: error != null || sending
                  ? null
                  : () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final value = amount!;
                      var saved = l10n.addSaved(l10n.addTransfer, money(value));
                      if (server) {
                        final outcome = await _post(view, from, to, value);
                        if (outcome == null) return;
                        if (outcome.overspent) {
                          saved = l10n.addSavedOverspent(
                            l10n.addTransfer,
                            money(value),
                            cellName(source, from),
                          );
                        }
                      } else {
                        ref.read(journalProvider.notifier).add(entry);
                      }
                      if (mounted) _close();
                      messenger.showSnackBar(SnackBar(content: Text(saved)));
                    },
              child: saveLabel(l10n.transferConfirm),
            ),
          ),
        ],
        children: [
          amountText(),
          ?failureText((from, to, amount)),
          const SizedBox(height: 16),
          side(l10n.transferFrom, source, from),
          const SizedBox(height: 8),
          side(l10n.transferTo, target, to),
          const SizedBox(height: 16),
          Text(
            l10n.transferNotSpent,
            textAlign: TextAlign.center,
            style: muted,
          ),
        ],
      );
    }

    Widget pick(String id, String label, VoidCallback onTap) => Semantics(
      identifier: id,
      child: OutlinedButton.icon(
        onPressed: onTap,
        iconAlignment: IconAlignment.end,
        icon: const Icon(Icons.expand_more, size: 18),
        label: Text(label),
      ),
    );

    Widget side(
      String label,
      Account a,
      Place p,
      String accountId,
      String budgetId,
      ValueChanged<Place> onPicked,
    ) => SimpulCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text('$label · ${money(cellOf(accounts, p))}', style: muted),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                pick(accountId, a.label, () async {
                  final next = await pickAccount(context, view, label);
                  if (next == null || !mounted) return;
                  setState(() => onPicked(placeOf(next, p.budget)));
                }),
                if (a.budgeted)
                  pick(budgetId, budgetName(a, p), () async {
                    final next = await pickBudget(context, a);
                    if (next == null || !mounted) return;
                    setState(() => onPicked(placeOf(a, next.budget)));
                  }),
              ],
            ),
          ],
        ),
      ),
    );

    return SimpulPage(
      compact: true,
      title: l10n.addTransfer,
      backId: SemanticsIds.addBackButton,
      onBack: _close,
      actions: [
        Semantics(
          identifier: SemanticsIds.transferReviewButton,
          child: FilledButton(
            onPressed: amount == null || error != null
                ? null
                : () => setState(() => _reviewing = true),
            child: Text(l10n.transferReview),
          ),
        ),
      ],
      children: [
        side(
          l10n.transferFrom,
          source,
          from,
          SemanticsIds.transferFromAccountButton,
          SemanticsIds.transferFromBudgetButton,
          (p) => _from = p,
        ),
        const SizedBox(height: 8),
        side(
          l10n.transferTo,
          target,
          to,
          SemanticsIds.transferToAccountButton,
          SemanticsIds.transferToBudgetButton,
          (p) => _to = p,
        ),
        const SizedBox(height: 12),
        amountText(),
        if (RegExp('[+−×÷]').hasMatch(_keys))
          Text(_keys, textAlign: TextAlign.center),
        if (warning != null)
          Semantics(
            identifier: SemanticsIds.addWarningText,
            liveRegion: true,
            child: Text(
              warning,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium!.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        const SizedBox(height: 8),
        Keypad(onKey: (k) => setState(() => _keys = pressKey(_keys, k))),
      ],
    );
  }
}
