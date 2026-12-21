import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/api_error.dart';
import '../../../core/design/choice_row.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_field.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/money.dart';
import '../domain/bill.dart';
import 'bills_controller.dart';

/// S59: a new recurring item.
class BillFormScreen extends ConsumerStatefulWidget {
  const BillFormScreen({super.key});

  @override
  ConsumerState<BillFormScreen> createState() => _BillFormScreenState();
}

class _BillFormScreenState extends ConsumerState<BillFormScreen> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  var _kind = BillKind.expense;
  var _cycle = BillCycle.monthly;
  String? _account;
  String? _budget;
  DateTime? _start;
  String? _error;
  var _sending = false;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/bills');

  Future<void> _pickStart(DateTime today) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _start ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 5),
    );
    if (picked != null) setState(() => _start = picked);
  }

  Future<void> _save(
    AppLocalizations l10n,
    String currency,
    DateTime today,
    Account? account,
  ) async {
    if (_sending) return;
    final minor = parseMoney(_amount.text, currency);
    String? error;
    if (_name.text.trim().isEmpty) {
      error = l10n.billsNameRequired;
    } else if (minor == null || minor <= 0) {
      error = l10n.billsAmountInvalid;
    } else if (account == null) {
      error = l10n.billsNeedAccount;
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final budgets = _kind == BillKind.expense && account!.budgeted
        ? account.budgets
        : const [];
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref
          .read(billsProvider.notifier)
          .create(
            BillInput(
              kind: _kind,
              name: _name.text.trim(),
              amountMinor: minor!,
              accountId: _keyOf(account!),
              budgetId: budgets.any((b) => b.key == _budget) ? _budget : null,
              cycle: _cycle,
              anchorDate: _start ?? today,
              currency: account.currency,
            ),
          );
      if (mounted) _close();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = switch (problemCode(e)) {
          'LIMIT_REACHED' => l10n.billsErrorLimit,
          'ARCHIVED' || 'ACCOUNT_HAS_POCKETS' => l10n.billsErrorAccount,
          'VALIDATION_FAILED' => l10n.billsErrorInvalid,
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
    final start = _start ?? today;
    final accounts = accountsOf(view);
    final account =
        accounts.where((a) => _keyOf(a) == _account).firstOrNull ??
        accounts.firstOrNull;
    // The amount is in the currency of the account it moves in.
    final currency = account?.currency ?? view.currency;
    final shown = parseMoney(_amount.text, currency) ?? 0;
    // Only an expense is taken from a Budget (FR-REC-01).
    final budgets =
        account == null || _kind == BillKind.income || !account.budgeted
        ? const <BudgetView>[]
        : account.budgets;

    final cycles = [
      (BillCycle.weekly, 'weekly', l10n.billsCycleWeekly),
      (BillCycle.biweekly, 'biweekly', l10n.billsCycleBiweekly),
      (BillCycle.monthly, 'monthly', l10n.billsCycleMonthly),
      (BillCycle.quarterly, 'quarterly', l10n.billsCycleQuarterly),
      (BillCycle.yearly, 'yearly', l10n.billsCycleYearly),
    ];

    return SimpulPage(
      compact: true,
      title: l10n.billsFormTitle,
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
            formatMoney(shown, currency, l10n.localeName),
            style: theme.textTheme.headlineLarge,
          ),
        ),
        const SizedBox(height: 16),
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
              child: SimpulField(
                label: l10n.billsAmount,
                controller: _amount,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() => _error = null),
              ),
            ),
            if (accounts.isNotEmpty) ...[
              _Label(l10n.billsWallet),
              ChoiceRow<String>(
                idPrefix: SemanticsIds.billFormWalletItem,
                selected: account == null ? '' : _keyOf(account),
                onSelected: (key) => setState(() {
                  _account = key;
                  _budget = null;
                }),
                options: [
                  for (final a in accounts) (_keyOf(a), _keyOf(a), a.label),
                ],
              ),
            ],
            if (budgets.isNotEmpty) ...[
              _Label(l10n.billsBudget),
              ChoiceRow<String?>(
                idPrefix: SemanticsIds.billFormBudgetItem,
                selected: _budget,
                onSelected: (b) => setState(() => _budget = b),
                options: [
                  (null, 'none', l10n.billsNoChoice),
                  for (final b in budgets) (b.key, b.key, b.name),
                ],
              ),
            ],
            _Label(l10n.billsCycle),
            ChoiceRow<BillCycle>(
              idPrefix: SemanticsIds.billFormCycleItem,
              selected: _cycle,
              onSelected: (c) => setState(() => _cycle = c),
              options: cycles,
            ),
            RowCard(
              children: [
                NavRow(
                  id: SemanticsIds.billFormStartButton,
                  label: l10n.billsStart,
                  value: DateFormat.yMMMMd(l10n.localeName).format(start),
                  onTap: () => _pickStart(today),
                ),
              ],
            ),
            Text(
              l10n.billsChargedOn(start.day),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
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
