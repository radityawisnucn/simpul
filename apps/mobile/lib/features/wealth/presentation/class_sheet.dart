import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../activity/presentation/spending_chart.dart' show RingCard;
import '../../auth/presentation/session_controller.dart';
import '../../fx/domain/fx_math.dart';
import '../../money_view/money_view_provider.dart';
import '../../report/domain/category_report.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/wallet_card.dart';
import '../domain/asset.dart';
import '../domain/decimal.dart';
import 'wealth_controller.dart';
import 'wealth_widgets.dart';

/// One group of Wallet: each part's share as a ring, then its rows (ADR-0039).
/// [klass] null is the money in Wallets.
class ClassSheet extends ConsumerWidget {
  const ClassSheet({super.key, required this.klass});

  final AssetClass? klass;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final kind = klass;
    void close() => context.canPop() ? context.pop() : context.go('/wallet');

    return SimpulPage(
      title: kind == null ? l10n.walletGroupMoney : assetClassLabel(l10n, kind),
      backId: SemanticsIds.classBackButton,
      onBack: close,
      children: kind == null
          ? _wallets(context, ref, l10n, locale)
          : _assets(context, ref, l10n, locale, kind),
    );
  }

  List<Widget> _wallets(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    String locale,
  ) {
    final view = ref.watch(moneyViewProvider);
    // The base currency: every rate the Wallets need is on the view.
    final rate = view.fx?.rate;
    int? worth(int minor, String currency) => currency == view.currency
        ? minor
        : rate == null
        ? null
        : convertMinor(minor, from: currency, to: view.currency, rate: rate);
    final wallets = [...view.wallets]
      ..sort(
        (a, b) => (worth(b.balanceMinor, b.currency) ?? 0).compareTo(
          worth(a.balanceMinor, a.currency) ?? 0,
        ),
      );
    return [
      RingCard(
        title: l10n.walletsTotal,
        slices: slicesOf([
          for (final w in wallets)
            (
              label: '${w.institutionName} · ${w.name}',
              minor: worth(w.balanceMinor, w.currency) ?? 0,
            ),
        ]),
        currency: view.currency,
        sliceId: SemanticsIds.classSliceItem,
        empty: l10n.walletsNone,
      ),
      const SizedBox(height: 12),
      RowCard(
        children: [
          for (final w in wallets)
            Semantics(
              identifier: '${SemanticsIds.classRowItem}.${w.id}',
              button: true,
              child: InkWell(
                onTap: () => context.push('/wallet/${w.id}'),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    spacing: 12,
                    children: [
                      WalletSwatch(
                        institutionFor(w.institutionCode),
                        design: w.design,
                        color: w.color,
                      ),
                      Expanded(
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 12,
                          children: [
                            Text(
                              '${w.institutionName} · ${w.name}',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            Text(
                              formatMoney(w.balanceMinor, w.currency, locale),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ];
  }

  List<Widget> _assets(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    String locale,
    AssetClass kind,
  ) {
    final state = ref.watch(assetsProvider(ref.watch(sessionUserProvider)));
    final shown = ref.watch(shownCurrencyProvider);
    final values =
        ref.watch(wealthSummaryProvider(shown)).value?.valueById ??
        const <String, int>{};
    final list = [
      for (final a in state.value ?? const <Asset>[])
        if (a.klass == kind) a,
    ];
    if (list.isEmpty) {
      return [
        state.isLoading
            ? WealthLoading(
                onRetry: () => ref.invalidate(
                  assetsProvider(ref.read(sessionUserProvider)),
                ),
              )
            : Text(l10n.wealthInvestmentsEmpty),
      ];
    }
    // One currency for the ring: the shown one, or theirs when all agree.
    final converted = list.every((a) => values.containsKey(a.id));
    final one = {for (final a in list) a.currency}.length == 1;
    int valueOf(Asset a) => converted ? values[a.id]! : a.valueMinor;
    list.sort((a, b) => valueOf(b).compareTo(valueOf(a)));
    final gains = [
      for (final a in list)
        if (a.pnlMinor != null) a,
    ];
    final gain = gains.fold(0, (sum, a) => sum + a.pnlMinor!);
    final cost = gains.fold(0, (sum, a) => sum + a.costMinor!);
    final pct = pctTenths(gain, cost);

    return [
      if (converted || one)
        RingCard(
          title: assetClassLabel(l10n, kind),
          slices: slicesOf([
            for (final a in list)
              (label: a.symbol ?? a.name, minor: valueOf(a)),
          ]),
          currency: converted ? shown : list.first.currency,
          sliceId: SemanticsIds.classSliceItem,
          empty: l10n.wealthInvestmentsEmpty,
        ),
      // A sum of gains means something in one currency only.
      if (one && gains.isNotEmpty && kind != AssetClass.debt) ...[
        const SizedBox(height: 12),
        RowCard(
          children: [
            NavRow(
              label: l10n.assetCost,
              value: formatMoney(cost, list.first.currency, locale),
            ),
            NavRow(
              label: l10n.assetGain,
              value: [
                signedMoney(gain, list.first.currency, locale),
                if (pct != null) formatPercent(pct, locale),
              ].join(' · '),
            ),
          ],
        ),
      ],
      const SizedBox(height: 12),
      RowCard(
        children: [
          for (final a in list)
            AssetRow(
              asset: a,
              value: converted
                  ? formatMoney(values[a.id]!, shown, locale)
                  : formatMoney(a.valueMinor, a.currency, locale),
              id: '${SemanticsIds.classRowItem}.${a.id}',
              onTap: () =>
                  context.push('/wallet/assets/${Uri.encodeComponent(a.id)}'),
            ),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        spacing: 10,
        children: [
          if (list.first.hasUnitPrice)
            Expanded(
              child: Semantics(
                container: true,
                identifier: SemanticsIds.classSwapButton,
                child: OutlinedButton.icon(
                  onPressed: () => context.push(
                    '/wallet/assets/swap?from=${Uri.encodeQueryComponent(list.first.id)}',
                  ),
                  icon: const Icon(Icons.swap_horiz, size: 20),
                  label: Text(l10n.assetSwap),
                ),
              ),
            ),
          Expanded(
            child: Semantics(
              container: true,
              identifier: SemanticsIds.classAddButton,
              child: OutlinedButton.icon(
                onPressed: () => context.push('/wallet/assets/new'),
                icon: const Icon(Icons.add, size: 20),
                label: Text(l10n.walletGroupAdd),
              ),
            ),
          ),
        ],
      ),
    ];
  }
}
