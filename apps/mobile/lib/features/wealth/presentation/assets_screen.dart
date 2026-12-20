import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api_error.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../setup/domain/money.dart';
import '../domain/asset.dart';
import 'wealth_controller.dart';
import 'wealth_widgets.dart';

/// S55: every holding, grouped by class, with the unrealised gain.
class AssetsScreen extends ConsumerWidget {
  const AssetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = l10n.localeName;
    final shown = ref.watch(shownCurrencyProvider);
    final assets = ref.watch(assetsProvider);
    final summary = ref.watch(wealthSummaryProvider(shown));
    final s = summary.value;
    final values = s?.valueById ?? const <String, int>{};

    // What a row shows: the display currency when the summary is here, else
    // the asset's own currency, so the list stays usable without a rate.
    int valueOf(Asset a) => values[a.id] ?? a.valueMinor;
    String rowMoney(Asset a) => values.containsKey(a.id)
        ? formatMoney(values[a.id]!, shown, locale)
        : formatMoney(a.valueMinor, a.currency, locale);

    Widget retry(String id, VoidCallback onPressed) => Semantics(
      identifier: id,
      child: FilledButton(onPressed: onPressed, child: Text(l10n.moneyRetry)),
    );

    final list = assets.value;
    return SimpulPage(
      compact: true,
      title: l10n.wealthAssetsTitle,
      backId: SemanticsIds.wealthAssetsBackButton,
      onBack: () => context.canPop() ? context.pop() : context.go('/wealth'),
      trailing: Semantics(
        identifier: SemanticsIds.wealthAssetsAddButton,
        child: IconButton.filled(
          icon: const Icon(Icons.add),
          tooltip: l10n.wealthAddAsset,
          style: IconButton.styleFrom(
            fixedSize: const Size.square(44),
            backgroundColor: colors.surface,
            foregroundColor: colors.onSurface,
          ),
          onPressed: () => context.push('/wealth/assets/new'),
        ),
      ),
      children: list == null
          ? [
              if (assets.isLoading)
                const WealthLoading()
              else
                WealthNotice(
                  message: l10n.wealthAssetsFailed,
                  textId: SemanticsIds.wealthAssetsErrorText,
                  actions: [
                    retry(
                      SemanticsIds.wealthAssetsRetryButton,
                      () => ref.invalidate(assetsProvider),
                    ),
                  ],
                ),
            ]
          : list.isEmpty
          ? [
              Text(
                l10n.wealthInvestmentsEmpty,
                style: theme.textTheme.bodyLarge,
              ),
            ]
          : [
              if (s != null)
                WealthHero(
                  label: l10n.wealthValueNow,
                  value: formatMoney(s.investmentsMinor, s.currency, locale),
                  valueId: SemanticsIds.wealthAssetsValueText,
                  lines: [
                    if (s.pnlMinor != null)
                      WealthLine(
                        label: l10n.wealthUnrealised,
                        value: signedMoney(s.pnlMinor!, s.currency, locale),
                        id: SemanticsIds.wealthAssetsGainText,
                      ),
                  ],
                )
              else if (summary.isLoading)
                const WealthLoading()
              else
                WealthNotice(
                  message: problemCode(summary.error!) == 'FX_UNAVAILABLE'
                      ? l10n.wealthFxUnavailable
                      : l10n.wealthSummaryFailed,
                  textId: SemanticsIds.wealthErrorText,
                  actions: [
                    retry(
                      SemanticsIds.wealthRetryButton,
                      () => ref.invalidate(wealthSummaryProvider),
                    ),
                  ],
                ),
              for (final (klass, group) in groupAssets(list, valueOf)) ...[
                WealthSectionTitle(title: assetClassLabel(l10n, klass)),
                RowCard(
                  children: [
                    for (final a in group)
                      AssetRow(
                        asset: a,
                        value: rowMoney(a),
                        id: '${SemanticsIds.wealthAssetsRowItem}.${a.id}',
                        onTap: () =>
                            context.push('/wealth/assets/${a.id}/edit'),
                      ),
                  ],
                ),
              ],
              Padding(
                padding: const EdgeInsets.only(top: 24, bottom: 8),
                child: Text(
                  l10n.wealthFootnote,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              const BarClearance(),
            ],
    );
  }
}
