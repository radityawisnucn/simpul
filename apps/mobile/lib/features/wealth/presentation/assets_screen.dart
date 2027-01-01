import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../auth/presentation/session_controller.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../setup/domain/money.dart';
import '../domain/asset.dart';
import 'net_worth.dart';
import 'wealth_controller.dart';
import 'wealth_widgets.dart';

/// S55: every holding, grouped by class, with the unrealised gain.
class AssetsScreen extends ConsumerStatefulWidget {
  const AssetsScreen({super.key});

  @override
  ConsumerState<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends ConsumerState<AssetsScreen> with KeepsSummary {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = l10n.localeName;
    final assets = ref.watch(assetsProvider(ref.watch(sessionUserProvider)));
    final summary = watchSummary();
    final s = summary.value;
    final values = s?.valueById ?? const <String, int>{};

    // What a row shows: the display currency when the summary is here, else
    // the asset's own currency, so the list stays usable without a rate.
    int valueOf(Asset a) => values[a.id] ?? a.valueMinor;
    String rowMoney(Asset a) => values.containsKey(a.id)
        ? formatMoney(values[a.id]!, s!.currency, locale)
        : formatMoney(a.valueMinor, a.currency, locale);

    Widget retry(String id, VoidCallback onPressed) => Semantics(
      identifier: id,
      child: FilledButton(onPressed: onPressed, child: Text(l10n.moneyRetry)),
    );

    final list = assets.value;
    return SimpulPage(
      title: l10n.wealthAssetsTitle,
      backId: SemanticsIds.wealthAssetsBackButton,
      onBack: () => context.canPop() ? context.pop() : context.go('/wallet'),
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
          onPressed: () => context.push('/wallet/assets/new'),
        ),
      ),
      children: list == null
          ? [
              if (assets.isLoading)
                WealthLoading(
                  onRetry: () => ref.invalidate(
                    assetsProvider(ref.read(sessionUserProvider)),
                  ),
                )
              else
                WealthNotice(
                  message: l10n.wealthAssetsFailed,
                  textId: SemanticsIds.wealthAssetsErrorText,
                  actions: [
                    retry(
                      SemanticsIds.wealthAssetsRetryButton,
                      () => ref.invalidate(
                        assetsProvider(ref.read(sessionUserProvider)),
                      ),
                    ),
                  ],
                ),
            ]
          : [
              const Align(
                alignment: AlignmentDirectional.centerEnd,
                child: DisplayCurrencyToggle(
                  idPrefix: SemanticsIds.wealthCurrencyItem,
                ),
              ),
              const SizedBox(height: 12),
              if (s != null) ...[
                WealthHero(
                  label: l10n.wealthNet,
                  value: formatMoney(s.netMinor, s.currency, locale),
                  valueId: SemanticsIds.wealthNetText,
                  lines: [
                    WealthLine(
                      label: l10n.wealthRowWallets,
                      value: formatMoney(s.accountsMinor, s.currency, locale),
                      id: SemanticsIds.wealthWalletsText,
                    ),
                    WealthLine(
                      label: l10n.wealthRowInvestments,
                      value: formatMoney(
                        s.investmentsMinor,
                        s.currency,
                        locale,
                      ),
                      id: SemanticsIds.wealthInvestmentsText,
                    ),
                    if (s.pnlMinor != null)
                      WealthLine(
                        label: l10n.wealthUnrealised,
                        value: signedMoney(s.pnlMinor!, s.currency, locale),
                        id: SemanticsIds.wealthAssetsGainText,
                      ),
                    WealthLine(
                      label: l10n.wealthRowDebts,
                      value: formatMoney(s.debtsMinor, s.currency, locale),
                      id: SemanticsIds.wealthDebtsText,
                    ),
                    if (s.fx case final fx?)
                      WealthLine(
                        label: l10n.wealthRowRate(
                          DateFormat.MMMd(locale).format(fx.rateDate),
                        ),
                        value: rateText(fx.rate, locale),
                        id: SemanticsIds.wealthRateText,
                      )
                    else
                      // Its room, so the list below stays where it is when
                      // the other currency has one.
                      const Visibility(
                        visible: false,
                        maintainSize: true,
                        maintainAnimation: true,
                        maintainState: true,
                        child: WealthLine(label: ' ', value: ' ', id: ''),
                      ),
                  ],
                ),
                if (s.fx case final fx? when fx.stale)
                  StaleRateNote(
                    text: l10n.wealthRateStale(
                      DateFormat.MMMd(locale).format(fx.rateDate),
                    ),
                    id: SemanticsIds.wealthRateStaleText,
                  ),
              ] else if (summary.isLoading)
                WealthLoading(
                  rows: 0,
                  onRetry: () => ref.invalidate(wealthSummaryProvider),
                )
              else
                SimpulCard(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SummaryProblem(
                      error: summary.error!,
                      textId: SemanticsIds.wealthErrorText,
                      retryId: SemanticsIds.wealthRetryButton,
                      baseId: SemanticsIds.wealthBaseButton,
                    ),
                  ),
                ),
              if (list.isEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.wealthInvestmentsEmpty,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 12),
                Semantics(
                  identifier: SemanticsIds.wealthEmptyAddButton,
                  child: FilledButton(
                    onPressed: () => context.push('/wallet/assets/new'),
                    child: Text(l10n.wealthAddAsset),
                  ),
                ),
              ],
              for (final (klass, group) in groupAssets(list, valueOf)) ...[
                WealthSectionTitle(title: assetClassLabel(l10n, klass)),
                RowCard(
                  children: [
                    for (final a in group)
                      AssetRow(
                        // The other currency can change the order.
                        key: ValueKey(a.id),
                        asset: a,
                        value: rowMoney(a),
                        id: '${SemanticsIds.wealthAssetsRowItem}.${a.id}',
                        onTap: () => context.push('/wallet/assets/${a.id}'),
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
            ],
    );
  }
}
