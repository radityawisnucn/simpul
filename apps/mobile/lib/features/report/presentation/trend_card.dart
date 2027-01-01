import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/design/loading.dart';
import '../../../core/design/row_card.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../domain/month_trend.dart';
import 'foreign_note.dart';

typedef Month = (int year, int month);

/// The six months ending at a month; reloads after a journal is recorded.
final monthTrendProvider = FutureProvider.autoDispose.family<MonthTrend, Month>(
  (ref, end) {
    final user = ref.watch(serverUserProvider);
    if (user != null) {
      ref.watch(serverMoneyProvider(user).select((m) => m.value));
    }
    return ref.watch(moneyRepositoryProvider).monthTrend(end.$1, end.$2);
  },
  retry: (_, _) => null,
);

const _barArea = 96;

/// In and out per month as paired bars; tapping a month selects it. It has
/// its own state, so a failure here leaves the month above it alone.
class TrendCard extends ConsumerWidget {
  const TrendCard({
    super.key,
    required this.end,
    required this.selected,
    required this.onSelect,
  });

  final Month end;
  final Month selected;
  final ValueChanged<Month> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final trend = ref.watch(monthTrendProvider(end));

    Widget legend(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );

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
                  l10n.reportTrendTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                children: [
                  legend(theme.colorScheme.primary, l10n.reportInflow),
                  legend(theme.colorScheme.outline, l10n.reportOutflow),
                ],
              ),
              const SizedBox(height: 12),
              if (trend.isLoading && !trend.hasValue)
                Loading(
                  key: ValueKey(end),
                  onRetry: () => ref.invalidate(monthTrendProvider(end)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 16,
                    children: [
                      for (final h in const [
                        64.0,
                        92.0,
                        48.0,
                        110.0,
                        76.0,
                        88.0,
                      ])
                        Expanded(child: Bone(height: h, radius: 6)),
                    ],
                  ),
                )
              else if (trend.hasError && !trend.hasValue) ...[
                Text(l10n.errorGeneric, textAlign: TextAlign.center),
                Semantics(
                  identifier: SemanticsIds.reportTrendRetryButton,
                  child: TextButton(
                    onPressed: () => ref.invalidate(monthTrendProvider(end)),
                    child: Text(l10n.moneyRetry),
                  ),
                ),
              ] else if (trend.value case final t?) ...[
                if (t.isEmpty)
                  Text(l10n.reportTrendEmpty)
                else
                  _Bars(trend: t, selected: selected, onSelect: onSelect),
                ForeignNote(approximated: t.approximated),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars({
    required this.trend,
    required this.selected,
    required this.onSelect,
  });

  final MonthTrend trend;
  final Month selected;
  final ValueChanged<Month> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final peak = trend.months.fold(
      1,
      (p, m) => max(p, max(m.inflowMinor, m.outflowMinor)),
    );
    // Whole pixels by integer math; a month with money never vanishes.
    int height(int minor) =>
        minor <= 0 ? 0 : (_barArea * minor ~/ peak).clamp(2, _barArea);
    Widget bar(int minor, Color color) => Container(
      width: 10,
      height: height(minor).toDouble(),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
      ),
    );

    return Row(
      children: [
        for (final m in trend.months)
          Expanded(
            child: Builder(
              builder: (context) {
                final on = selected == (m.year, m.month);
                final date = DateTime(m.year, m.month);
                final id =
                    '${SemanticsIds.reportTrendMonthItem}.'
                    '${m.year}-${m.month.toString().padLeft(2, '0')}';
                return Semantics(
                  identifier: id,
                  button: true,
                  selected: on,
                  excludeSemantics: true,
                  label: l10n.reportTrendBar(
                    DateFormat.yMMM(l10n.localeName).format(date),
                    formatMoney(m.inflowMinor, trend.currency, l10n.localeName),
                    formatMoney(
                      m.outflowMinor,
                      trend.currency,
                      l10n.localeName,
                    ),
                  ),
                  onTap: () => onSelect((m.year, m.month)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => onSelect((m.year, m.month)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: on ? theme.colorScheme.primaryContainer : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            height: _barArea.toDouble(),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                bar(m.inflowMinor, theme.colorScheme.primary),
                                const SizedBox(width: 2),
                                bar(m.outflowMinor, theme.colorScheme.outline),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat.MMM(l10n.localeName).format(date),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
