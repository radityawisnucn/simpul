import 'package:flutter/material.dart';

import '../../../core/design/choice_row.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';

/// Pick one of [options] (value, identifier suffix, label); the value, or
/// null when dismissed. [selected] is the current one.
Future<String?> chooseDialog(
  BuildContext context, {
  required String title,
  String? hint,
  required List<(String, String, String)> options,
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
          options: options,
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
