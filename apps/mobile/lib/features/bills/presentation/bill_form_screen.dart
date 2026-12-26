import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api_error.dart';
import '../../../core/design/choice_row.dart';
import '../../../core/design/loading.dart';
import '../../../core/design/range_calendar.dart';
import '../../../core/design/select_field.dart';
import '../../../core/design/simpul_field.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/amount_field.dart';
import '../domain/bill.dart';
import 'bills_controller.dart';

/// S59: a new recurring item, or with [id] the form of an existing one. An
/// existing item keeps its kind and its account.
class BillFormScreen extends ConsumerStatefulWidget {
  const BillFormScreen({super.key, this.id});

  final String? id;

  @override
  ConsumerState<BillFormScreen> createState() => _BillFormScreenState();
}

class _BillFormScreenState extends ConsumerState<BillFormScreen> {
  /// The item being edited, found once the list has loaded and kept after
  /// that, so a reload that drops it does not blank the form.
  Bill? _bill;
  late final _name = TextEditingController(text: _bill?.name);
  late final _amount = TextEditingController(
    text: _bill == null
        ? null
        : amountText(
            _bill!.amountMinor,
            _bill!.currency,
            AppLocalizations.of(context).localeName,
          ),
  );
  late var _kind = _bill?.kind ?? BillKind.expense;
  late var _cycle = _bill?.cycle ?? BillCycle.monthly;
  late String? _account = _bill?.accountId;
  late String? _budget = _bill?.budgetId;

  /// Only a date the user picked: it moves the due date (BR-37).
  DateTime? _start;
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
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/bills');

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
          ),
        );
      }
      if (mounted) _close();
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
          _ => l10n.errorGeneric,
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
    final shown = parseMoney(_amount.text, currency) ?? 0;
    final budgets = _budgetsFor(view, account);
    if (_before case final before?) {
      final made = budgets.where((b) => !before.contains(b.key)).firstOrNull;
      if (made != null) {
        _budget = made.key;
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
        backIcon: Icons.close,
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

    return SimpulPage(
      title: editing ? l10n.billsEditTitle : l10n.billsFormTitle,
      backIcon: Icons.close,
      backId: SemanticsIds.billFormBackButton,
      onBack: _close,
      actions: [
        if (_error != null)
          Semantics(
            identifier: SemanticsIds.billFormErrorText,
            liveRegion: true,
            child: Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        Semantics(
          identifier: SemanticsIds.billFormSaveButton,
          child: FilledButton(
            onPressed: _sending
                ? null
                : () => _save(l10n, currency, today, account),
            child: Text(_sending ? l10n.reviewSaving : l10n.billsSaveBill),
          ),
        ),
      ],
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            exactMoney(shown, currency, l10n.localeName),
            style: theme.textTheme.headlineLarge,
          ),
        ),
        const SizedBox(height: 16),
        if (!editing) ...[
          ChoiceRow<BillKind>(
            idPrefix: SemanticsIds.billFormKindItem,
            selected: _kind,
            onSelected: (k) => setState(() => _kind = k),
            options: [
              (BillKind.expense, 'expense', l10n.billsKindExpense),
              (BillKind.income, 'income', l10n.billsKindIncome),
            ],
          ),
          const SizedBox(height: 12),
        ],
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Semantics(
              identifier: SemanticsIds.billFormNameInput,
              child: SimpulField(
                label: l10n.billsName,
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() => _error = null),
              ),
            ),
            Semantics(
              identifier: SemanticsIds.billFormAmountInput,
              child: MoneyField(
                label: l10n.billsAmount,
                controller: _amount,
                currency: currency,
                onChanged: (_) => setState(() => _error = null),
              ),
            ),
            if (!editing && accounts.isNotEmpty) ...[
              SelectField<String>(
                id: SemanticsIds.billFormWalletButton,
                label: l10n.billsWallet,
                selected: account == null ? null : _keyOf(account),
                onSelected: (key) => setState(() {
                  _account = key;
                  _amount.text = retyped(
                    _amount.text,
                    currency,
                    accounts.firstWhere((a) => _keyOf(a) == key).currency,
                    l10n.localeName,
                  );
                  _budget = null;
                }),
                options: [
                  for (final a in accounts)
                    (
                      value: _keyOf(a),
                      id: '${SemanticsIds.billFormWalletItem}.${_keyOf(a)}',
                      label: a.label,
                      leading: SizedBox(
                        width: 32,
                        child: accountSwatch(view, a),
                      ),
                    ),
                ],
              ),
            ],
            SelectField<BillCycle>(
              id: SemanticsIds.billFormCycleButton,
              label: l10n.billsCycle,
              selected: _cycle,
              onSelected: (c) => setState(() => _cycle = c),
              options: [
                for (final (value, id, label) in cycles)
                  (
                    value: value,
                    id: '${SemanticsIds.billFormCycleItem}.$id',
                    label: label,
                    leading: null,
                  ),
              ],
            ),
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
                      idPrefix: SemanticsIds.billFormBudgetItem,
                      selected: _budget,
                      onSelected: (b) => setState(() => _budget = b),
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
            DayRow(
              id: SemanticsIds.billFormStartButton,
              dayPrefix: SemanticsIds.billFormDayItem,
              label: editing ? l10n.billsDue : l10n.billsStart,
              day: start,
              // The server takes a year back.
              first: DateTime(today.year - 1, today.month, today.day),
              last: DateTime(today.year + 5, today.month, today.day),
              onPick: (day) => setState(() => _start = day),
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
