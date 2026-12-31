import 'package:flutter/material.dart';

import '../../../core/design/choice_row.dart';
import '../../../core/design/icon_pill.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../record/presentation/categories.dart';
import '../domain/bill_guess.dart';

/// Under the name of a new bill: what it was taken for, and services it could
/// be the start of (ADR-0073).
class BillSuggestions extends StatelessWidget {
  const BillSuggestions({
    super.key,
    required this.name,
    required this.suggestId,
    required this.detectedId,
    required this.onPick,
  });

  final String name;

  /// Items are `<suggestId>.<words of the name>`.
  final String suggestId;
  final String detectedId;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final guess = guessBill(name);
    final like = name.trim().isEmpty ? popularBills : billsLike(name);
    if (guess == null && like.isEmpty) {
      return const SizedBox(width: double.infinity);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (guess != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Semantics(
                identifier: detectedId,
                liveRegion: true,
                child: Text(
                  textAlign: TextAlign.center,
                  l10n.billsDetected(
                    {
                      categoryName(l10n, wholeOf(guess.category)),
                      categoryName(l10n, guess.category),
                    }.join(' · '),
                  ),
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
          if (like.isNotEmpty)
            PillWrap(
              children: [
                for (final n in like)
                  DashedPill(
                    id: '$suggestId.${billWords(n).replaceAll(' ', '_')}',
                    label: n,
                    onPressed: () => onPick(n),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
