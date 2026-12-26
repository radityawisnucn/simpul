import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../auth/presentation/session_controller.dart';
import '../../../app/hide_money.dart';
import '../../../core/design/fit_line.dart';
import '../../../core/design/joined_group.dart';
import '../../../core/design/loading.dart';
import '../../../core/design/notched_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/institutions.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/money.dart';
import '../../setup/domain/setup_draft.dart' show WalletType;
import '../../wealth/domain/asset.dart';
import '../../wealth/domain/money_kind.dart';
import '../../wealth/presentation/kind_menu.dart';
import '../../wealth/presentation/net_worth.dart';
import '../../wealth/presentation/wealth_controller.dart';
import '../../wealth/presentation/wealth_widgets.dart';
import '../../cards/presentation/member_cards.dart';
import 'add_sheet.dart';
import 'card_group.dart';

/// Whether Wallet shows the member cards instead of the money.
class MemberView extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(sessionUserProvider);
    return false;
  }

  void show(bool on) => state = on;
}

final memberViewProvider = NotifierProvider<MemberView, bool>(MemberView.new);

/// S90: one total, then the money in Wallets and each asset class as joined
/// cards, one open at a time (ADR-0036, ADR-0039). The title picks what
/// shows, member cards too (ADR-0044).
class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  static const kinds = 'wallet';

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> with KeepsSummary {
  @override
  Widget build(BuildContext context) {
    const kinds = WalletScreen.kinds;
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
    final summary = watchSummary();
    final s = summary.value;
    final assets =
        ref.watch(assetsProvider(ref.watch(sessionUserProvider))).value ??
        const <Asset>[];
    final held = heldKinds(wallets, assets);
    final hidden = ref.watch(hiddenKindsProvider(kinds)).intersection(held);
    final totals = s == null
        ? null
        : kindTotals(wallets, assets, s, (s.fx ?? view.fx)?.rate);
    // Without the summary the figure is the Wallets' alone, and says so. A
    // filter that cannot be worked out shows no figure rather than a wrong one.
    final String? total;
    if (s == null) {
      total = hidden.isEmpty
          ? formatMoney(view.totalMinor, view.currency, locale)
          : null;
    } else if (hidden.isEmpty) {
      total = formatMoney(
        s.accountsMinor + s.investmentsMinor,
        s.currency,
        locale,
      );
    } else {
      total = totals == null
          ? null
          : formatMoney(
              totals.entries.fold(
                0,
                (sum, e) => e.key == MoneyKind.debt || hidden.contains(e.key)
                    ? sum
                    : sum + e.value,
              ),
              s.currency,
              locale,
            );
    }
    final fx = s == null ? view.fx : s.fx;
    final empty = wallets.isEmpty && (s == null || s.investmentsMinor == 0);

    final members = ref.watch(memberViewProvider);

    return SimpulPage(
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Semantics(
                  header: true,
                  child: KindMenu(
                    id: SemanticsIds.walletKindsButton,
                    screen: kinds,
                    title: members ? l10n.moreCards : l10n.navWallet,
                    other: (
                      label: l10n.moreCards,
                      detail: l10n.memberMenuDetail,
                      on: members,
                      onPick: ref.read(memberViewProvider.notifier).show,
                    ),
                    style: theme.textTheme.headlineMedium!,
                    held: held,
                  ),
                ),
              ),
            ),
            if (server && !empty && !members)
              const DisplayCurrencyToggle(
                idPrefix: SemanticsIds.walletCurrencyItem,
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (members)
          const MemberCards()
        else ...[
          if (!empty) ...[
            Text(
              s == null ? l10n.wealthRowWallets : l10n.walletAssetsTotal,
              style: muted,
            ),
            if (total != null)
              Row(
                children: [
                  // The eye keeps its place however wide the figure is.
                  Expanded(
                    child: Semantics(
                      identifier: SemanticsIds.walletTotalText,
                      child: FitLine(
                        style: theme.textTheme.headlineLarge!,
                        child: AmountText(
                          total,
                          smooth: true,
                          style: theme.textTheme.headlineLarge!.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const HideMoneyButton(id: SemanticsIds.walletHideButton),
                ],
              ),
            if (kindsNote(l10n, hidden, held) case final note?)
              Text(note, style: muted),
          ],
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
          // The figure above is the Wallets' alone until the assets are known.
          // In the gap to the groups, so nothing moves when they are.
          if (summary.isLoading && s == null)
            Loading(
              label: l10n.wealthLoading,
              onRetry: () => ref.invalidate(wealthSummaryProvider),
              child: const SizedBox(
                height: 20,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Bone(width: 120, height: 8, radius: 4),
                ),
              ),
            )
          else
            const SizedBox(height: 20),
          if (wallets.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Text(l10n.walletsNone, style: theme.textTheme.bodyLarge),
            ),
          _Groups(
            wallets: [
              for (final w in wallets)
                if (!hidden.contains(kindOfWallet(w))) w,
            ],
            hidden: hidden,
            totals: totals,
            summary: s,
          ),
          if (server) const _AddWallet(),
        ],
      ],
    );
  }
}

/// The outline of one more card: the one way to add something (ADR-0044).
class _AddWallet extends StatelessWidget {
  const _AddWallet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      identifier: SemanticsIds.walletAddButton,
      button: true,
      child: CustomPaint(
        painter: DashedPainter(
          theme.colorScheme.outline,
          top: JoinedGroup.cut,
          share: JoinedGroup.share,
          radius: 28,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () => showAddSheet(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                const Icon(Icons.add, size: 22),
                Flexible(
                  child: Text(
                    l10n.walletGroupAdd,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const classIcons = {
  AssetClass.stock: Icons.show_chart,
  AssetClass.crypto: Icons.currency_bitcoin,
  AssetClass.fund: Icons.pie_chart_outline,
  AssetClass.gold: Icons.diamond_outlined,
  AssetClass.deposit: Icons.lock_clock_outlined,
  AssetClass.debt: Icons.receipt_long_outlined,
};

/// The colour of each class's cards; the kinds of ADR-0034 keep theirs.
const classColors = {
  AssetClass.stock: 0xFF0369A1,
  AssetClass.crypto: 0xFFB45309,
  AssetClass.fund: 0xFF0F766E,
  AssetClass.gold: 0xFF8A6A1F,
  AssetClass.deposit: 0xFF3B3EC4,
  AssetClass.debt: 0xFF9F2A2A,
};

/// Part [minor] of [all] as "33,6%"; null when there is no whole to be part of.
String? shareOf(int minor, int all, String locale) => all <= 0 || minor < 0
    ? null
    : formatPercent(
        // BigInt: a rupiah total times 1000 can pass 2^53 on web.
        (BigInt.from(minor) * BigInt.from(1000) ~/ BigInt.from(all)).toInt(),
        locale,
        signed: false,
      );

/// The plain card of an asset, in the colour of its class. A holding is no
/// bank card: no chip.
Institution assetSkin(AssetClass klass) =>
    Institution(klass.name, '', WalletType.cash, classColors[klass]!);

/// The Wallets, then one group per class the user holds, debts last with a
/// minus.
class _Groups extends ConsumerStatefulWidget {
  const _Groups({
    required this.wallets,
    required this.hidden,
    required this.totals,
    required this.summary,
  });

  final List<WalletView> wallets;
  final Set<MoneyKind> hidden;
  final Map<MoneyKind, int>? totals;

  /// Null while it loads or when it failed: cards without a common total.
  final WealthSummary? summary;

  @override
  ConsumerState<_Groups> createState() => _GroupsState();
}

class _GroupsState extends ConsumerState<_Groups> {
  static const _money = 'money';

  /// The group the user opened or closed; null until they do.
  String? _picked;
  var _walletSort = CardSort.own;
  var _assetSort = CardSort.value;

  /// Everything that shows, debts aside: what a share is a share of.
  int get _all =>
      widget.totals?.entries.fold<int>(
        0,
        (sum, e) => e.key == MoneyKind.debt || widget.hidden.contains(e.key)
            ? sum
            : sum + e.value,
      ) ??
      0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final assets = ref.watch(assetsProvider(ref.watch(sessionUserProvider)));
    final groups = [
      for (final g in groupAssets(
        assets.value ?? const <Asset>[],
        (a) => a.valueMinor,
      ))
        if (!widget.hidden.contains(kindOfClass(g.$1))) g,
    ];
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
            first: widget.wallets.isEmpty && klass == groups.first.$1,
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

  Widget _actions(List<(String, IconData, String, VoidCallback)> buttons) =>
      Row(
        spacing: 8,
        children: [
          for (final (id, icon, label, onTap) in buttons)
            Expanded(
              child: Semantics(
                container: true,
                identifier: id,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: onTap,
                  icon: Icon(icon, size: 20),
                  label: FittedBox(child: Text(label)),
                ),
              ),
            ),
        ],
      );

  Widget _wallets(AppLocalizations l10n, bool open, VoidCallback onToggle) {
    final locale = l10n.localeName;
    final view = ref.watch(moneyViewProvider);
    final s = widget.summary;
    final totals = widget.totals;
    final kept = [...widget.wallets];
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
    final part = totals?.entries.fold<int>(
      0,
      (sum, e) => e.key.isWallet && !widget.hidden.contains(e.key)
          ? sum + e.value
          : sum,
    );
    final whole = !widget.hidden.any((k) => k.isWallet);
    final share = part == null ? null : shareOf(part, _all, locale);

    return JoinedGroup(
      first: true,
      id: SemanticsIds.walletMoneyGroupButton,
      icon: Icons.account_balance_wallet_outlined,
      label: l10n.walletGroupMoney,
      corner: l10n.walletGroupCards(widget.wallets.length),
      pill: share,
      note: share == null ? null : l10n.walletOfAssets,
      amount: s == null
          ? (whole ? formatMoney(view.totalMinor, view.currency, locale) : null)
          : whole
          ? formatMoney(s.accountsMinor, s.currency, locale)
          : part == null
          ? null
          : formatMoney(part, s.currency, locale),
      open: open,
      onToggle: onToggle,
      child: CardPile(
        id: SemanticsIds.walletMoneyGroupButton,
        tools: widget.wallets.length < 2
            ? null
            : Align(
                alignment: AlignmentDirectional.centerEnd,
                child: SortButton(
                  sort: _walletSort,
                  own: true,
                  onSort: (sort) => setState(() => _walletSort = sort),
                ),
              ),
        actions: _actions([
          (
            '${SemanticsIds.walletClassOpenButton}.$_money',
            Icons.donut_large,
            l10n.walletDetails,
            () => context.push('/wallet/class/$_money'),
          ),
          (
            '${SemanticsIds.walletClassSwapButton}.$_money',
            Icons.swap_horiz,
            l10n.addTransfer,
            () => context.push('/transfer'),
          ),
        ]),
        cards: [
          for (final w in ordered)
            (
              id: '${SemanticsIds.walletCardItem}.${w.id}',
              skin: institutionFor(w.institutionCode),
              title: w.institutionName,
              name: w.name,
              balance: formatMoney(w.balanceMinor, w.currency, locale),
              detail: null,
              design: w.design,
              color: w.color,
              mark: null,
              onTap: () => context.push('/wallet/${w.id}'),
            ),
        ],
      ),
    );
  }

  Widget _assets(
    AppLocalizations l10n,
    AssetClass klass,
    List<Asset> group,
    bool open,
    VoidCallback onToggle, {
    required bool first,
  }) {
    final locale = l10n.localeName;
    final s = widget.summary;
    final debt = klass == AssetClass.debt;
    final values = s?.valueById ?? const <String, int>{};
    final known = s != null && group.every((a) => values.containsKey(a.id));
    final sum = known ? group.fold(0, (sum, a) => sum + values[a.id]!) : null;
    String money(int minor) =>
        formatMoney(debt ? -minor : minor, s!.currency, locale);
    final share = sum == null || debt ? null : shareOf(sum, _all, locale);
    final ordered = [...group];
    if (_assetSort == CardSort.name) {
      ordered.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    } else if (known) {
      ordered.sort((a, b) => values[b.id]!.compareTo(values[a.id]!));
    }
    final id = '${SemanticsIds.walletClassItem}.${klass.name}';

    return JoinedGroup(
      key: ValueKey(klass),
      first: first,
      id: id,
      icon: classIcons[klass]!,
      label: assetClassLabel(l10n, klass),
      corner: l10n.walletAssetsCount(group.length),
      pill: share,
      note: share == null ? null : l10n.walletOfAssets,
      amount: sum == null ? null : money(sum),
      open: open,
      onToggle: onToggle,
      child: CardPile(
        id: id,
        tools: group.length < 2
            ? null
            : Align(
                alignment: AlignmentDirectional.centerEnd,
                child: SortButton(
                  sort: _assetSort,
                  onSort: (sort) => setState(() => _assetSort = sort),
                ),
              ),
        actions: _actions([
          (
            '${SemanticsIds.walletClassOpenButton}.${klass.name}',
            Icons.donut_large,
            l10n.walletDetails,
            () => context.push('/wallet/class/${klass.name}'),
          ),
          if (group.first.hasUnitPrice)
            (
              '${SemanticsIds.walletClassSwapButton}.${klass.name}',
              Icons.swap_horiz,
              l10n.assetSwap,
              () => context.push(
                '/wallet/assets/swap?from=${Uri.encodeQueryComponent(ordered.first.id)}',
              ),
            ),
          (
            '${SemanticsIds.walletClassAddButton}.${klass.name}',
            Icons.add,
            l10n.walletGroupAdd,
            () => context.push('/wallet/assets/new'),
          ),
        ]),
        cards: [
          for (final a in ordered)
            (
              id: '${SemanticsIds.walletAssetItem}.${a.id}',
              skin: assetSkin(klass),
              title: a.symbol ?? a.name,
              name: a.name,
              balance: values[a.id] == null ? '' : money(values[a.id]!),
              detail: null,
              design: null,
              color: null,
              mark: null,
              onTap: () =>
                  context.push('/wallet/assets/${Uri.encodeComponent(a.id)}'),
            ),
        ],
      ),
    );
  }
}
