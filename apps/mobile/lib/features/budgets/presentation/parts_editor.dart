import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/money.dart';
import '../../setup/domain/setup_draft.dart' show maxNameLength;
import '../../setup/presentation/amount_field.dart';
import '../domain/goal_parts.dart';

/// One row while it is typed.
class PartDraft {
  PartDraft([String name = '', String amount = '', this.paid = false])
    : name = TextEditingController(text: name),
      amount = TextEditingController(text: amount);

  /// An amount of 0 is one still to be filled in.
  factory PartDraft.of(GoalPart p, String currency, String locale) => PartDraft(
    p.name,
    p.amountMinor == 0 ? '' : amountText(p.amountMinor, currency, locale),
    p.paid,
  );

  final TextEditingController name;
  final TextEditingController amount;

  /// Kept as it was: it is changed in the list, not here.
  final bool paid;

  void dispose() {
    name.dispose();
    amount.dispose();
  }
}

/// What the rows say, without the empty ones. A row with only a name has the
/// amount 0, one with an amount that cannot be read too.
List<GoalPart> partsOf(List<PartDraft> rows, String currency) => [
  for (final r in rows)
    if (r.name.text.trim().isNotEmpty || r.amount.text.trim().isNotEmpty)
      (
        name: r.name.text.trim(),
        amountMinor: parseMoney(r.amount.text, currency) ?? 0,
        paid: r.paid,
      ),
];

/// Rows of a name and an amount, and a button for one more.
class PartsEditor extends StatelessWidget {
  const PartsEditor({
    super.key,
    required this.rows,
    required this.currency,
    required this.onChanged,
  });

  /// Changed in place; [onChanged] follows every change.
  final List<PartDraft> rows;
  final String currency;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.15;
    const padding = EdgeInsets.symmetric(horizontal: 12, vertical: 14);

    Widget name(int i, PartDraft r) => Semantics(
      identifier: '${SemanticsIds.goalPartNameInput}.$i',
      child: TextField(
        controller: r.name,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.next,
        inputFormatters: [LengthLimitingTextInputFormatter(maxNameLength)],
        onChanged: (_) => onChanged(),
        decoration: InputDecoration(
          hintText: l10n.goalPartName,
          contentPadding: padding,
        ),
      ),
    );
    // No currency sign: the target above has it, and here the room is short.
    Widget amount(int i, PartDraft r) => Semantics(
      identifier: '${SemanticsIds.goalPartAmountInput}.$i',
      child: TextField(
        controller: r.amount,
        textAlign: TextAlign.end,
        keyboardType: TextInputType.numberWithOptions(
          decimal: currency == 'USD',
        ),
        inputFormatters: [moneyDigits(currency, l10n.localeName)],
        onChanged: (_) => onChanged(),
        decoration: const InputDecoration(
          hintText: '0',
          contentPadding: padding,
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final (i, r) in rows.indexed)
          Row(
            key: ObjectKey(r),
            children: [
              Expanded(
                // Side by side a large amount would be cut off.
                child: large
                    ? Column(spacing: 4, children: [name(i, r), amount(i, r)])
                    : Row(
                        spacing: 6,
                        children: [
                          Expanded(flex: 11, child: name(i, r)),
                          Expanded(flex: 10, child: amount(i, r)),
                        ],
                      ),
              ),
              Semantics(
                identifier: '${SemanticsIds.goalPartRemoveButton}.$i',
                child: IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  color: colors.onSurfaceVariant,
                  tooltip: l10n.goalPartRemove,
                  onPressed: () {
                    rows.removeAt(i);
                    onChanged();
                    // Its fields are still on screen in this frame.
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => r.dispose(),
                    );
                  },
                ),
              ),
            ],
          ),
        if (rows.length < maxGoalParts)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Semantics(
              identifier: SemanticsIds.goalPartAddButton,
              child: TextButton.icon(
                icon: const Icon(Icons.add, size: 20),
                label: Text(l10n.goalPartAdd),
                onPressed: () {
                  rows.add(PartDraft());
                  onChanged();
                },
              ),
            ),
          ),
      ],
    );
  }
}
