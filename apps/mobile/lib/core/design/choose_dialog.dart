import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../semantics_ids.dart';
import 'choice_row.dart';

/// One choice: its [value] is also the identifier suffix.
class ChoiceOption {
  const ChoiceOption(this.value, this.label);
  final String value;
  final String label;
}

/// Pick one of [options]; the value, or null when dismissed. [selected] is
/// the current one.
Future<String?> chooseDialog(
  BuildContext context, {
  required String title,
  String? hint,
  required List<ChoiceOption> options,
  required String? selected,
  required String idPrefix,
}) => showDialog<String>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(title),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        ?(hint == null ? null : Text(hint)),
        ChoiceRow<String?>(
          options: [for (final o in options) (o.value, o.value, o.label)],
          selected: selected,
          onSelected: (v) => Navigator.pop(context, v),
          idPrefix: idPrefix,
        ),
      ],
    ),
    actions: [
      Semantics(
        container: true,
        identifier: SemanticsIds.budgetChoiceCancelButton,
        child: TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppLocalizations.of(context).cancel),
        ),
      ),
    ],
  ),
);
