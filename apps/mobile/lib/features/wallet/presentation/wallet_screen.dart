import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../auth/presentation/session_controller.dart';
import '../../../core/design/choice_row.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/institutions.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/money.dart';
import '../../setup/domain/setup_draft.dart' show WalletType;
import '../../wealth/domain/asset.dart';
import '../../wealth/presentation/net_worth.dart';
import '../../wealth/presentation/wealth_controller.dart';
import '../../wealth/presentation/wealth_widgets.dart';
import 'card_group.dart';

/// S90: one total, then the money in Wallets and each asset class as groups of
/// cards, one open at a time (ADR-0036).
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
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Text(l10n.walletsNone, style: theme.textTheme.bodyLarge),
          ),
        _Groups(wallets: wallets, summary: s),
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

/// The colour of each class's cards; the kinds of ADR-0034 keep theirs.
const _classColors = {
  AssetClass.stock: 0xFF0369A1,
  AssetClass.crypto: 0xFFB45309,
  AssetClass.fund: 0xFF0F766E,
  AssetClass.gold: 0xFF8A6A1F,
  AssetClass.deposit: 0xFF3B3EC4,
  AssetClass.debt: 0xFF9F2A2A,
};

/// The Wallets, then one group per class the user holds, debts last with a
/// minus.
class _Groups extends ConsumerStatefulWidget {
  const _Groups({required this.wallets, required this.summary});

  final List<WalletView> wallets;

  /// Null while it loads or when it failed: cards without a common total.
  final WealthSummary? summary;

  @override
  ConsumerState<_Groups> createState() => _GroupsState();
}

class _GroupsState extends ConsumerState<_Groups> {
  static const _money = 'money';

  /// The group the user opened or closed; null until they do.
  String? _picked;
  WalletType? _type;
  var _walletSort = CardSort.own;
  var _assetSort = CardSort.value;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final assets = ref.watch(assetsProvider(ref.watch(sessionUserProvider)));
    final groups = groupAssets(
      assets.value ?? const <Asset>[],
      (a) => a.valueMinor,
    );
    final open =
        _picked ??
        (widget.wallets.isNotEmpty ? _money : groups.firstOrNull?.$1.name);
    void toggle(String key) => setState(() => _picked = open == key ? '' : key);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.wallets.isNotEmpty)
          _wallets(l10n, open == _money, () => toggle(_money)),
        for (final (klass, group) in groups)
          _assets(
            l10n,
            klass,
            group,
            open == klass.name,
            () => toggle(klass.name),
          ),
        if (assets.hasError && !assets.isLoading)
          WealthNotice(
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
      ],
    );
  }

  Widget _wallets(AppLocalizations l10n, bool open, VoidCallback onToggle) {
    final locale = l10n.localeName;
    final view = ref.watch(moneyViewProvider);
    final s = widget.summary;
    WalletType typeOf(WalletView w) => institutionFor(w.institutionCode).type;
    final types = {for (final w in widget.wallets) typeOf(w)};
    // A type whose last Wallet is gone filters nothing.
    final type = types.contains(_type) ? _type : null;
    final kept = [
      for (final w in widget.wallets)
        if (type == null || typeOf(w) == type) w,
    ];
    final ordered = switch (_walletSort) {
      // The first Wallet lies in front, as in the mockup.
      CardSort.own => kept.reversed.toList(),
      // Amounts compare within a currency; the base currency comes first.
      CardSort.value =>
        kept..sort((a, b) {
          final base = (b.currency == view.currency ? 1 : 0).compareTo(
            a.currency == view.currency ? 1 : 0,
          );
          return base != 0 ? base : b.balanceMinor.compareTo(a.balanceMinor);
        }),
      CardSort.name =>
        kept..sort(
          (a, b) => '${a.institutionName} ${a.name}'.toLowerCase().compareTo(
            '${b.institutionName} ${b.name}'.toLowerCase(),
          ),
        ),
    };

    return CardGroup(
      id: SemanticsIds.walletMoneyGroupButton,
      icon: Icons.account_balance_wallet_outlined,
      label: l10n.walletGroupMoney,
      detail: l10n.walletGroupCards(widget.wallets.length),
      total: s == null
          ? formatMoney(view.totalMinor, view.currency, locale)
          : formatMoney(s.accountsMinor, s.currency, locale),
      open: open,
      onToggle: onToggle,
      tools: widget.wallets.length < 2
          ? null
          : Row(
              children: [
                Expanded(
                  child: types.length < 2
                      ? const SizedBox.shrink()
                      : ChoiceRow<WalletType?>(
                          idPrefix: SemanticsIds.walletFilterItem,
                          options: [
                            (null, 'all', l10n.walletFilterAll),
                            for (final t in WalletType.values)
                              if (types.contains(t))
                                (
                                  t,
                                  t.name,
                                  switch (t) {
                                    WalletType.bank => l10n.walletTypeBank,
                                    WalletType.ewallet =>
                                      l10n.walletTypeEwallet,
                                    WalletType.cash => l10n.walletTypeCash,
                                  },
                                ),
                          ],
                          selected: type,
                          onSelected: (t) => setState(() => _type = t),
                        ),
                ),
                SortButton(
                  sort: _walletSort,
                  own: true,
                  onSort: (sort) => setState(() => _walletSort = sort),
                ),
              ],
            ),
      cards: [
        for (final w in ordered)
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
    );
  }

  Widget _assets(
    AppLocalizations l10n,
    AssetClass klass,
    List<Asset> group,
    bool open,
    VoidCallback onToggle,
  ) {
    final locale = l10n.localeName;
    final s = widget.summary;
    final debt = klass == AssetClass.debt;
    final values = s?.valueById ?? const <String, int>{};
    final known = s != null && group.every((a) => values.containsKey(a.id));
    final sum = known ? group.fold(0, (sum, a) => sum + values[a.id]!) : null;
    String money(int minor) =>
        formatMoney(debt ? -minor : minor, s!.currency, locale);
    final all = s == null ? 0 : s.accountsMinor + s.investmentsMinor;
    final share = sum == null || debt || all <= 0 || sum < 0
        ? null
        : formatPercent(
            // BigInt: a rupiah total times 1000 can pass 2^53 on web.
            (BigInt.from(sum) * BigInt.from(1000) ~/ BigInt.from(all)).toInt(),
            locale,
            signed: false,
          );
    final ordered = [...group];
    if (_assetSort == CardSort.name) {
      ordered.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    } else if (known) {
      ordered.sort((a, b) => values[b.id]!.compareTo(values[a.id]!));
    }
    final skin = Institution(
      klass.name,
      '',
      // A holding is no bank card: no chip.
      WalletType.cash,
      _classColors[klass]!,
    );

    return CardGroup(
      key: ValueKey(klass),
      id: '${SemanticsIds.walletClassItem}.${klass.name}',
      icon: _classIcons[klass]!,
      label: assetClassLabel(l10n, klass),
      detail: [
        ?share,
        [
          for (final a in ordered.take(CardGroup.shown)) a.symbol ?? a.name,
          if (ordered.length > CardGroup.shown)
            l10n.walletGroupMore(ordered.length - CardGroup.shown),
        ].join(', '),
      ].join(' · '),
      total: sum == null ? null : money(sum),
      open: open,
      onToggle: onToggle,
      tools: group.length < 2
          ? null
          : Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SortButton(
                sort: _assetSort,
                onSort: (sort) => setState(() => _assetSort = sort),
              ),
            ),
      actions: Row(
        spacing: 10,
        children: [
          Expanded(
            child: Semantics(
              container: true,
              identifier: '${SemanticsIds.walletClassAddButton}.${klass.name}',
              child: OutlinedButton.icon(
                onPressed: () => context.push('/wallet/assets/new'),
                icon: const Icon(Icons.add, size: 20),
                label: FittedBox(child: Text(l10n.walletGroupAdd)),
              ),
            ),
          ),
          Expanded(
            child: Semantics(
              container: true,
              identifier: '${SemanticsIds.walletClassOpenButton}.${klass.name}',
              child: OutlinedButton.icon(
                onPressed: () => context.go('/wallet/assets'),
                icon: const Icon(Icons.list, size: 20),
                label: FittedBox(child: Text(l10n.walletGroupOpen)),
              ),
            ),
          ),
        ],
      ),
      cards: [
        for (final a in ordered)
          (
            id: '${SemanticsIds.walletAssetItem}.${a.id}',
            skin: skin,
            title: a.symbol ?? a.name,
            name: a.name,
            balance: values[a.id] == null ? '' : money(values[a.id]!),
            design: null,
            color: null,
            onTap: () => context.push(
              '/wallet/assets/${Uri.encodeComponent(a.id)}/edit',
            ),
          ),
      ],
    );
  }
}
