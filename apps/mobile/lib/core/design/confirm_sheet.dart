import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import 'motion.dart';
import 'sheet.dart';

/// Asks before something that cannot be undone; true only on confirm.
/// [subject] is the thing itself, in small, and [title] names it (ADR-0082).
Future<bool> confirmSheet(
  BuildContext context, {
  required Widget subject,
  required String title,
  required String body,
  required String confirmLabel,
  required String confirmId,
  required String cancelId,
}) async =>
    await showSimpulSheet<bool>(context, answers: true, (context) {
      final theme = Theme.of(context);
      final colors = theme.colorScheme;
      Widget button(String id, String label, Color fill, Color ink, bool yes) =>
          Semantics(
            container: true,
            identifier: id,
            child: PressScale(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: fill,
                  foregroundColor: ink,
                ),
                onPressed: () => Navigator.pop(context, yes),
                child: Text(label, textAlign: TextAlign.center),
              ),
            ),
          );
      return SheetBody(
        header: const SizedBox(width: double.infinity, height: 8),
        foot: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            button(confirmId, confirmLabel, colors.error, colors.onError, true),
            button(
              cancelId,
              AppLocalizations.of(context).cancel,
              colors.surface,
              colors.onSurface,
              false,
            ),
          ],
        ),
        children: [
          ExcludeSemantics(child: Center(child: subject)),
          const SizedBox(height: 20),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      );
    }) ??
    false;

/// The [subject] of something that is no card: its icon on a tile.
class SubjectIcon extends StatelessWidget {
  const SubjectIcon(this.icon, {super.key});

  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Icon(icon, size: 34, color: colors.onPrimary),
    );
  }
}
