import 'package:flutter/material.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';

/// FR-ONB-16: what a demo is, before it starts. True on Continue.
Future<bool> showDemoNoticeSheet(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final theme = Theme.of(context);
  final go = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.welcomeTryDemo,
                style: theme.textTheme.titleLarge,
              ),
            ),
            for (final line in [
              l10n.demoSheetStored,
              l10n.demoSheetDeleted,
              l10n.demoSheetPermanent,
            ])
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  const Icon(Icons.circle, size: 6),
                  Expanded(child: Text(line, style: theme.textTheme.bodyLarge)),
                ],
              ),
            Semantics(
              identifier: SemanticsIds.welcomeDemoContinueButton,
              child: FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.demoSheetStart),
              ),
            ),
            Semantics(
              identifier: SemanticsIds.welcomeDemoCancelButton,
              child: TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  return go ?? false;
}
