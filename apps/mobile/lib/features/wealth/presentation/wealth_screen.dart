import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/presentation/wallet_card.dart';
import '../../wallet/presentation/wallet_screen.dart' show pocketCount;
import '../domain/asset.dart';
import 'net_worth.dart';
import 'wealth_controller.dart';
import 'wealth_widgets.dart';

/// How many holdings the overview lists before "All".
const _previewAssets = 3;

/// S50: net worth, the Wallets and the biggest holdings.
class WealthScreen extends ConsumerWidget {
  const WealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final shown = ref.watch(shownCurrencyProvider);
    final summary = ref.watch(wealthSummaryProvider(shown));
    final assets = ref.watch(assetsProvider);
    final locale = l10n.localeName;
    final values = summary.value?.valueById ?? const <String, int>{};

    String valueOf(Asset a) => values.containsKey(a.id)
        ? formatMoney(values[a.id]!, shown, locale)
        : formatMoney(a.valueMinor, a.currency, locale);

    return SimpulPage(
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 8,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.navWealth,
                style: theme.textTheme.headlineMedium,
              ),
            ),
            const DisplayCurrencyToggle(
              idPrefix: SemanticsIds.wealthCurrencyItem,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _hero(context, ref, summary, shown, view.currency),
        WealthSectionTitle(
          title: l10n.wealthSectionWallets,
          linkLabel: l10n.wealthManage,
          linkId: SemanticsIds.wealthManageButton,
          onLink: () => context.go('/wallet'),
        ),
        if (view.wallets.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(l10n.walletsNone, style: theme.textTheme.bodyLarge),
          )
        else
          WalletStack(
            cards: [
              // The first Wallet lies in front, as on the Wallet tab.
              for (final w in view.wallets.reversed)
                (
                  id: '${SemanticsIds.wealthWalletItem}.${w.id}',
                  skin: institutionFor(w.institutionCode),
                  title: w.institutionName,
                  name: w.name,
                  balance: formatMoney(w.balanceMinor, w.currency, locale),
                  design: w.design,
                  color: w.color,
                  onTap: () => context.go('/wallet/${w.id}'),
                ),
            ],
          ),
        WealthSectionTitle(
          title: l10n.wealthSectionInvestments,
          linkLabel: assets.value?.isNotEmpty ?? false ? l10n.wealthAll : null,
          linkId: SemanticsIds.wealthAllButton,
          onLink: () => context.go('/wealth/assets'),
        ),
        ..._investments(context, ref, assets, valueOf, values),
        const BarClearance(),
      ],
    );
  }

  /// The hero card, or what stands in for it while loading or when it failed.
  Widget _hero(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<WealthSummary> summary,
    String shown,
    String base,
  ) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final s = summary.value;
    if (s == null) {
      if (summary.isLoading) return const WealthLoading();
      return SimpulCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SummaryProblem(
            error: summary.error!,
            textId: SemanticsIds.wealthErrorText,
            retryId: SemanticsIds.wealthRetryButton,
            baseId: SemanticsIds.wealthBaseButton,
          ),
        ),
      );
    }
    String money(int minor) => formatMoney(minor, s.currency, locale);
    final fx = s.fx;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WealthHero(
          label: l10n.wealthNet,
          value: money(s.netMinor),
          valueId: SemanticsIds.wealthNetText,
          lines: [
            WealthLine(
              label: l10n.wealthRowWallets,
              value: money(s.accountsMinor),
              id: SemanticsIds.wealthWalletsText,
            ),
            WealthLine(
              label: l10n.wealthRowInvestments,
              value: money(s.investmentsMinor),
              id: SemanticsIds.wealthInvestmentsText,
            ),
            WealthLine(
              label: l10n.wealthRowDebts,
              value: money(s.debtsMinor),
              id: SemanticsIds.wealthDebtsText,
            ),
            if (fx != null)
              WealthLine(
                label: l10n.wealthRowRate(
                  DateFormat.MMMd(locale).format(fx.rateDate),
                ),
                value: rateText(fx.rate, locale),
                id: SemanticsIds.wealthRateText,
              ),
          ],
        ),
        if (fx != null && fx.stale)
          StaleRateNote(
            text: l10n.wealthRateStale(
              DateFormat.MMMd(locale).format(fx.rateDate),
            ),
            id: SemanticsIds.wealthRateStaleText,
          ),
      ],
    );
  }

  List<Widget> _investments(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<Asset>> assets,
    String Function(Asset) valueOf,
    Map<String, int> values,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final list = assets.value;
    if (list == null) {
      if (assets.isLoading) return const [WealthLoading()];
      return [
        WealthNotice(
          message: l10n.wealthAssetsFailed,
          textId: SemanticsIds.wealthInvestmentsErrorText,
          actions: [
            Semantics(
              identifier: SemanticsIds.wealthInvestmentsRetryButton,
              child: FilledButton(
                onPressed: () => ref.invalidate(assetsProvider),
                child: Text(l10n.moneyRetry),
              ),
            ),
          ],
        ),
      ];
    }
    if (list.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            l10n.wealthInvestmentsEmpty,
            style: theme.textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          identifier: SemanticsIds.wealthEmptyAddButton,
          child: FilledButton(
            onPressed: () => context.push('/wealth/assets/new'),
            child: Text(l10n.wealthAddAsset),
          ),
        ),
      ];
    }
    // Biggest first by what the screen shows; a debt is not an investment.
    final top =
        [
          for (final a in list)
            if (a.klass != AssetClass.debt) a,
        ]..sort(
          (a, b) => (values[b.id] ?? b.valueMinor).compareTo(
            values[a.id] ?? a.valueMinor,
          ),
        );
    return [
      RowCard(
        children: [
          for (final a in top.take(_previewAssets))
            AssetRow(
              asset: a,
              value: valueOf(a),
              id: '${SemanticsIds.wealthAssetItem}.${a.id}',
              onTap: () => context.push('/wealth/assets/${a.id}/edit'),
            ),
        ],
      ),
    ];
  }
}

/// IDR | USD, as a track with the chosen one raised.
