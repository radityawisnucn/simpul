import 'package:flutter/material.dart';

import '../semantics_ids.dart';
import 'motion.dart';
import 'row_card.dart';
import 'sheet.dart';

/// One choice: its [value] is also the identifier suffix.
class ChoiceOption {
  const ChoiceOption(this.value, this.label);
  final String value;
  final String label;
}

/// Pick one of [options]; the value, or null when dismissed. [selected] is
/// the current one.
Future<String?> chooseSheet(
  BuildContext context, {
  required String title,
  required List<ChoiceOption> options,
  required String? selected,
  required String idPrefix,
}) => showSimpulSheet<String>(context, answers: true, (context) {
  final text = Theme.of(context).textTheme;
  return SheetBody(
    header: SheetHeader(
      closeId: SemanticsIds.budgetChoiceCancelButton,
      onClose: () => Navigator.pop(context),
      middle: Text(title, style: text.titleMedium),
    ),
    children: [
      RowCard(
        children: [
          for (final o in options)
            Semantics(
              identifier: '$idPrefix.${o.value}',
              inMutuallyExclusiveGroup: true,
              checked: o.value == selected,
              child: PressScale(
                child: ListTile(
                  title: Text(o.label, style: text.bodyLarge),
                  trailing: o.value == selected
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () => Navigator.pop(context, o.value),
                ),
              ),
            ),
        ],
      ),
    ],
  );
});
