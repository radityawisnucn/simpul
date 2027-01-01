import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/api_error.dart';
import '../../../core/design/choice_row.dart';
import '../../../core/design/loading.dart';
import '../../../core/design/range_calendar.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../auth/presentation/session_controller.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../../record/presentation/entry_parts.dart' show InSight, PickPanel;
import '../../money_view/money_view.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/amount_field.dart';
import '../../setup/presentation/figure_head.dart';
import '../../../core/design/motion.dart';
import '../../money/data/money_repository.dart' show JournalCategory;
import '../../record/presentation/categories.dart';
import '../domain/bill.dart';
import '../domain/bill_finder.dart' show FoundBill;
import '../domain/bill_guess.dart';
import 'bill_suggestions.dart';
import '../../../core/design/budget_icons.dart';
import '../../../core/design/icon_pill.dart';
import '../../../core/design/simpul_field.dart';
import 'bills_controller.dart';

/// S59: a new recurring item, or with [id] the form of an existing one. An
/// existing item keeps its kind and its account.
class BillFormScreen extends ConsumerStatefulWidget {
  const BillFormScreen({super.key, this.id, this.found});

  /// What a new one starts as: a bill found in the history (ADR-0073).
  final FoundBill? found;

  final String? id;

  @override
  ConsumerState<BillFormScreen> createState() => _BillFormScreenState();
}

enum _Open { wallet, cycle, day }

class _BillFormScreenState extends ConsumerState<BillFormScreen> {
  /// The item being edited, found once the list has loaded and kept after
  /// that, so a reload that drops it does not blank the form.
  Bill? _bill;
  late final _name = TextEditingController(
    text: _bill?.name ?? widget.found?.name,
  );
  late final _amount = TextEditingController(
    text: switch ((_bill, widget.found)) {
      (final bill?, _) => _typed(bill.amountMinor, bill.currency),
      (_, final found?) => _typed(found.amountMinor, found.currency),
      _ => null,
    },
  );
  String _typed(int minor, String currency) =>
      amountText(minor, currency, AppLocalizations.of(context).localeName);

  late var _kind = _bill?.kind ?? BillKind.expense;
  late var _cycle = _bill?.cycle ?? widget.found?.cycle ?? BillCycle.monthly;
  late String? _account = _bill?.accountId;
  late String? _budget = _bill?.budgetId;

  /// Chosen by hand: the name does not change them any more.
  var _kindPicked = false;
  late var _cyclePicked = widget.found != null;
  var _budgetPicked = false;

  /// Code of the category chosen by hand; else the one the name speaks of.
  String? _category;
  var _allCategories = false;

  /// What opened under its pill.
  _Open? _open;
  late final _note = TextEditingController(text: _bill?.note);
  late var _noting = _bill?.note != null;

  /// Only a date the user picked: it moves the due date (BR-37).
  late DateTime? _start = widget.found?.next;
  String? _error;
  var _sending = false;
  var _allBudgets = false;

  /// The Budgets there were when one was being added; the one that is not
  /// among them is picked once it is here.
  Set<String>? _before;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  /// [saved] tells whoever opened the form that it is done.
  void _close({bool saved = false}) =>
      context.canPop() ? context.pop(saved) : context.go('/bills');

  /// The EXPENSE and INCOME categories, or none while they are not known.
  List<JournalCategory> _catalog({bool watch = true}) {
    final user = ref.read(serverUserProvider);
    if (user == null) return const [];
    final all = categoriesProvider(user);
    return (watch ? ref.watch(all) : ref.read(all)).value ?? const [];
  }

  /// The category of its payments: chosen, else what the name speaks of or
  /// the whole that is part of, else what it had.
  JournalCategory? _categoryOf(List<JournalCategory> all) {
    final income = _kind == BillKind.income;
    final guess = guessBill(_name.text);
    for (final code in [
      ?_category,
      if (_bill?.categoryId == null &&
          guess != null &&
          guess.kind == _kind) ...[
        guess.category,
        wholeOf(guess.category),
      ],
    ]) {
      final found = all
          .where((c) => c.code == code && c.income == income)
          .firstOrNull;
      if (found != null) return found;
    }
    return all.where((c) => c.id == _bill?.categoryId).firstOrNull;
  }

  /// Fills in what the name speaks of; what was chosen by hand stays.
  void _guess(List<BudgetView> budgets, List<JournalCategory> all) {
    if (_bill != null) return;
    final guess = guessBill(_name.text);
    if (!_kindPicked) _kind = guess?.kind ?? BillKind.expense;
    if (!_cyclePicked) _cycle = guess?.cycle ?? BillCycle.monthly;
    if (_budgetPicked) return;
    // The Budget kept for that category, or for the whole of it.
    _budget = guess == null
        ? null
        : [
            for (final code in [guess.category, wholeOf(guess.category)])
              for (final c in all)
                if (c.code == code)
                  for (final b in budgets)
                    if (b.defaultCategoryId == c.id) b.key,
          ].firstOrNull;
  }

  /// Every Budget the server takes, not only the ones the account holds money
  /// of (BR-03).
  List<BudgetView> _budgetsFor(MoneyView view, Account? account) =>
      account == null ? const [] : budgetsOn(view, account);

  Future<void> _save(
    AppLocalizations l10n,
    String currency,
    DateTime today,
    Account? account,
  ) async {
    if (_sending) return;
    final minor = parseMoney(_amount.text, currency);
    final bill = _bill;
    String? error;
    if (_name.text.trim().isEmpty) {
      error = l10n.billsNameRequired;
    } else if (minor == null || minor <= 0) {
      error = l10n.billsAmountInvalid;
    } else if (account == null && bill == null) {
      error = l10n.billsNeedAccount;
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final budgets = _budgetsFor(ref.read(moneyViewProvider), account);
    // Only an expense is taken from a Budget (FR-REC-01).
    final budgetId =
        _kind == BillKind.expense && budgets.any((b) => b.key == _budget)
        ? _budget
        : null;
    final categoryId = _categoryOf(_catalog(watch: false))?.id;
    final note = _note.text.trim();
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final bills = ref.read(
        billsProvider(ref.read(sessionUserProvider)).notifier,
      );
      if (bill != null) {
        await bills.edit(
          bill,
          BillEdit(
            name: _name.text.trim(),
            amountMinor: minor!,
            cycle: _cycle,
            budgetId: budgetId,
            anchorDate: _start,
            categoryId: categoryId == bill.categoryId ? null : categoryId,
            note: note.isEmpty || note == bill.note ? null : note,
          ),
        );
      } else {
        await bills.create(
          BillInput(
            kind: _kind,
            name: _name.text.trim(),
            amountMinor: minor!,
            accountId: _keyOf(account!),
            budgetId: budgetId,
            cycle: _cycle,
            anchorDate: _start ?? today,
            currency: account.currency,
            categoryId: categoryId,
            note: note.isEmpty ? null : note,
          ),
        );
      }
      if (mounted) _close(saved: true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = switch (problemCode(e)) {
          'LIMIT_REACHED' => l10n.billsErrorLimit(
            ref.read(sessionControllerProvider).value?.isDemo ?? false
                ? 25
                : 50,
          ),
          'ARCHIVED' || 'ACCOUNT_HAS_POCKETS' => l10n.billsErrorAccount,
          'VALIDATION_FAILED' || 'CURRENCY_MISMATCH' => l10n.billsErrorInvalid,
          'ENVELOPE_NOT_ALLOWED' => l10n.billsErrorBudget,
          'NOT_FOUND' => l10n.billsErrorGone,
          'VERSION_CONFLICT' => l10n.billsErrorChanged,
          _ => rateLimitMessage(l10n, e) ?? l10n.errorGeneric,
        };
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final today = DateUtils.dateOnly(ref.watch(billsClockProvider)());
    final editing = widget.id != null;
    final list = ref.watch(billsProvider(ref.watch(sessionUserProvider)));
    if (editing && _bill == null) {
      _bill = list.value?.bills.where((b) => b.id == widget.id).firstOrNull;
    }
    final bill = _bill;
    final start = _start ?? bill?.nextDue ?? today;
    final accounts = accountsOf(view);
    final account =
        accounts.where((a) => _keyOf(a) == _account).firstOrNull ??
        (editing ? null : accounts.firstOrNull);
    // The amount is in the currency of the account it moves in.
    final currency = account?.currency ?? bill?.currency ?? view.currency;
    final budgets = _budgetsFor(view, account);
    final catalog = _catalog();
    // A bill that was found has its name before the categories are here.
    if (!editing && _budget == null) _guess(budgets, catalog);
    if (_before case final before?) {
      final made = budgets.where((b) => !before.contains(b.key)).firstOrNull;
      if (made != null) {
        _budget = made.key;
        _budgetPicked = true;
        _before = null;
      }
    }
    const few = 5;
    final shownBudgets = _allBudgets || budgets.length <= few
        ? budgets
        : [
            ...budgets.where((b) => b.key == _budget),
            ...budgets.where((b) => b.key != _budget),
          ].take(few);

    final cycles = [
      (BillCycle.weekly, 'weekly', l10n.billsCycleWeekly),
      (BillCycle.biweekly, 'biweekly', l10n.billsCycleBiweekly),
      (BillCycle.monthly, 'monthly', l10n.billsCycleMonthly),
      (BillCycle.quarterly, 'quarterly', l10n.billsCycleQuarterly),
      (BillCycle.yearly, 'yearly', l10n.billsCycleYearly),
    ];

    if (editing && bill == null) {
      return SimpulPage(
        title: l10n.billsEditTitle,
        backId: SemanticsIds.billFormBackButton,
        onBack: _close,
        children: [
          if (list.isLoading)
            Loading(
              onRetry: () =>
                  ref.invalidate(billsProvider(ref.read(sessionUserProvider))),
              child: const Column(
                spacing: 10,
                children: [
                  Bone(width: 180, height: 30, radius: 10),
                  SizedBox(height: 4),
                  Bone(height: 50, radius: 14),
                  Bone(height: 50, radius: 14),
                  Bone(height: 50, radius: 14),
                  Bone(height: 50, radius: 14),
                ],
              ),
            )
          else if (!list.hasValue) ...[
            Semantics(
              identifier: SemanticsIds.billsLoadErrorText,
              liveRegion: true,
              child: Text(l10n.billsLoadFailed),
            ),
            const SizedBox(height: 12),
            Semantics(
              container: true,
              identifier: SemanticsIds.billsRetryButton,
              child: FilledButton(
                onPressed: () => ref.invalidate(
                  billsProvider(ref.read(sessionUserProvider)),
                ),
                child: Text(l10n.moneyRetry),
              ),
            ),
          ] else
            Text(l10n.billsErrorGone),
        ],
      );
    }

    void toggle(_Open which) {
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() => _open = _open == which ? null : which);
    }

    final picked = _categoryOf(catalog);
    final kinds = [
      for (final c in catalog)
        if (c.income == (_kind == BillKind.income) && !isPart(c.code)) c.code,
    ];
    // What bills are mostly for, the one picked always among them.
    final usual = [
      for (final code in [
        if (picked != null) wholeOf(picked.code),
        'bills_utilities',
        'internet',
        'subscriptions',
        'housing',
        'health',
        'installments',
        ...kinds,
      ])
        if (kinds.contains(code)) code,
    ];
    final shownKinds = [
      ...{...usual}.take(6),
    ];
    void categorise(String code) => setState(() {
      _category = code;
      _allCategories = false;
    });

    return SimpulPage(
      title: editing ? l10n.billsEditTitle : l10n.billsFormTitle,
      backId: SemanticsIds.billFormBackButton,
      onBack: _close,
      trailing: ConfirmButton(
        id: SemanticsIds.billFormSaveButton,
        label: _sending ? l10n.reviewSaving : l10n.billsSaveBill,
        busy: _sending,
        onPressed: _sending
            ? null
            : () => _save(l10n, currency, today, account),
      ),
      children: [
        FigureHead(
          currency: currency,
          amount: _amount,
          amountId: SemanticsIds.billFormAmountInput,
          amountLabel: l10n.billsAmount,
          onAmount: (_) => setState(() => _error = null),
          name: _name,
          nameId: SemanticsIds.billFormNameInput,
          nameHint: l10n.billsName,
          onName: (_) => setState(() {
            _error = null;
            _guess(budgets, catalog);
          }),
          // Under the tick that failed.
          error: _error,
          errorId: SemanticsIds.billFormErrorText,
        ),
        if (!editing) ...[
          SmoothSize(
            child: BillSuggestions(
              name: _name.text,
              suggestId: SemanticsIds.billFormSuggestItem,
              detectedId: SemanticsIds.billFormDetectedText,
              onPick: (name) => setState(() {
                _name.text = name;
                _error = null;
                _guess(budgets, catalog);
              }),
            ),
          ),
          ChoiceRow<BillKind>(
            centered: true,
            idPrefix: SemanticsIds.billFormKindItem,
            selected: _kind,
            onSelected: (k) => setState(() {
              _kind = k;
              _kindPicked = true;
              _category = null;
            }),
            options: [
              (BillKind.expense, 'expense', l10n.billsKindExpense),
              (BillKind.income, 'income', l10n.billsKindIncome),
            ],
          ),
        ],
        PillWrap(
          children: [
            if (!editing && account != null)
              IconPill(
                id: SemanticsIds.billFormWalletButton,
                icon: Icons.account_balance_wallet_outlined,
                label: account.label,
                open: _open == _Open.wallet,
                onTap: () => toggle(_Open.wallet),
              ),
            IconPill(
              id: SemanticsIds.billFormCycleButton,
              icon: Icons.repeat,
              label: cycles.firstWhere((c) => c.$1 == _cycle).$3,
              open: _open == _Open.cycle,
              onTap: () => toggle(_Open.cycle),
            ),
            IconPill(
              id: SemanticsIds.billFormStartButton,
              icon: Icons.calendar_today_outlined,
              label: DateFormat.yMMMd(l10n.localeName).format(start),
              open: _open == _Open.day,
              onTap: () => toggle(_Open.day),
            ),
          ],
        ),
        SmoothSize(
          child: switch (_open) {
            null => const SizedBox(width: double.infinity),
            final open => InSight(
              key: ValueKey(open),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: switch (open) {
                  _Open.wallet => PickPanel<Account>(
                    options: accountOptions(
                      l10n,
                      view,
                      idOf: (a) =>
                          '${SemanticsIds.billFormWalletItem}.${_keyOf(a)}',
                    ),
                    selected: (a) =>
                        account != null && _keyOf(a) == _keyOf(account),
                    onPick: (a) => setState(() {
                      _open = null;
                      _account = _keyOf(a);
                      _amount.text = retyped(
                        _amount.text,
                        currency,
                        a.currency,
                        l10n.localeName,
                      );
                      _budget = null;
                      _budgetPicked = false;
                    }),
                  ),
                  _Open.cycle => ChoiceRow<BillCycle>(
                    centered: true,
                    idPrefix: SemanticsIds.billFormCycleItem,
                    selected: _cycle,
                    onSelected: (c) => setState(() {
                      _open = null;
                      _cycle = c;
                      _cyclePicked = true;
                    }),
                    options: cycles,
                  ),
                  _Open.day => SimpulCard(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
                      child: DayCalendar(
                        idPrefix: SemanticsIds.billFormDayItem,
                        day: start,
                        // The server takes a year back.
                        first: DateTime(today.year - 1, today.month, today.day),
                        last: DateTime(today.year + 5, today.month, today.day),
                        onPick: (day) => setState(() {
                          _open = null;
                          _start = day;
                        }),
                      ),
                    ),
                  ),
                },
              ),
            ),
          },
        ),
        Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 10),
          child: Text(
            (editing ? l10n.billsNextOn : l10n.billsFirstOn)(
              DateFormat.yMMMMEEEEd(l10n.localeName).format(start),
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (kinds.isNotEmpty) ...[
          SmoothSize(
            child: _allCategories
                ? CategoryGrid(
                    idPrefix: SemanticsIds.billFormCategoryItem,
                    selected: picked == null ? null : wholeOf(picked.code),
                    codes: kinds,
                    onSelected: categorise,
                  )
                : PillWrap(
                    children: [
                      for (final code in shownKinds)
                        IconPill(
                          id: '${SemanticsIds.billFormCategoryItem}.$code',
                          icon: budgetIcons[categoryIcon(code)],
                          color: categoryColor(context, code),
                          label: categoryName(l10n, code),
                          selected:
                              picked != null && wholeOf(picked.code) == code,
                          onTap: () => categorise(code),
                        ),
                      if (kinds.length > shownKinds.length)
                        IconPill(
                          id: SemanticsIds.billFormAllCategoriesButton,
                          icon: Icons.grid_view,
                          label: l10n.addCategoryAll,
                          onTap: () => setState(() => _allCategories = true),
                        ),
                    ],
                  ),
          ),
          SmoothSize(
            child: CategoryParts(
              centered: true,
              idPrefix: SemanticsIds.billFormCategoryItem,
              selected: picked?.code,
              codes: [
                if (picked != null)
                  for (final c in catalog)
                    if (isPart(c.code) &&
                        wholeOf(c.code) == wholeOf(picked.code))
                      c.code,
              ],
              onSelected: categorise,
            ),
          ),
          const SizedBox(height: 4),
        ],
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            if (budgets.isNotEmpty || (account?.budgeted ?? false)) ...[
              _Label(l10n.billsBudget),
              // An income has none; its place stays, or the rows below would
              // jump (ADR-0053).
              Stack(
                children: [
                  Visibility(
                    visible: _kind == BillKind.expense,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: ChoiceRow<String?>(
                      centered: true,
                      idPrefix: SemanticsIds.billFormBudgetItem,
                      selected: _budget,
                      onSelected: (b) => setState(() {
                        _budget = b;
                        _budgetPicked = true;
                      }),
                      options: [
                        // An empty Budget cannot be sent, so a set one stays set.
                        if (bill?.budgetId == null)
                          (null, 'none', l10n.billsNoChoice),
                        for (final b in shownBudgets) (b.key, b.key, b.name),
                      ],
                      more: [
                        if (budgets.length > few)
                          Semantics(
                            identifier: SemanticsIds.billFormAllBudgetsButton,
                            expanded: _allBudgets,
                            child: TextButton.icon(
                              iconAlignment: IconAlignment.end,
                              icon: Icon(
                                _allBudgets
                                    ? Icons.expand_less
                                    : Icons.expand_more,
                                size: 18,
                              ),
                              style: TextButton.styleFrom(
                                textStyle: theme.textTheme.labelMedium,
                              ),
                              onPressed: () =>
                                  setState(() => _allBudgets = !_allBudgets),
                              label: Text(l10n.addCategoryAll),
                            ),
                          ),
                        // The sample keeps no empty Budget, as on the Budget list.
                        if (ref.watch(serverUserProvider) != null)
                          DashedPill(
                            id: SemanticsIds.billFormAddBudgetButton,
                            label: l10n.billsBudget,
                            onPressed: () {
                              _before = {for (final b in budgets) b.key};
                              context.push('/envelopes/new');
                            },
                          ),
                      ],
                    ),
                  ),
                  if (_kind == BillKind.income && account != null)
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: Text(
                        l10n.addIntoFree(account.label),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                ],
              ),
            ],
            SmoothSize(
              child: _noting
                  ? Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Semantics(
                        identifier: SemanticsIds.billFormNoteInput,
                        child: SimpulField(
                          label: l10n.wealthNoteAdd,
                          controller: _note,
                          hint: l10n.billsNoteHint,
                          formatters: [LengthLimitingTextInputFormatter(140)],
                          textCapitalization: TextCapitalization.sentences,
                        ),
                      ),
                    )
                  : PillWrap(
                      children: [
                        DashedPill(
                          id: SemanticsIds.billFormNoteButton,
                          label: l10n.wealthNoteAdd,
                          onPressed: () => setState(() => _noting = true),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ],
    );
  }
}

String _keyOf(Account a) => a.pocket ?? a.walletId;

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall!.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}
