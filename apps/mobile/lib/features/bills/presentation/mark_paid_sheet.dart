import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/amount_field.dart';
import '../domain/bill.dart';

/// S58: confirm the amount and the date. Resolves to both, or null when the
/// sheet is dismissed.
Future<({int amountMinor, DateTime on})?> showMarkPaidSheet(
  BuildContext context,
  Bill bill,
  String currency,
  DateTime today,
) => showModalBottomSheet<({int amountMinor, DateTime on})>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
  builder: (context) =>
      _MarkPaidSheet(bill: bill, currency: currency, today: today),
);

class _MarkPaidSheet extends StatefulWidget {
  const _MarkPaidSheet({
    required this.bill,
    required this.currency,
    required this.today,
  });

  final Bill bill;
  final String currency;
  final DateTime today;

  @override
  State<_MarkPaidSheet> createState() => _MarkPaidSheetState();
}

class _MarkPaidSheetState extends State<_MarkPaidSheet> {
  late final _amount = TextEditingController(
    text: amountText(
      widget.bill.amountMinor,
      widget.currency,
      AppLocalizations.of(context).localeName,
    ),
  );
  late var _date = widget.today;
  var _invalid = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_date.year - 1),
      lastDate: widget.today,
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    final minor = parseMoney(_amount.text, widget.currency);
    if (minor == null || minor <= 0) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop((amountMinor: minor, on: _date));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final income = widget.bill.kind == BillKind.income;
    final shown = parseMoney(_amount.text, widget.currency) ?? 0;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            child: Text(
              income ? l10n.billsMarkReceived : l10n.billsMarkPaid,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatMoney(shown, widget.currency, l10n.localeName),
              style: theme.textTheme.headlineLarge,
            ),
          ),
          Text(widget.bill.name, textAlign: TextAlign.center, style: muted),
          Semantics(
            identifier: SemanticsIds.billsPayAmountInput,
            child: MoneyField(
              label: l10n.billsAmount,
              controller: _amount,
              currency: widget.currency,
              error: _invalid ? l10n.billsAmountInvalid : null,
              onChanged: (_) => setState(() => _invalid = false),
            ),
          ),
          Semantics(
            identifier: SemanticsIds.billsPayDateButton,
            button: true,
            child: ListTile(
              tileColor: theme.colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(l10n.billsDate),
              trailing: Text(
                DateFormat.yMMMd(l10n.localeName).format(_date),
                style: theme.textTheme.titleMedium,
              ),
              onTap: _pickDate,
            ),
          ),
          Text(
            l10n.billsNextDue(
              DateFormat.yMMMMd(
                l10n.localeName,
              ).format(widget.bill.nextAfter()),
            ),
            textAlign: TextAlign.center,
            style: muted,
          ),
          Semantics(
            identifier: SemanticsIds.billsPaySaveButton,
            child: FilledButton(
              onPressed: _save,
              child: Text(
                income ? l10n.billsSaveReceipt : l10n.billsSavePayment,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
