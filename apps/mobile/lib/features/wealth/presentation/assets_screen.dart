import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view_provider.dart';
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
    final currency = ref.watch(moneyViewProvider.select((v) => v.currency));
    final assets = ref.watch(assetsProvider);
    final summary = ref.watch(wealthSummaryProvider);
    final locale = l10n.localeName;
    String money(int minor) => formatMoney(minor, currency, locale);
    final colors = theme.colorScheme;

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
      children: assets.isEmpty
          ? [
              Text(
                l10n.wealthInvestmentsEmpty,
                style: theme.textTheme.bodyLarge,
              ),
            ]
          : [
              WealthHero(
                label: l10n.wealthValueNow,
                value: money(summary.investmentsMinor),
                valueId: SemanticsIds.wealthAssetsValueText,
                lines: [
                  WealthLine(
                    label: l10n.wealthUnrealised,
                    value: signedMoney(summary.gainMinor, currency, locale),
                    id: SemanticsIds.wealthAssetsGainText,
                  ),
                ],
              ),
              for (final (klass, group) in groupAssets(assets)) ...[
                WealthSectionTitle(title: assetClassLabel(l10n, klass)),
                RowCard(
                  children: [
                    for (final a in group)
                      AssetRow(
                        asset: a,
                        value: money(a.valueMinor),
                        id: '${SemanticsIds.wealthAssetsRowItem}.${a.id}',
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
