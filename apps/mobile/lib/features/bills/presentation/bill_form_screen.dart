import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/choice_row.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_field.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../domain/bill.dart';
import 'bills_controller.dart';

/// Budget names a Wallet offers, Pocket Budgets included.
List<String> _budgetNames(WalletView w) => {
  ...w.budgets.map((b) => b.name),
  for (final p in w.pockets) ...p.budgets.map((b) => b.name),
}.toList();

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
  String? _wallet;
  String? _budget;
  DateTime? _start;
  String? _error;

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

  void _save(AppLocalizations l10n, String currency, DateTime today) {
    final minor = parseMoney(_amount.text, currency);
    String? error;
    if (_name.text.trim().isEmpty) {
      error = l10n.billsNameRequired;
    } else if (minor == null || minor <= 0) {
      error = l10n.billsAmountInvalid;
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final controller = ref.read(billsProvider.notifier);
    controller.add(
      Bill(
        id: controller.newId(),
        name: _name.text.trim(),
        kind: _kind,
        amountMinor: minor!,
        cycle: _cycle,
        nextDue: _start ?? today,
        walletName: _wallet,
        budgetName: _budget,
      ),
    );
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final today = DateUtils.dateOnly(ref.watch(billsClockProvider)());
    final start = _start ?? today;
    final shown = parseMoney(_amount.text, view.currency) ?? 0;
    final wallet = view.wallets.where(
      (w) => '${w.institutionName} · ${w.name}' == _wallet,
    );
    final budgets = wallet.isEmpty
        ? const <String>[]
        : _budgetNames(wallet.first);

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
            onPressed: () => _save(l10n, view.currency, today),
            child: Text(l10n.billsSaveBill),
          ),
        ),
      ],
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatMoney(shown, view.currency, l10n.localeName),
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
            if (view.wallets.isNotEmpty) ...[
              _Label(l10n.billsWallet),
              ChoiceRow<String?>(
                idPrefix: SemanticsIds.billFormWalletItem,
                selected: _wallet,
                onSelected: (w) => setState(() {
                  _wallet = w;
                  _budget = null;
                }),
                options: [
                  (null, 'none', l10n.billsNoChoice),
                  for (final w in view.wallets)
                    (
                      '${w.institutionName} · ${w.name}',
                      w.id,
                      '${w.institutionName} · ${w.name}',
                    ),
                ],
              ),
            ],
            if (budgets.isNotEmpty) ...[
              _Label(l10n.billsBudget),
              ChoiceRow<String?>(
                idPrefix: '${SemanticsIds.billFormWalletItem}.budget',
                selected: _budget,
                onSelected: (b) => setState(() => _budget = b),
                options: [
                  (null, 'none', l10n.billsNoChoice),
                  for (final b in budgets) (b, b, b),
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
