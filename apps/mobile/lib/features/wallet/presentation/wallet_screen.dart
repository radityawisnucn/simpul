import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../auth/presentation/session_controller.dart';
import '../../../core/design/color_stack.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/wallet_card.dart';
import '../../wealth/domain/asset.dart';
import '../../wealth/presentation/net_worth.dart';
import '../../wealth/presentation/wealth_controller.dart';
import '../../wealth/presentation/wealth_widgets.dart';

/// S90: one total, the Wallet cards, then a card per asset class (ADR-0028).
class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = l10n.localeName;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
    final view = ref.watch(moneyViewProvider);
    final wallets = view.wallets;
    final server = ref.watch(serverUserProvider) != null;
    final shown = ref.watch(shownCurrencyProvider);
    final summary = ref.watch(wealthSummaryProvider(shown));
    final s = summary.value;
    // Without the summary the figure is the Wallets' alone, and says so.
    final total = s == null
        ? formatMoney(view.totalMinor, view.currency, locale)
        : formatMoney(s.accountsMinor + s.investmentsMinor, s.currency, locale);
    final fx = s == null ? view.fx : s.fx;
    final empty = wallets.isEmpty && (s == null || s.investmentsMinor == 0);

    return SimpulPage(
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.navWallet,
                  style: theme.textTheme.headlineMedium,
                ),
              ),
            ),
            if (server)
              Semantics(
                container: true,
                identifier: SemanticsIds.walletAddButton,
                child: IconButton.filled(
                  icon: const Icon(Icons.add),
                  tooltip: l10n.walletsAdd,
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(44),
                    backgroundColor: colors.surface,
                    foregroundColor: colors.onSurface,
                  ),
                  onPressed: () => context.push('/wallets/new'),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        if (!empty) ...[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      s == null
                          ? l10n.wealthRowWallets
                          : l10n.walletAssetsTotal,
                      style: muted,
                    ),
                  ),
                  Semantics(
                    identifier: SemanticsIds.walletNetButton,
                    child: IconButton(
                      icon: const Icon(Icons.chevron_right, size: 20),
                      tooltip: l10n.walletSeeAssets,
                      color: colors.onSurfaceVariant,
                      onPressed: () => context.go('/wallet/assets'),
                    ),
                  ),
                ],
              ),
              if (server)
                const DisplayCurrencyToggle(
                  idPrefix: SemanticsIds.walletCurrencyItem,
                ),
            ],
          ),
          Semantics(
            identifier: SemanticsIds.walletTotalText,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(total, style: theme.textTheme.headlineLarge),
            ),
          ),
        ],
        if (summary.isLoading && s == null)
          Semantics(
            label: l10n.wealthLoading,
            child: const LinearProgressIndicator(),
          ),
        if (summary.hasError && !summary.isLoading)
          SummaryProblem(
            error: summary.error!,
            textId: SemanticsIds.walletSummaryErrorText,
            retryId: SemanticsIds.walletSummaryRetryButton,
            baseId: SemanticsIds.walletSummaryBaseButton,
          ),
        if (fx != null && fx.stale)
          StaleRateNote(
            text: l10n.fxStale(DateFormat.MMMd(locale).format(fx.rateDate)),
            id: SemanticsIds.walletRateStaleText,
          ),
        if (s == null && view.totalLeavesOutForeign)
          Semantics(
            identifier: SemanticsIds.walletTotalNoteText,
            child: Text(l10n.fxTotalPartial, style: muted),
          ),
        const SizedBox(height: 20),
        if (wallets.isEmpty)
          Text(l10n.walletsNone, style: theme.textTheme.bodyLarge)
        else
          WalletStack(
            cards: [
              // The first Wallet lies in front, as in the mockup.
              for (final w in wallets.reversed)
                (
                  id: '${SemanticsIds.walletCardItem}.${w.id}',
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
        _AssetClasses(summary: s),
      ],
    );
  }
}

const _classIcons = {
  AssetClass.stock: Icons.show_chart,
  AssetClass.crypto: Icons.currency_bitcoin,
  AssetClass.fund: Icons.pie_chart_outline,
  AssetClass.gold: Icons.diamond_outlined,
  AssetClass.deposit: Icons.lock_clock_outlined,
  AssetClass.debt: Icons.receipt_long_outlined,
};

/// One card per class the user holds, debts last with a minus.
class _AssetClasses extends ConsumerWidget {
  const _AssetClasses({required this.summary});

  final WealthSummary? summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final assets = ref.watch(assetsProvider(ref.watch(sessionUserProvider)));
    if (assets.hasError && !assets.isLoading) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: WealthNotice(
          message: l10n.wealthAssetsFailed,
          textId: SemanticsIds.wealthInvestmentsErrorText,
          actions: [
            Semantics(
              identifier: SemanticsIds.wealthInvestmentsRetryButton,
              child: FilledButton(
                onPressed: () => ref.invalidate(
                  assetsProvider(ref.read(sessionUserProvider)),
                ),
                child: Text(l10n.moneyRetry),
              ),
            ),
          ],
        ),
      );
    }
    final list = assets.value ?? const <Asset>[];
    if (list.isEmpty) return const SizedBox.shrink();
    final s = summary;
    final groups = groupAssets(list, (a) => a.valueMinor);

    StackItem card(int i, AssetClass klass, List<Asset> group) {
      final known =
          s != null && group.every((a) => s.valueById.containsKey(a.id));
      final sum = known
          ? group.fold(0, (sum, a) => sum + s.valueById[a.id]!)
          : null;
      final debt = klass == AssetClass.debt;
      final all = s == null ? 0 : s.accountsMinor + s.investmentsMinor;
      return (
        id: '${SemanticsIds.walletClassItem}.${klass.name}',
        color: stackFill(i),
        onTap: () => context.go('/wallet/assets'),
        trailing: null,
        child: StackRow(
          icon: _classIcons[klass]!,
          title: assetClassLabel(l10n, klass),
          detail: group.map((a) => a.symbol ?? a.name).take(3).join(', '),
          amount: sum == null
              ? null
              : formatMoney(debt ? -sum : sum, s!.currency, l10n.localeName),
          pill: sum == null || debt || all <= 0 || sum < 0
              ? null
              : formatPercent(
                  // BigInt: a rupiah total times 1000 can pass 2^53 on web.
                  (BigInt.from(sum) * BigInt.from(1000) ~/ BigInt.from(all))
                      .toInt(),
                  l10n.localeName,
                  signed: false,
                ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: ColorStack(
        items: [
          for (final (i, (klass, group)) in groups.indexed)
            card(i, klass, group),
        ],
      ),
    );
  }
}
