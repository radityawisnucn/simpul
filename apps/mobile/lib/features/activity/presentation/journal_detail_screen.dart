import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:simpul_api/simpul_api.dart'
    show JournalDetail, JournalDetailTypeEnum, JournalPosting;

import '../../../core/design/budget_icons.dart';
import '../../../core/design/fit_line.dart';
import '../../../core/design/joined_group.dart' show AmountText;
import '../../../core/design/keep_height.dart';
import '../../../core/design/quiet_tap.dart';
import '../../../core/design/range_calendar.dart';
import '../../../core/design/ring_icon.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../home/presentation/home_blocks.dart' show signedMoney;
import '../../money/data/money_repository.dart';
import '../../money_view/calc.dart';
import '../../money_view/journal.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../../record/presentation/categories.dart';
import '../../record/presentation/entry_parts.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../record/presentation/keypad.dart';
import '../../setup/domain/money.dart';

/// One journal with its correction links; loads again after a change.
final journalDetailProvider = FutureProvider.autoDispose
    .family<JournalDetail, String>(
      (ref, id) => ref.watch(moneyRepositoryProvider).journal(id),
      retry: (_, _) => null,
    );

/// Where a journal starts when it is unlocked: the side it takes money from
/// (null for an income) and the side it puts it in (null for an expense).
typedef JournalEditSeed = ({Place? from, Place? to});

/// The seed of [j], or null when the sheet cannot correct it: another type,
/// or a Wallet or Budget that the view no longer lists.
JournalEditSeed? journalEditSeed(JournalDetail j, MoneyView view) {
  final out = j.postings.where((p) => p.amountMinor < 0).firstOrNull;
  final into = j.postings.where((p) => p.amountMinor > 0).firstOrNull;
  final accounts = accountsOf(view);

  // Null: the posting is missing, or points at a place the view lacks.
  Place? place(JournalPosting? p) {
    if (p == null) return null;
    final a = accounts
        .where((a) => (a.pocket ?? a.walletId) == p.accountId)
        .firstOrNull;
    if (a == null) return null;
    final budget = p.envelopeId == view.freeFundsId || !a.budgeted
        ? null
        : p.envelopeId;
    if (budget != null && !budgetsOn(view, a).any((b) => b.key == budget)) {
      return null;
    }
    return (walletId: a.walletId, pocket: a.pocket, budget: budget);
  }

  final (from, to) = (place(out), place(into));
  final ok = switch (j.type) {
    JournalDetailTypeEnum.INCOME => to != null,
    JournalDetailTypeEnum.EXPENSE => from != null,
    JournalDetailTypeEnum.ENVELOPE_TRANSFER ||
    JournalDetailTypeEnum.ACCOUNT_TRANSFER => from != null && to != null,
    _ => false,
  };
  return ok ? (from: from, to: to) : null;
}

/// What is shown under the rows while the journal is unlocked.
enum _Pad { keys, category, fromAccount, fromBudget, toAccount, toBudget, day }

/// The journal as it is being changed; there is none while it is locked.
class _Draft {
  _Draft({
    required this.keys,
    required this.from,
    required this.to,
    required this.at,
    required this.category,
  });

  String keys;
  Place? from;
  Place? to;
  DateTime at;
  String? category;
}

/// One journal in one sheet (ADR-0050): locked to read, and unlocked by one
/// button to change it in place (FR-TXN-05 to 08).
class JournalDetailScreen extends ConsumerStatefulWidget {
  const JournalDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<JournalDetailScreen> createState() =>
      _JournalDetailScreenState();
}

class _JournalDetailScreenState extends ConsumerState<JournalDetailScreen>
    with JournalAttempt<JournalDetailScreen> {
  static const _changeable = {
    JournalDetailTypeEnum.INCOME,
    JournalDetailTypeEnum.EXPENSE,
    JournalDetailTypeEnum.ENVELOPE_TRANSFER,
    JournalDetailTypeEnum.ACCOUNT_TRANSFER,
  };

  final _note = TextEditingController();
  _Draft? _draft;
  var _pad = _Pad.keys;

  /// The question before a void is on screen.
  var _asking = false;

  /// What the last attempt sent, to show its failure.
  Object? _request;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _leave() => context.canPop() ? context.pop() : context.go('/activity');

  void _unlock(JournalDetail j, JournalEditSeed? seed) => setState(() {
    _note.text = j.note ?? '';
    _pad = _Pad.keys;
    _asking = false;
    _request = null;
    _draft = _Draft(
      keys: j.postings.first.amountMinor.abs().toString(),
      from: seed?.from,
      to: seed?.to,
      at: j.occurredAt.toLocal(),
      category: j.categoryId,
    );
  });

  Future<void> _void(JournalDetail j) async {
    _request = ('void', j.id);
    final outcome = await post(
      _request!,
      null,
      (repo, key, _) => repo.reverse(j.id, idempotencyKey: key),
    );
    if (!mounted) return;
    if (outcome != null) return _leave();
    setState(() => _asking = false);
    ref.invalidate(journalDetailProvider(j.id));
  }

  /// The note and the category change in place (BR-09): no correction.
  Future<void> _patch(JournalDetail j, String note, String? category) async {
    _request = (note, category);
    final outcome = await post(_request!, null, (repo, _, _) async {
      await repo.updateJournal(j.id, note: note, categoryId: category);
      return const JournalOutcome(overspent: false);
    });
    if (outcome == null || !mounted) return;
    ref.invalidate(journalDetailProvider(j.id));
    try {
      await ref.read(journalDetailProvider(j.id).future);
    } on Object {
      // Saved all the same; the sheet offers to load it again.
    }
    if (mounted) setState(() => _draft = null);
  }

  /// Everything else is a correction in full, which carries both.
  Future<void> _amend(
    JournalDetail j,
    MoneyView view,
    int amount,
    String note,
    String? category,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final _Draft(:from, :to, :at) = _draft!;
    final src = from == null ? null : _accountOf(view, from);
    final dst = to == null ? null : _accountOf(view, to);
    String id(Account a) => a.pocket ?? a.walletId;
    final transfer = from != null && to != null;
    final budgets = j.type == JournalDetailTypeEnum.ENVELOPE_TRANSFER;
    final free = view.freeFundsId;
    _request = (from, to, amount, at, note, category);
    final outcome = await post(
      _request!,
      null,
      (repo, key, _) => repo.amendJournal(
        id: j.id,
        amountMinor: amount,
        occurredAt: at,
        note: note.isEmpty ? null : note,
        categoryId: category,
        idempotencyKey: key,
        // The ids the type takes; Dana Bebas by its id between Budgets, and
        // as the target of a budgeted Wallet so the server picks no Budget
        // (BR-14).
        accountId: switch (j.type) {
          JournalDetailTypeEnum.INCOME => id(dst!),
          JournalDetailTypeEnum.EXPENSE ||
          JournalDetailTypeEnum.ENVELOPE_TRANSFER => id(src!),
          _ => null,
        },
        budgetId: j.type == JournalDetailTypeEnum.EXPENSE ? from!.budget : null,
        fromAccountId: transfer && !budgets ? id(src!) : null,
        toAccountId: transfer && !budgets ? id(dst!) : null,
        fromBudgetId: !transfer
            ? null
            : budgets
            ? from.budget ?? free
            : from.budget,
        toBudgetId: !transfer
            ? null
            : budgets
            ? to.budget ?? free
            : to.budget ?? (dst!.budgeted ? free : null),
      ),
    );
    if (outcome == null || !mounted) return;
    // The journal in this sheet is history now; its correction is another.
    _leave();
    if (outcome.overspent) {
      final cell = from == null
          ? ''
          : src!.budgeted
          ? _budgetName(l10n, view, src, from)
          : src.label;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.addSavedOverspent(
              l10n.journalTitle,
              exactMoney(
                amount,
                j.postings.first.currency.name,
                l10n.localeName,
              ),
              cell,
            ),
          ),
        ),
      );
    }
  }

  static Account _accountOf(MoneyView view, Place p) {
    final all = accountsOf(view);
    return all
            .where((a) => a.walletId == p.walletId && a.pocket == p.pocket)
            .firstOrNull ??
        all.first;
  }

  static String _budgetName(
    AppLocalizations l10n,
    MoneyView view,
    Account a,
    Place p,
  ) =>
      budgetsOn(view, a).where((b) => b.key == p.budget).firstOrNull?.name ??
      l10n.freeFunds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final detail = ref.watch(journalDetailProvider(widget.id));
    if (detail.value case final j?) return _sheet(l10n, theme, j);
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.journalBackButton,
        onClose: _leave,
        middle: Text(l10n.journalTitle, style: theme.textTheme.titleMedium),
      ),
      children: [
        if (detail.isLoading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          Text(l10n.errorGeneric, textAlign: TextAlign.center),
          Semantics(
            identifier: SemanticsIds.journalRetryButton,
            child: TextButton(
              onPressed: () => ref.invalidate(journalDetailProvider(widget.id)),
              child: Text(l10n.moneyRetry),
            ),
          ),
        ],
      ],
    );
  }

  Widget _sheet(AppLocalizations l10n, ThemeData theme, JournalDetail j) {
    final colors = theme.colorScheme;
    final view = ref.watch(moneyViewProvider);
    final draft = _draft;
    final seed = journalEditSeed(j, view);
    final currency = j.postings.first.currency.name;
    final original = j.postings.first.amountMinor.abs();
    final open = j.reversedAt == null && _changeable.contains(j.type);
    final income = j.type == JournalDetailTypeEnum.INCOME;
    final budgetsOnly = j.type == JournalDetailTypeEnum.ENVELOPE_TRANSFER;

    final from = draft == null ? seed?.from : draft.from;
    final to = draft == null ? seed?.to : draft.to;
    final at = draft?.at ?? j.occurredAt.toLocal();
    final transfer = from != null && to != null;
    // Without a place the amount and the date cannot be sent back.
    final whole = from != null || to != null;

    // The categories of its kind; none for a transfer, or while unknown.
    final user = ref.watch(serverUserProvider);
    final categories = [
      if (user != null && (income || j.type == JournalDetailTypeEnum.EXPENSE))
        for (final c
            in ref.watch(categoriesProvider(user)).value ??
                const <JournalCategory>[])
          if (c.income == income) c,
    ];
    final categoryId = draft == null ? j.categoryId : draft.category;
    final category = categories.where((c) => c.id == categoryId).firstOrNull;

    final amount = draft == null ? original : evaluate(draft.keys);
    final same = transfer && from == to;
    final sum = draft != null && RegExp('[+−×÷]').hasMatch(draft.keys);

    void save() {
      final note = _note.text.trim();
      final changed = draft!.category == j.categoryId ? null : draft.category;
      if (whole &&
          (amount != original ||
              draft.at != j.occurredAt.toLocal() ||
              draft.from != seed?.from ||
              draft.to != seed?.to)) {
        _amend(j, view, amount!, note, changed);
      } else if (note != (j.note ?? '') || changed != null) {
        _patch(j, note, changed);
      } else {
        setState(() => _draft = null);
      }
    }

    void show(_Pad pad) {
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() => _pad = _pad == pad ? _Pad.keys : pad);
    }

    Widget row(_Pad pad, String id, String label, String value) => NavRow(
      id: id,
      label: label,
      value: value,
      open: _pad == pad,
      onTap: draft == null || sending ? null : () => show(pad),
    );

    List<Widget> side(
      Place p, {
      required String account,
      required String budget,
      required bool source,
      bool withAccount = true,
      bool withBudget = true,
    }) {
      final a = _accountOf(view, p);
      return [
        if (withAccount)
          row(
            source ? _Pad.fromAccount : _Pad.toAccount,
            source
                ? SemanticsIds.journalEditFromAccountButton
                : SemanticsIds.journalEditToAccountButton,
            account,
            a.label,
          ),
        if (withBudget && a.budgeted)
          row(
            source ? _Pad.fromBudget : _Pad.toBudget,
            source
                ? SemanticsIds.journalEditFromBudgetButton
                : SemanticsIds.journalEditToBudgetButton,
            budget,
            _budgetName(l10n, view, a, p),
          ),
      ];
    }

    final when = DateFormat.yMMMMd(l10n.localeName).add_Hm().format(at);
    final rows = [
      if (categories.isNotEmpty)
        row(
          _Pad.category,
          SemanticsIds.journalEditCategoryButton,
          l10n.cardsCategory,
          category == null
              ? l10n.billsNoChoice
              : categoryName(l10n, category.code),
        ),
      if (from != null)
        ...side(
          from,
          source: true,
          account: transfer && !budgetsOnly
              ? l10n.transferFrom
              : l10n.navWallet,
          budget: budgetsOnly ? l10n.transferFrom : l10n.billsBudget,
        ),
      if (to != null)
        ...side(
          to,
          source: false,
          account: transfer ? l10n.transferTo : l10n.navWallet,
          budget: budgetsOnly ? l10n.transferTo : l10n.billsBudget,
          // A Budget transfer stays in one Wallet; an income has no Budget.
          withAccount: !budgetsOnly,
          withBudget: transfer,
        ),
      if (whole)
        row(_Pad.day, SemanticsIds.journalEditDateButton, l10n.billsDate, when)
      else ...[
        for (final p in j.postings)
          NavRow(
            label: _placeName(l10n, view, p),
            value: signedMoney(p.amountMinor, p.currency.name, l10n.localeName),
          ),
        NavRow(label: l10n.billsDate, value: when),
      ],
    ];

    final big = theme.textTheme.headlineLarge!;
    final figure = FitLine(
      style: big,
      alignment: Alignment.center,
      child: AmountText(
        draft != null
            ? exactMoney(amount ?? 0, currency, l10n.localeName)
            : transfer
            ? formatMoney(original, currency, l10n.localeName)
            : signedMoney(
                j.postings.first.amountMinor,
                currency,
                l10n.localeName,
              ),
        style: big,
      ),
    );
    final warning = draft == null
        ? null
        : amount == null
        ? l10n.addBadAmount
        : same
        ? l10n.transferSame
        : null;
    final small = theme.textTheme.bodySmall!;
    final budget = from?.budget == null || transfer
        ? null
        : view.budgets.where((b) => b.key == from!.budget).firstOrNull;

    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.journalBackButton,
        onClose: _leave,
        middle: Semantics(
          header: true,
          child: Text(
            switch (j.type) {
              JournalDetailTypeEnum.INCOME => l10n.journalTypeIncome,
              JournalDetailTypeEnum.EXPENSE => l10n.journalTypeExpense,
              JournalDetailTypeEnum.ENVELOPE_TRANSFER =>
                l10n.journalTypeBudgets,
              JournalDetailTypeEnum.ACCOUNT_TRANSFER =>
                l10n.journalTypeAccounts,
              JournalDetailTypeEnum.ASSET_SALE => l10n.journalTypeSale,
              _ => l10n.journalTypeOther,
            },
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ),
        confirmId: !open
            ? null
            : draft == null
            ? SemanticsIds.journalEditButton
            : SemanticsIds.journalEditSaveButton,
        confirmIcon: draft == null ? Icons.edit_outlined : Icons.check,
        confirmQuiet: draft == null,
        confirmLabel: draft == null
            ? l10n.journalEdit
            : sending
            ? l10n.reviewSaving
            : l10n.save,
        busy: sending,
        onConfirm: sending || amount == null || amount <= 0 || same
            ? null
            : draft == null
            ? () => _unlock(j, seed)
            : save,
      ),
      children: [
        KeepHeight(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: RingIcon(switch (j.type) {
                      _ when budget != null =>
                        budgetIcons[budgetIconKey(budget.icon, budget.name)]!,
                      JournalDetailTypeEnum.INCOME => Icons.south_west,
                      JournalDetailTypeEnum.EXPENSE => Icons.north_east,
                      _ => Icons.swap_horiz,
                    }),
                  ),
                  const SizedBox(height: 8),
                  Semantics(
                    identifier: SemanticsIds.journalEditAmountText,
                    liveRegion: draft != null,
                    button: draft != null && whole,
                    child: draft != null && whole
                        ? QuietTap(
                            onTap: () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              setState(() => _pad = _Pad.keys);
                            },
                            builder: (context, focused) => DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: focused
                                    ? Border.all(
                                        color: colors.primary,
                                        width: 2,
                                      )
                                    : null,
                              ),
                              child: figure,
                            ),
                          )
                        : figure,
                  ),
                  // The sum being typed or what is wrong with it; its room is
                  // kept, so nothing under it moves.
                  FitLine(
                    style: small,
                    alignment: Alignment.center,
                    child: warning != null
                        ? Semantics(
                            identifier: SemanticsIds.addWarningText,
                            liveRegion: true,
                            child: Text(
                              warning,
                              style: small.copyWith(color: colors.error),
                            ),
                          )
                        : Text(sum ? draft.keys : '', style: small),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Center(
                      child: draft == null
                          ? Text(
                              j.note ?? l10n.journalNoNote,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge!.copyWith(
                                color: j.note == null
                                    ? colors.onSurfaceVariant
                                    : null,
                              ),
                            )
                          : Semantics(
                              identifier: SemanticsIds.journalNoteInput,
                              label: l10n.journalNote,
                              child: TextField(
                                controller: _note,
                                enabled: !sending,
                                maxLength: 140,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyLarge,
                                // Bare text on the sheet, as when recording.
                                decoration: InputDecoration(
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  hintText: l10n.addNoteHint,
                                  hintStyle: theme.textTheme.bodyLarge!
                                      .copyWith(color: colors.onSurfaceVariant),
                                  counterText: '',
                                ),
                              ),
                            ),
                    ),
                  ),
                  if (j.reversedAt != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        j.amendedBy != null
                            ? l10n.journalAmended
                            : l10n.journalVoided,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: colors.error,
                        ),
                      ),
                    ),
                  RowCard(children: rows),
                  if (_request case final r?) ?failureText(r),
                ],
              ),
              if (open)
                PadSwitcher(
                  child: draft == null
                      ? _VoidPart(
                          key: const ValueKey('void'),
                          asking: _asking,
                          sending: sending,
                          onAsk: (asking) => setState(() => _asking = asking),
                          onVoid: () => _void(j),
                        )
                      : !whole && _pad == _Pad.keys
                      ? const SizedBox.shrink()
                      : Padding(
                          key: ValueKey(_pad),
                          padding: const EdgeInsets.only(top: 12),
                          child: _padFor(l10n, view, j, draft, categories),
                        ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _padFor(
    AppLocalizations l10n,
    MoneyView view,
    JournalDetail j,
    _Draft draft,
    List<JournalCategory> categories,
  ) {
    final budgetsOnly = j.type == JournalDetailTypeEnum.ENVELOPE_TRANSFER;
    void close() => setState(() => _pad = _Pad.keys);
    void set(VoidCallback change) => setState(() {
      change();
      _pad = _Pad.keys;
    });

    // Keeps the Budget where the new Wallet offers it too.
    Place placeOf(Account a, String? budget) => (
      walletId: a.walletId,
      pocket: a.pocket,
      budget: budgetsOn(view, a).any((b) => b.key == budget) ? budget : null,
    );

    Widget accounts(Place now, void Function(Place) take) => PickPanel<Account>(
      title: l10n.navWallet,
      options: accountOptions(
        l10n,
        // Only Wallets in the journal's currency can take or give the money.
        view.copyWith(
          wallets: [
            for (final w in view.wallets)
              if (w.currency == j.postings.first.currency.name) w,
          ],
        ),
        budgetedOnly: budgetsOnly,
      ),
      selected: (a) => a.walletId == now.walletId && a.pocket == now.pocket,
      onPick: (a) => set(() => take(placeOf(a, now.budget))),
      onClose: close,
    );

    Widget budgets(Place now, void Function(Place) take) {
      final a = _accountOf(view, now);
      return PickPanel<({String? budget})>(
        title: l10n.addPickBudget(a.label),
        options: budgetOptions(l10n, a, budgets: budgetsOn(view, a)),
        selected: (b) => b.budget == now.budget,
        onPick: (b) => set(() => take(placeOf(a, b.budget))),
        onClose: close,
      );
    }

    switch (_pad) {
      case _Pad.keys:
        return Keypad(
          onKey: (k) => setState(() => draft.keys = pressKey(draft.keys, k)),
        );
      case _Pad.category:
        return PickPanel<String>(
          title: l10n.cardsCategory,
          options: [
            for (final c in categories)
              (
                id: '${SemanticsIds.addCategoryOption}.${c.code}',
                label: categoryName(l10n, c.code),
                value: null,
                leading: null,
                result: c.id,
              ),
          ],
          selected: (id) => id == draft.category,
          onPick: (id) => set(() => draft.category = id),
          onClose: close,
        );
      case _Pad.fromAccount:
        return accounts(draft.from!, (p) {
          draft.from = p;
          // A Budget transfer stays in one Wallet.
          if (budgetsOnly) {
            draft.to = placeOf(_accountOf(view, p), draft.to!.budget);
          }
        });
      case _Pad.toAccount:
        return accounts(draft.to!, (p) => draft.to = p);
      case _Pad.fromBudget:
        return budgets(draft.from!, (p) => draft.from = p);
      case _Pad.toBudget:
        return budgets(draft.to!, (p) => draft.to = p);
      case _Pad.day:
        final now = DateTime.now();
        final own = DateUtils.dateOnly(j.occurredAt.toLocal());
        // The server takes five years back, and nothing ahead; the journal's
        // own day stays pickable even when it is older.
        final floor = DateTime(now.year - 5, now.month, now.day + 1);
        return SimpulCard(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
            child: DayCalendar(
              idPrefix: SemanticsIds.journalEditDayItem,
              day: draft.at,
              first: own.isBefore(floor) ? own : floor,
              last: now,
              onPick: (day) {
                // Only the day changes; today cannot be later than now.
                final t = draft.at;
                final next = DateTime(
                  day.year,
                  day.month,
                  day.day,
                  t.hour,
                  t.minute,
                  t.second,
                );
                setState(() => draft.at = next.isAfter(now) ? now : next);
              },
            ),
          ),
        );
    }
  }

  /// A posting's Wallet or Pocket and its Budget, for a journal the sheet only
  /// shows.
  static String _placeName(
    AppLocalizations l10n,
    MoneyView view,
    JournalPosting p,
  ) {
    final account = accountsOf(
      view,
    ).where((a) => (a.pocket ?? a.walletId) == p.accountId).firstOrNull?.label;
    final budget = p.envelopeId == null
        ? null
        : p.envelopeId == view.freeFundsId
        ? l10n.freeFunds
        : view.budgets.where((b) => b.key == p.envelopeId).firstOrNull?.name;
    return [?account, ?budget].join(' · ');
  }
}

/// The way to void at the bottom of the sheet. The question takes the room
/// above it that was already there, and its answers the place of the button.
class _VoidPart extends StatelessWidget {
  const _VoidPart({
    super.key,
    required this.asking,
    required this.sending,
    required this.onAsk,
    required this.onVoid,
  });

  final bool asking;
  final bool sending;
  final ValueChanged<bool> onAsk;
  final VoidCallback onVoid;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Visibility(
          visible: asking,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Semantics(
            liveRegion: true,
            child: Text(
              l10n.journalVoidBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall!.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (!asking)
          Semantics(
            container: true,
            identifier: SemanticsIds.journalVoidButton,
            child: TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(88, 52),
                backgroundColor: colors.surface,
                foregroundColor: colors.error,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: sending ? null : () => onAsk(true),
              child: Text(l10n.journalVoid),
            ),
          )
        else
          Row(
            spacing: 8,
            children: [
              // On the left: a second tap by the same thumb lands on "keep".
              Expanded(
                child: Semantics(
                  container: true,
                  identifier: SemanticsIds.journalVoidConfirmButton,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.error,
                      foregroundColor: colors.onError,
                    ),
                    onPressed: sending ? null : onVoid,
                    child: Text(
                      l10n.journalVoidConfirm,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Semantics(
                  container: true,
                  identifier: SemanticsIds.journalVoidCancelButton,
                  child: OutlinedButton(
                    onPressed: sending ? null : () => onAsk(false),
                    child: Text(
                      l10n.journalVoidKeep,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
