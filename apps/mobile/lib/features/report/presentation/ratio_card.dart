import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:simpul_api/simpul_api.dart' show EnvelopeKind;

import '../../../core/design/loading.dart';
import '../../../core/design/row_card.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../domain/ratio_report.dart';
import 'foreign_note.dart';

/// The income period's spending and saving by Budget kind; reloads after a journal.
final ratioReportProvider = FutureProvider.autoDispose<RatioReport>((ref) {
  final user = ref.watch(serverUserProvider);
  if (user != null) {
    ref.watch(serverMoneyProvider(user).select((m) => m.value));
  }
  return ref.watch(moneyRepositoryProvider).ratioReport();
}, retry: (_, _) => null);

/// Tenths of a percent in whole math: 667 is "66,7%", 300 is "30%".
String _percent(int tenths, String locale) {
  final sep = NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;
  final whole = '${tenths ~/ 10}';
  return tenths % 10 == 0 ? '$whole%' : '$whole$sep${tenths % 10}%';
}

/// Needs, Wants and Savings against the user's target ratio (BR-39). It has
/// its own state, so a failure here leaves the month above it alone.
class RatioCard extends ConsumerWidget {
  const RatioCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ratio = ref.watch(ratioReportProvider);

    Widget body(RatioReport r) {
      if (r.spentMinor == 0 && r.unassignedMinor == 0) {
        return Column(
          children: [
            Text(l10n.reportRatioEmpty),
            ForeignNote(
              excluded: r.foreignExcluded,
              count: r.excludedCount,
              approximated: r.approximated,
            ),
          ],
        );
      }
      return Column(
        children: [
          for (final k in r.kinds) _KindRow(kind: k, currency: r.currency),
          if (r.unassignedMinor > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      l10n.reportRatioUnassigned,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Semantics(
                    identifier: SemanticsIds.reportRatioUnassignedText,
                    child: Text(
                      formatMoney(
                        r.unassignedMinor,
                        r.currency,
                        l10n.localeName,
                      ),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ForeignNote(
            excluded: r.foreignExcluded,
            count: r.excludedCount,
            approximated: r.approximated,
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: SimpulCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.reportRatioTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text(
                l10n.reportRatioPeriod,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              if (ratio.isLoading && !ratio.hasValue)
                Loading(
                  onRetry: () => ref.invalidate(ratioReportProvider),
                  child: const Column(
                    spacing: 16,
                    children: [Bone(), Bone(), Bone()],
                  ),
                )
              else if (ratio.hasError && !ratio.hasValue) ...[
                Text(l10n.errorGeneric, textAlign: TextAlign.center),
                Semantics(
                  identifier: SemanticsIds.reportRatioRetryButton,
                  child: TextButton(
                    onPressed: () => ref.invalidate(ratioReportProvider),
                    child: Text(l10n.moneyRetry),
                  ),
                ),
              ] else if (ratio.value case final r?)
                body(r),
            ],
          ),
        ),
      ),
    );
  }
}

class _KindRow extends StatelessWidget {
  const _KindRow({required this.kind, required this.currency});

  final RatioKind kind;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (label, id) = switch (kind.kind) {
      EnvelopeKind.NEEDS => (
        l10n.reportRatioNeeds,
        SemanticsIds.reportRatioNeedsText,
      ),
      EnvelopeKind.WANTS => (
        l10n.reportRatioWants,
        SemanticsIds.reportRatioWantsText,
      ),
      _ => (l10n.reportRatioSavings, SemanticsIds.reportRatioSavingsText),
    };
    final amount = formatMoney(kind.spentMinor, currency, l10n.localeName);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: theme.textTheme.bodyLarge),
                    Text(
                      kind.kind == EnvelopeKind.SAVINGS
                          ? l10n.reportRatioSetAside(amount)
                          : amount,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: Semantics(
                  identifier: id,
                  child: Text(
                    l10n.reportRatioShare(
                      _percent(kind.shareTenths, l10n.localeName),
                      kind.targetPercent,
                    ),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // The bar and its target tick repeat the text above.
          ExcludeSemantics(
            child: SizedBox(
              height: 12,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: SizedBox(
                      height: 8,
                      child: Stack(
                        children: [
                          ColoredBox(
                            color: theme.colorScheme.primaryContainer,
                            child: const SizedBox.expand(),
                          ),
                          FractionallySizedBox(
                            widthFactor: (kind.shareTenths / 1000).clamp(0, 1),
                            child: ColoredBox(
                              color: theme.colorScheme.primary,
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment(kind.targetPercent / 50 - 1, 0),
                    child: SizedBox(
                      width: 2,
                      height: 12,
                      child: ColoredBox(color: theme.colorScheme.onSurface),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
