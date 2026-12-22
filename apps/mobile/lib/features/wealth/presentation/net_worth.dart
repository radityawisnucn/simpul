import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_error.dart';
import '../../../core/design/row_card.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../fx/presentation/rate_caption.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../domain/asset.dart';
import 'wealth_controller.dart';

/// The Wallets' total in the currency picked on the toggle, as the server
/// converted it (`/wealth/summary`, BR-32). Null on the base currency, on
/// sample data, and until the summary arrives or when it failed: the screens
/// keep the base figure meanwhile.
final convertedTotalProvider = Provider<WealthSummary?>((ref) {
  if (ref.watch(serverUserProvider) == null) return null;
  final shown = ref.watch(shownCurrencyProvider);
  if (shown == ref.watch(moneyViewProvider.select((v) => v.currency))) {
    return null;
  }
  return ref.watch(wealthSummaryProvider(shown)).value;
});

/// IDR or USD for every figure that follows the toggle. Hidden outside server
/// mode: a demo calls no server (D-75). [idPrefix] keeps ids apart per screen.
class DisplayCurrencyToggle extends ConsumerWidget {
  const DisplayCurrencyToggle({super.key, required this.idPrefix});

  final String idPrefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(serverUserProvider) == null) return const SizedBox.shrink();
    final shown = ref.watch(shownCurrencyProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final code in const ['IDR', 'USD'])
              Semantics(
                identifier: '$idPrefix.${code.toLowerCase()}',
                button: true,
                selected: code == shown,
                child: Material(
                  color: code == shown ? colors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () =>
                        ref.read(displayCurrencyProvider.notifier).pick(code),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 56,
                        minHeight: 40,
                      ),
                      child: Center(
                        child: Text(
                          code,
                          style: theme.textTheme.labelLarge!.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The message a failed summary deserves, with the way out: retry, or back to
/// the base currency when only the rate is missing (503 `FX_UNAVAILABLE`).
class SummaryProblem extends ConsumerWidget {
  const SummaryProblem({
    super.key,
    required this.error,
    required this.textId,
    required this.retryId,
    required this.baseId,
  });

  final Object error;
  final String textId;
  final String retryId;
  final String baseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unavailable = problemCode(error) == 'FX_UNAVAILABLE';
    final base = ref.watch(moneyViewProvider.select((v) => v.currency));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Semantics(
          identifier: textId,
          liveRegion: true,
          child: Text(
            unavailable ? l10n.wealthFxUnavailable : l10n.wealthSummaryFailed,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            Semantics(
              identifier: retryId,
              container: true,
              child: FilledButton(
                onPressed: () => ref.invalidate(wealthSummaryProvider),
                child: Text(l10n.moneyRetry),
              ),
            ),
            if (unavailable && ref.watch(shownCurrencyProvider) != base)
              Semantics(
                identifier: baseId,
                container: true,
                child: OutlinedButton(
                  onPressed: () =>
                      ref.read(displayCurrencyProvider.notifier).pick(null),
                  child: Text(l10n.wealthShowCurrency(base)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Home: net worth in the shown currency, the rate behind it and the toggle.
/// Server users only.
class NetWorthCard extends ConsumerWidget {
  const NetWorthCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(serverUserProvider) == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final summary = ref.watch(
      wealthSummaryProvider(ref.watch(shownCurrencyProvider)),
    );
    final s = summary.value;

    return SimpulCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 8,
              spacing: 8,
              children: [
                Text(l10n.wealthNet, style: theme.textTheme.titleMedium),
                const DisplayCurrencyToggle(
                  idPrefix: SemanticsIds.homeCurrencyItem,
                ),
              ],
            ),
            if (s != null) ...[
              Semantics(
                identifier: SemanticsIds.homeNetWorthText,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatMoney(s.netMinor, s.currency, l10n.localeName),
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
              ),
              if (s.fx case final fx?)
                RateCaption(
                  fx: fx,
                  rateId: SemanticsIds.homeNetWorthRateText,
                  staleId: SemanticsIds.homeNetWorthRateStaleText,
                  style: muted,
                  align: TextAlign.start,
                ),
            ] else if (summary.isLoading)
              Center(
                child: Semantics(
                  label: l10n.wealthLoading,
                  child: const CircularProgressIndicator(),
                ),
              )
            else
              SummaryProblem(
                error: summary.error!,
                textId: SemanticsIds.homeNetWorthErrorText,
                retryId: SemanticsIds.homeNetWorthRetryButton,
                baseId: SemanticsIds.homeNetWorthBaseButton,
              ),
          ],
        ),
      ),
    );
  }
}
