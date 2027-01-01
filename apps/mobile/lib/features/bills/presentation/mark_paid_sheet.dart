import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/design/keep_height.dart';
import '../../../core/design/range_calendar.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/amount_field.dart';
import '../domain/bill.dart';
import 'bill_mark.dart';

/// What was paid and when; [update] makes it the bill's amount from now on.
typedef Paid = ({int amountMinor, DateTime on, bool update});

/// S58: confirm the amount and the date; null when the sheet is dismissed.
Future<Paid?> showMarkPaidSheet(
  BuildContext context,
  Bill bill,
  String currency,
  DateTime today,
) => showModalBottomSheet<Paid>(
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
  var _update = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final minor = parseMoney(_amount.text, widget.currency);
    if (minor == null || minor <= 0) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop((
      amountMinor: minor,
      on: _date,
      // Switched on, then typed back to the bill's own: nothing to change.
      update: _update && minor != widget.bill.amountMinor,
    ));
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

    return KeepHeightScroll(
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
              exactMoney(shown, widget.currency, l10n.localeName),
              style: theme.textTheme.headlineLarge,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              BillMark(
                name: widget.bill.name,
                color: theme.colorScheme.outline,
                size: 24,
              ),
              Flexible(child: Text(widget.bill.name, style: muted)),
            ],
          ),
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
          if (shown > 0 && shown != widget.bill.amountMinor)
            Semantics(
              identifier: SemanticsIds.billsPayUpdateSwitch,
              child: SwitchListTile(
                tileColor: theme.colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: Text(l10n.billsUpdateAmount),
                subtitle: Text(
                  l10n.billsUpdateFrom(
                    exactMoney(
                      widget.bill.amountMinor,
                      widget.currency,
                      l10n.localeName,
                    ),
                    exactMoney(shown, widget.currency, l10n.localeName),
                  ),
                  style: muted,
                ),
                value: _update,
                onChanged: (on) => setState(() => _update = on),
              ),
            ),
          DayRow(
            id: SemanticsIds.billsPayDateButton,
            dayPrefix: SemanticsIds.billsPayDayItem,
            label: l10n.billsDate,
            day: _date,
            first: DateTime(
              widget.today.year - 1,
              widget.today.month,
              widget.today.day,
            ),
            last: widget.today,
            onPick: (day) => setState(() => _date = day),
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
