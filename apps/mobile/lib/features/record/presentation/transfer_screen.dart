import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:simpul_api/simpul_api.dart' show JournalDetailTypeEnum;

import '../../../core/design/states.dart';
import '../../../core/design/keypad.dart';
import '../../../core/design/range_calendar.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/design/swipe_to_confirm.dart';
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
import '../../wallet/presentation/add_sheet.dart';
import 'accounts.dart';
import 'entry_edit.dart';
import 'entry_form.dart';
import 'entry_parts.dart';
import 'journal_attempt.dart';
import 'saved_message.dart';

/// S37, S38 and S40: move money between Budgets or Wallets. Both sides stay on
/// screen: the keypad gives way to what the move does and a swipe that sends it.
class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key, required this.onKind, this.edit});

  final ValueChanged<EntryKind> onKind;

  /// Changes this journal instead of recording one.
  final EntryEdit? edit;

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

enum _Open { fromAccount, fromBudget, toAccount, toBudget, day }

class _TransferScreenState extends ConsumerState<TransferScreen>
    with JournalAttempt<TransferScreen>, JournalEditing<TransferScreen> {
  late var _keys = widget.edit?.amountMinor.toString() ?? '';

  /// Only a transfer being changed shows its note and its day.
  late final _note = TextEditingController(text: widget.edit?.journal.note);
  DateTime? _day;

  /// What arrives, typed; null follows the reference rate (FR-TRF-03).
  String? _inKeys;

  /// The keypad types the amount received, not the one sent.
  var _typingIn = false;
  var _reviewing = false;

  /// The choices shown in place of the keypad.
  _Open? _open;

  /// Null until picked.
  late Place? _from = widget.edit?.seed.from;
  late Place? _to = widget.edit?.seed.to;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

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
    final edit = widget.edit;
    final all = ref.watch(moneyViewProvider);
    final view = edit?.narrowed(all) ?? all;
    final server = serverMode;
    // A Budget transfer stays in one Wallet, whatever it becomes.
    final budgetsOnly =
        edit?.journal.type == JournalDetailTypeEnum.ENVELOPE_TRANSFER;
    final accounts = accountsOf(view);
    if (accounts.isEmpty) {
      return SheetBody(
        header: SheetHeader(
          closeId: SemanticsIds.addBackButton,
          onClose: _close,
          // Without a Wallet a bill or an asset can still be added.
          middle: KindPill(kind: EntryKind.transfer, onKind: widget.onKind),
        ),
        children: [
          EmptyView(
            title: l10n.walletsNone,
            body: l10n.walletsNoneBody,
            actions: [
              // Only the server takes a Wallet after setup.
              if (server)
                (
                  id: SemanticsIds.addWalletButton,
                  label: l10n.walletsAdd,
                  onTap: () => addWallet(context),
                ),
            ],
          ),
        ],
      );
    }

    Account accountOf(Place? place, Account fallback) =>
        accounts
            .where(
              (a) => a.walletId == place?.walletId && a.pocket == place?.pocket,
            )
            .firstOrNull ??
        fallback;
    // A journal can be moved to a Budget the account holds nothing of (BR-03).
    List<BudgetView> budgetsIn(Account a) =>
        edit == null ? a.budgets : budgetsOn(view, a);
    Place placeOf(Account a, String? budget) => (
      walletId: a.walletId,
      pocket: a.pocket,
      budget: a.budgeted && budgetsIn(a).any((b) => b.key == budget)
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
    // What is typed stays readable while amounts are hidden (ADR-0047).
    String typed(int minor) =>
        exactMoney(minor, source.currency, l10n.localeName);
    String moneyIn(int minor) =>
        exactMoney(minor, target.currency, l10n.localeName);
    String budgetName(Account a, Place p) => p.budget == null
        ? l10n.freeFunds
        : budgetsIn(a).firstWhere((b) => b.key == p.budget).name;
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
    // The balances already hold a journal being changed: only the server can
    // tell whether there is enough.
    final error = edit == null
        ? checkEntry(view, entry)
        : from == to
        ? EntryError.samePlace
        : null;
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
          : budgetsIn(a).firstWhere((b) => b.key == p.budget).remainingMinor;
    }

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

    // A new account makes what was typed for the old one meaningless.
    ValueChanged<Place> picked(Place was, void Function(Place) set) => (p) {
      if (p.walletId != was.walletId || p.pocket != was.pocket) {
        _inKeys = null;
        _typingIn = false;
      }
      set(p);
    };
    final activeKeys = fx && _typingIn ? _inKeys ?? '' : _keys;

    Future<void> send() async {
      final message = SavedMessage.of(context);
      JournalOutcome? outcome;
      final value = amount!;
      var title = l10n.addTransfer;
      var saved = fx
          ? l10n.transferFxSaved(typed(value), moneyIn(amountIn!))
          : l10n.savedFrom(typed(value), entry.title);
      if (server) {
        outcome = await _post(view, from, to, value, fx ? amountIn : null);
        if (outcome == null) return;
        // The server judges against the rate of the day.
        if (outcome.fxDeviation && !deviation) {
          saved = '$saved. ${l10n.transferFxDeviation}';
        }
        if (outcome.overspent) {
          title = l10n.addSavedOverspent(cellName(source, from));
          saved = l10n.addSaved(l10n.addTransfer, typed(value));
        }
      } else {
        ref.read(journalProvider.notifier).add(entry);
      }
      if (mounted) _close();
      message.show(
        title,
        body: saved,
        icon: Icons.swap_horiz,
        over: outcome?.overspent ?? false,
        journalId: outcome?.journalId,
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

    /// One side of the move: where, how much, what is there.
    Widget side({
      required bool from,
      required Account account,
      required Place place,
      required (_Open, String) pickAccount,
      required (_Open, String) pickBudget,
      required int? minor,
      required String amountId,
      required bool typing,
      required VoidCallback onAmount,
    }) {
      String shown(int m) => formatMoney(m, account.currency, l10n.localeName);
      return MoveSide(
        from: from,
        label: from ? l10n.transferFrom : l10n.transferTo,
        place: pick(
          pickAccount.$1,
          pickAccount.$2,
          account.label,
          accountSwatch(view, account),
        ),
        held: '${l10n.transferBalance}\n${shown(cellOf(accounts, place))}',
        part: account.budgeted
            ? pick(pickBudget.$1, pickBudget.$2, budgetName(account, place))
            : null,
        amount: exactMoney(minor ?? 0, account.currency, l10n.localeName),
        amountId: amountId,
        typing: typing,
        onAmount: onAmount,
      );
    }

    void type({required bool received}) => setState(() {
      _typingIn = received;
      _reviewing = false;
      _open = null;
    });

    /// What was the target becomes the source, with the amount it got.
    void swap() => setState(() {
      if (fx) {
        _keys = amountIn == null || amountIn == 0
            ? ''
            : target.currency == 'USD'
            ? plainMoney(amountIn, target.currency)
            : '$amountIn';
      }
      _inKeys = null;
      _typingIn = false;
      _open = null;
      _from = to;
      _to = from;
    });

    Widget line(String label, String value, {bool strong = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Text(
              label,
              style: strong ? theme.textTheme.titleMedium : muted,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: strong
                  ? theme.textTheme.titleMedium
                  : theme.textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );

    /// In place of the keypad: what the move does.
    Widget summary() {
      // A side changed since can make the move impossible: no figures then.
      final after = error == null
          ? accountsOf(applyEntry(view, entry))
          : accounts;
      String left(Account a, Place p) => l10n.transferAfter(
        formatMoney(cellOf(after, p), a.currency, l10n.localeName),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          line(
            source.budgeted
                ? '${source.label} · ${budgetName(source, from)}'
                : source.label,
            left(source, from),
          ),
          line(
            target.budgeted
                ? '${target.label} · ${budgetName(target, to)}'
                : target.label,
            left(target, to),
          ),
          if (fx && amountIn != null)
            line(l10n.transferFxReceive, moneyIn(amountIn)),
          const Divider(height: 17),
          line(l10n.transferTotal, typed(amount ?? 0), strong: true),
          Text(l10n.transferNotSpent, style: muted),
        ],
      );
    }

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
    void chooseAccount(Account a) {
      choose(placeOf(a, sidePlace.budget));
      if (!budgetsOnly) return;
      setState(() {
        isFrom ? _to = placeOf(a, to.budget) : _from = placeOf(a, from.budget);
      });
    }

    final at = _day == null || edit == null ? edit?.at : onDay(_day!, edit.at);
    Future<void> change() async {
      final corrected = await saveEdit(
        edit!,
        view: view,
        from: from,
        to: to,
        amount: amount!,
        at: at!,
        note: _note.text.trim(),
        category: null,
        cell: cellName(source, from),
      );
      // The journal in this sheet is history now; its correction is another.
      if (corrected && mounted) _close();
    }

    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.addBackButton,
        onClose: _close,
        middle: edit != null
            ? Text(
                journalTypeName(l10n, edit.journal.type),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              )
            : KindPill(
                kind: EntryKind.transfer,
                onKind: sending ? null : widget.onKind,
              ),
        // First what it does, then the swipe that does it.
        confirmId: edit != null
            ? SemanticsIds.addSaveButton
            : _reviewing && _open == null
            ? null
            : SemanticsIds.transferReviewButton,
        confirmLabel: edit == null
            ? l10n.transferReview
            : sending
            ? l10n.reviewSaving
            : l10n.save,
        busy: edit != null && sending,
        onConfirm: amount == null || error != null || sending
            ? null
            : edit == null
            ? () => setState(() {
                _open = null;
                _reviewing = true;
              })
            : amount <= 0
            ? null
            : change,
      ),
      foot: _reviewing && _open == null
          ? Column(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?failureText((from, to, amount, fx ? amountIn : null)),
                SwipeToConfirm(
                  id: SemanticsIds.transferConfirmButton,
                  label: sending ? l10n.reviewSaving : l10n.transferSwipe,
                  busy: sending,
                  onConfirm: amount == null || error != null ? null : send,
                ),
              ],
            )
          : null,
      bottom: PadSwitcher(
        child: switch (_open) {
          _Open.fromAccount || _Open.toAccount => PickPanel(
            key: ValueKey(_open),
            title: isFrom ? l10n.transferFrom : l10n.transferTo,
            options: accountOptions(l10n, view, budgetedOnly: budgetsOnly),
            selected: (a) =>
                a.walletId == sideAccount.walletId &&
                a.pocket == sideAccount.pocket,
            onPick: chooseAccount,
            onClose: close,
          ),
          _Open.fromBudget || _Open.toBudget => PickPanel(
            key: ValueKey(_open),
            title: l10n.addPickBudget(sideAccount.label),
            options: budgetOptions(
              l10n,
              sideAccount,
              budgets: budgetsIn(sideAccount),
            ),
            selected: (b) => b.budget == sidePlace.budget,
            onPick: (b) => choose(placeOf(sideAccount, b.budget)),
            onClose: close,
          ),
          null when _reviewing => InSight(
            key: const ValueKey('summary'),
            child: summary(),
          ),
          _Open.day => SimpulCard(
            key: const ValueKey(_Open.day),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
              child: DayCalendar(
                idPrefix: SemanticsIds.addDayItem,
                day: at!,
                first: edit!.firstDay(DateTime.now()),
                last: DateUtils.dateOnly(DateTime.now()),
                onPick: (d) => setState(() {
                  _day = d == DateUtils.dateOnly(edit.at) ? null : d;
                  _open = null;
                }),
              ),
            ),
          ),
          null => Keypad(
            itemId: SemanticsIds.addKeyItem,
            summing: Keypad.isSum(fx && _typingIn ? _inKeys ?? '' : _keys),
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
      children: [
        MovePair(
          turnId: SemanticsIds.transferSwapButton,
          onTurn: sending ? null : swap,
          sides: [
            side(
              from: true,
              account: source,
              place: from,
              pickAccount: (
                _Open.fromAccount,
                SemanticsIds.transferFromAccountButton,
              ),
              pickBudget: (
                _Open.fromBudget,
                SemanticsIds.transferFromBudgetButton,
              ),
              minor: amount,
              amountId: fx
                  ? SemanticsIds.transferAmountOutButton
                  : SemanticsIds.addAmountText,
              typing: !_reviewing && !(fx && _typingIn),
              onAmount: () => type(received: false),
            ),
            side(
              from: false,
              account: target,
              place: to,
              pickAccount: (
                _Open.toAccount,
                SemanticsIds.transferToAccountButton,
              ),
              pickBudget: (_Open.toBudget, SemanticsIds.transferToBudgetButton),
              minor: fx ? amountIn : amount,
              amountId: SemanticsIds.transferAmountInButton,
              typing: !_reviewing && fx && _typingIn,
              onAmount: () => type(received: fx),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (!_reviewing && RegExp('[+−×÷]').hasMatch(activeKeys))
          Text(activeKeys, textAlign: TextAlign.center),
        if (fx) ...rateLines(editable: !_reviewing),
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
        if (edit != null) ...[
          NoteField(controller: _note, enabled: !sending),
          Center(
            child: pick(
              _Open.day,
              SemanticsIds.addDayButton,
              DateFormat.yMMMMd(l10n.localeName).format(at!),
            ),
          ),
          if (editRequest case final r?) ?failureText(r),
        ],
      ],
    );
  }
}
