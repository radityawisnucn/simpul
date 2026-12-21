import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';

/// Asks before something that cannot be undone; true only on confirm.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  required String confirmId,
  required String cancelId,
}) async {
  final l10n = AppLocalizations.of(context);
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            Semantics(
              container: true,
              identifier: cancelId,
              child: TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
            ),
            Semantics(
              container: true,
              identifier: confirmId,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: Text(confirmLabel),
              ),
            ),
          ],
        ),
      ) ??
      false;
}
