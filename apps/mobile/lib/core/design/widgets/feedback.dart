import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../semantics_ids.dart';
import '../simpul_theme.dart';
import '../tokens.g.dart';

/// After a save: 5 s "Batalkan" that posts a reversal (D-57).
void showUndoSnackBar(
  BuildContext context, {
  required String message,
  required VoidCallback onUndo,
}) {
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        content: Text(message),
        action: SnackBarAction(label: l10n.undoAction, onPressed: onUndo),
      ),
    );
}

/// Loading placeholder rows; no shimmer sweep (MOTION 1).
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.rows = 4});

  final int rows;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<SimpulColors>()!.tokens;
    Widget bar(double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: t.surfaceContainer,
        borderRadius: BorderRadius.circular(SimpulRadius.xs),
      ),
    );
    return Semantics(
      label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
      excludeSemantics: true,
      child: Column(
        children: [
          for (var i = 0; i < rows; i++)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SimpulSpace.s20,
                vertical: SimpulSpace.s12,
              ),
              child: Row(
                children: [
                  bar(40, 40),
                  const SizedBox(width: SimpulSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        bar(140, 14),
                        const SizedBox(height: SimpulSpace.s8),
                        bar(96, 12),
                      ],
                    ),
                  ),
                  bar(72, 14),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// What failed, the request id for support, and a retry (R-27, spec 12.3).
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    required this.requestId,
    required this.onRetry,
  });

  final String message;
  final String requestId;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).extension<SimpulColors>()!.tokens;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(SimpulSpace.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: SimpulType.headline.copyWith(color: t.textPrimary),
          ),
          const SizedBox(height: SimpulSpace.s4),
          SelectableText(
            l10n.errorRequestId(requestId),
            style: SimpulType.footnote.copyWith(color: t.textSecondary),
          ),
          const SizedBox(height: SimpulSpace.s16),
          Semantics(
            identifier: SemanticsIds.errorRetryButton,
            child: OutlinedButton(
              onPressed: onRetry,
              child: Text(l10n.errorRetry),
            ),
          ),
        ],
      ),
    );
  }
}

/// Calm offline notice; cached data stays readable (spec 12.2 states).
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<SimpulColors>()!.tokens;
    return Container(
      width: double.infinity,
      color: t.primaryContainer,
      padding: const EdgeInsets.symmetric(
        horizontal: SimpulSpace.s20,
        vertical: SimpulSpace.s12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.cloud_off_outlined, color: t.onPrimaryContainer, size: 20),
          const SizedBox(width: SimpulSpace.s8),
          Expanded(
            child: Text(
              AppLocalizations.of(context).offlineBanner,
              style: SimpulType.footnote.copyWith(color: t.onPrimaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Kurs per 2 Des": net worth is an estimate on an older rate (FR-FX-03).
class StaleRateCaption extends StatelessWidget {
  const StaleRateCaption({super.key, required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<SimpulColors>()!.tokens;
    final locale = Localizations.localeOf(context).languageCode;
    return Text(
      AppLocalizations.of(
        context,
      ).staleRate(DateFormat('d MMM', locale).format(date)),
      style: SimpulType.footnote.copyWith(color: t.textSecondary),
    );
  }
}
