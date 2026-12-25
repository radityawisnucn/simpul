import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../fx/domain/fx_math.dart';
import '../../fx/presentation/fx_provider.dart';
import '../../fx/presentation/rate_caption.dart';
import '../../money_view/calc.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/journal.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../../wealth/presentation/wealth_widgets.dart' show rateText;
import 'accounts.dart';
import 'entry_parts.dart';
import 'journal_attempt.dart';
import 'keypad.dart';

/// S37, S38 and S40: move money between Budgets or Wallets, review, confirm.
class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key, required this.onKind});

  final ValueChanged<EntryKind> onKind;

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

enum _Open { fromAccount, fromBudget, toAccount, toBudget }

class _TransferScreenState extends ConsumerState<TransferScreen>
    with JournalAttempt<TransferScreen> {
  var _keys = '';

  /// What arrives, typed; null follows the reference rate (FR-TRF-03).
  String? _inKeys;

  /// The keypad types the amount received, not the one sent.
  var _typingIn = false;
  var _reviewing = false;

  /// The choices shown in place of the keypad.
  _Open? _open;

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
    int? amountIn,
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
    if (amountIn != null) {
      return post(
        (from, to, amount, amountIn),
        (at) => ActivityRecord(
          kind: ActivityKind.transferCurrencies,
          from: side(from),
          to: side(to),
          amountMinor: amount,
          currency: source.currency,
          amountInMinor: amountIn,
          currencyIn: target.currency,
          occurredAt: at,
        ),
        (repo, key, at) => repo.transferFx(
          fromAccountId: fromId,
          fromBudgetId: from.budget,
          toAccountId: toId,
          toBudgetId: to.budget,
          amountOutMinor: amount,
          amountInMinor: amountIn,
          idempotencyKey: key,
          occurredAt: at,
        ),
      );
    }
    return post(
      (from, to, amount, null),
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
      return SheetBody(
        header: SheetHeader(
          closeId: SemanticsIds.addBackButton,
          onClose: _close,
          middle: Text(l10n.addTransfer, style: theme.textTheme.titleMedium),
        ),
        children: [Text(l10n.walletsNone, textAlign: TextAlign.center)],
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

    final fx = source.currency != target.currency;
    // Asked only for two currencies, so one currency never reads the rate.
    final rateState = fx ? ref.watch(fxLatestProvider) : null;
    final rate = rateState?.value;
    final noRate = rateState != null && !rateState.isLoading && rate == null;

    String money(int minor) =>
        formatMoney(minor, source.currency, l10n.localeName);
    String moneyIn(int minor) =>
        formatMoney(minor, target.currency, l10n.localeName);
    String budgetName(Account a, Place p) => p.budget == null
        ? l10n.freeFunds
        : a.budgets.firstWhere((b) => b.key == p.budget).name;
    String cellName(Account a, Place p) =>
        a.budgeted ? budgetName(a, p) : a.label;
    final sameAccount =
        from.walletId == to.walletId && from.pocket == to.pocket;
    final amount = evaluate(_keys);
    // What arrives: typed, else the sent amount at the reference rate.
    int? amountIn;
    if (fx) {
      if (_inKeys != null) {
        amountIn = evaluate(_inKeys!);
      } else if (rate != null && amount != null) {
        final converted = convertMinor(
          amount,
          from: source.currency,
          to: target.currency,
          rate: rate.rate,
        );
        amountIn = converted > maxAmountMinor ? null : converted;
      } else {
        amountIn = 0;
      }
    }
    final implied = fx && amount != null && amountIn != null
        ? impliedRate(
            outMinor: amount,
            outCurrency: source.currency,
            inMinor: amountIn,
            inCurrency: target.currency,
          )
        : null;
    final deviation =
        implied != null && rate != null && deviates(implied, rate.rate);
    final entry = Entry(
      from: from,
      to: to,
      amountMinor: amount ?? 0,
      amountInMinor: fx ? amountIn : null,
      title: sameAccount
          ? l10n.transferTitle(cellName(source, from), cellName(target, to))
          : l10n.transferTitle(source.label, target.label),
      detail: l10n.transferNotSpent,
    );
    final error = checkEntry(view, entry);
    final warning = amount == null || (fx && amountIn == null)
        ? l10n.addBadAmount
        : amount == 0
        ? null
        : switch (error) {
            EntryError.insufficient => l10n.addShort(
              source.label,
              money(amount - source.balanceMinor),
            ),
            EntryError.samePlace => l10n.transferSame,
            // The hint under the rate already asks for it.
            EntryError.currency =>
              noRate && _inKeys == null ? null : l10n.transferFxNeedsIn,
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

    /// The rate in use, the reference one, and what to do about them.
    List<Widget> rateLines({required bool editable}) => [
      if (implied != null)
        Semantics(
          identifier: SemanticsIds.transferRateText,
          child: Text(
            l10n.transferFxRate(rateText(implied, l10n.localeName)),
            textAlign: TextAlign.center,
            style: muted,
          ),
        ),
      if (rate != null)
        RateCaption(
          fx: rate,
          rateId: SemanticsIds.transferReferenceRateText,
          staleId: SemanticsIds.transferRateStaleText,
          style: muted,
        ),
      if (deviation)
        Semantics(
          identifier: SemanticsIds.transferDeviationText,
          liveRegion: true,
          child: Text(
            l10n.transferFxDeviation,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium!.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      if (editable && noRate)
        Semantics(
          identifier: SemanticsIds.transferHintText,
          liveRegion: true,
          child: Text(
            l10n.transferFxNoRate,
            textAlign: TextAlign.center,
            style: muted,
          ),
        ),
      if (editable && rate != null && _inKeys != null)
        Semantics(
          identifier: SemanticsIds.transferUseReferenceButton,
          child: TextButton(
            onPressed: () => setState(() => _inKeys = null),
            child: Text(l10n.transferFxUseReference),
          ),
        ),
    ];

    /// A tappable amount: the keypad types into the one that is selected.
    Widget amountLine(
      String id,
      String label,
      int? minor,
      String Function(int) format,
      bool selected,
      VoidCallback onTap,
    ) => Semantics(
      identifier: id,
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            spacing: 12,
            children: [
              Text(label, style: muted),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      format(minor ?? 0),
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // A new account makes what was typed for the old one meaningless.
    ValueChanged<Place> picked(Place was, void Function(Place) set) => (p) {
      if (p.walletId != was.walletId || p.pocket != was.pocket) {
        _inKeys = null;
        _typingIn = false;
      }
      set(p);
    };
    final activeKeys = fx && _typingIn ? _inKeys ?? '' : _keys;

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
                l10n.transferAfter(
                  formatMoney(cellOf(after, p), a.currency, l10n.localeName),
                ),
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
                      var saved = fx
                          ? l10n.transferFxSaved(
                              money(value),
                              moneyIn(amountIn!),
                            )
                          : l10n.addSaved(l10n.addTransfer, money(value));
                      if (server) {
                        final outcome = await _post(
                          view,
                          from,
                          to,
                          value,
                          fx ? amountIn : null,
                        );
                        if (outcome == null) return;
                        // The server judges against the rate of the day.
                        if (outcome.fxDeviation && !deviation) {
                          saved = '$saved ${l10n.transferFxDeviation}';
                        }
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
          if (fx) ...[
            Text(
              l10n.transferFxReceiveAmount(moneyIn(amountIn!)),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            ...rateLines(editable: false),
          ],
          ?failureText((from, to, amount, fx ? amountIn : null)),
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

    Widget pick(_Open which, String id, String label, [Widget? leading]) =>
        PickPill(
          id: id,
          label: label,
          leading: leading,
          open: _open == which,
          onTap: () => setState(() => _open = _open == which ? null : which),
        );

    Widget side(
      String label,
      Account a,
      Place p,
      (_Open, String) account,
      (_Open, String) budget,
    ) => SimpulCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              '$label · ${formatMoney(cellOf(accounts, p), a.currency, l10n.localeName)}',
              style: muted,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                pick(account.$1, account.$2, a.label, accountSwatch(view, a)),
                if (a.budgeted) pick(budget.$1, budget.$2, budgetName(a, p)),
              ],
            ),
          ],
        ),
      ),
    );

    // Each side: its place, how to set it, and the title of its choices.
    final isFrom = _open == _Open.fromAccount || _open == _Open.fromBudget;
    final (sideAccount, sidePlace) = isFrom ? (source, from) : (target, to);
    final setSide = isFrom
        ? picked(from, (p) => _from = p)
        : picked(to, (p) => _to = p);
    void close() => setState(() => _open = null);
    void choose(Place p) => setState(() {
      setSide(p);
      _open = null;
    });

    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.addBackButton,
        onClose: _close,
        middle: KindPill(
          kind: EntryKind.transfer,
          onKind: sending ? null : widget.onKind,
        ),
        confirmId: SemanticsIds.transferReviewButton,
        confirmLabel: l10n.transferReview,
        onConfirm: amount == null || error != null
            ? null
            : () => setState(() {
                _open = null;
                _reviewing = true;
              }),
      ),
      children: [
        side(
          l10n.transferFrom,
          source,
          from,
          (_Open.fromAccount, SemanticsIds.transferFromAccountButton),
          (_Open.fromBudget, SemanticsIds.transferFromBudgetButton),
        ),
        const SizedBox(height: 8),
        side(
          l10n.transferTo,
          target,
          to,
          (_Open.toAccount, SemanticsIds.transferToAccountButton),
          (_Open.toBudget, SemanticsIds.transferToBudgetButton),
        ),
        const SizedBox(height: 12),
        if (fx) ...[
          amountLine(
            SemanticsIds.transferAmountOutButton,
            l10n.transferFxSend,
            amount,
            money,
            !_typingIn,
            () => setState(() => _typingIn = false),
          ),
          const SizedBox(height: 8),
          amountLine(
            SemanticsIds.transferAmountInButton,
            l10n.transferFxReceive,
            amountIn,
            moneyIn,
            _typingIn,
            () => setState(() => _typingIn = true),
          ),
        ] else
          amountText(),
        if (RegExp('[+−×÷]').hasMatch(activeKeys))
          Text(activeKeys, textAlign: TextAlign.center),
        if (fx) ...rateLines(editable: true),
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
        PadSwitcher(
          child: switch (_open) {
            _Open.fromAccount || _Open.toAccount => PickPanel(
              key: ValueKey(_open),
              title: isFrom ? l10n.transferFrom : l10n.transferTo,
              options: accountOptions(l10n, view),
              selected: (a) =>
                  a.walletId == sideAccount.walletId &&
                  a.pocket == sideAccount.pocket,
              onPick: (a) => choose(placeOf(a, sidePlace.budget)),
              onClose: close,
            ),
            _Open.fromBudget || _Open.toBudget => PickPanel(
              key: ValueKey(_open),
              title: l10n.addPickBudget(sideAccount.label),
              options: budgetOptions(l10n, sideAccount),
              selected: (b) => b.budget == sidePlace.budget,
              onPick: (b) => choose(placeOf(sideAccount, b.budget)),
              onClose: close,
            ),
            null => Keypad(
              onKey: (k) => setState(() {
                if (fx && _typingIn) {
                  _inKeys = pressKey(_inKeys ?? '', k);
                } else {
                  _keys = pressKey(_keys, k);
                }
              }),
            ),
          },
        ),
      ],
    );
  }
}
