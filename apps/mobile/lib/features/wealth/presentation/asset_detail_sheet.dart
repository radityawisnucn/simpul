import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/joined_group.dart' show AmountText;
import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/wallet_card.dart';
import '../../wallet/presentation/wallet_screen.dart' show assetSkin, shareOf;
import '../domain/asset.dart';
import '../domain/decimal.dart';
import 'wealth_controller.dart';
import 'wealth_widgets.dart';

/// One holding or debt: its card, what it is worth and how that came about
/// (ADR-0039). Changing it is the form behind "Edit".
class AssetDetailSheet extends ConsumerWidget {
  const AssetDetailSheet({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = l10n.localeName;
    final state = ref.watch(assetsProvider(ref.watch(sessionUserProvider)));
    final all = state.value ?? const <Asset>[];
    final a = all.where((a) => a.id == id).firstOrNull;
    void close() => context.canPop() ? context.pop() : context.go('/wallet');

    if (a == null) {
      return SimpulPage(
        title: l10n.wealthAssetsTitle,
        backId: SemanticsIds.assetBackButton,
        onBack: close,
        children: [
          state.isLoading
              ? WealthLoading(
                  onRetry: () => ref.invalidate(
                    assetsProvider(ref.read(sessionUserProvider)),
                  ),
                )
              : Text(l10n.wealthErrorGone),
        ],
      );
    }

    String money(int minor) => formatMoney(minor, a.currency, locale);
    String price(String p) => money(valueMinor('1', p, exponentOf(a.currency)));
    // Compared in one currency only.
    final group = [
      for (final o in all)
        if (o.klass == a.klass) o,
    ];
    final share = group.length < 2 || group.any((o) => o.currency != a.currency)
        ? null
        : shareOf(
            a.valueMinor,
            group.fold(0, (sum, o) => sum + o.valueMinor),
            locale,
          );
    final pct = a.pnlPct == null ? null : tenths(a.pnlPct!);
    final debt = a.klass == AssetClass.debt;

    return SimpulPage(
      title: a.name,
      backId: SemanticsIds.assetBackButton,
      onBack: close,
      actions: [
        Row(
          spacing: 10,
          children: [
            for (final (id, icon, label, path) in [
              (
                SemanticsIds.assetEditButton,
                Icons.edit_outlined,
                l10n.goalEdit,
                '/wallet/assets/${Uri.encodeComponent(a.id)}/edit',
              ),
              if (a.hasUnitPrice) ...[
                (
                  SemanticsIds.assetSwapButton,
                  Icons.swap_horiz,
                  l10n.assetSwap,
                  '/wallet/assets/swap?from=${Uri.encodeQueryComponent(a.id)}',
                ),
                // The sample's Wallets are not on the server.
                if (ref.watch(serverUserProvider) != null)
                  (
                    SemanticsIds.assetSellButton,
                    Icons.payments_outlined,
                    l10n.assetSell,
                    '/wallet/assets/swap?to=wallet&from=${Uri.encodeQueryComponent(a.id)}',
                  ),
              ],
            ])
              Expanded(
                child: Semantics(
                  container: true,
                  identifier: id,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: () => context.push(path),
                    icon: Icon(icon, size: 20),
                    label: FittedBox(child: Text(label)),
                  ),
                ),
              ),
          ],
        ),
      ],
      children: [
        ExcludeSemantics(
          child: WalletCard(
            skin: assetSkin(a.klass),
            title: a.symbol ?? a.name,
          ),
        ),
        const SizedBox(height: 12),
        SimpulCard(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  l10n.assetSwapValue,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Semantics(
                  identifier: SemanticsIds.assetValueText,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AmountText(
                      money(debt ? -a.valueMinor : a.valueMinor),
                      style: theme.textTheme.headlineLarge!.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        RowCard(
          children: [
            if (a.hasUnitPrice) ...[
              NavRow(label: l10n.assetQuantity, value: quantityLabel(l10n, a)),
              NavRow(
                label: l10n.assetPrice,
                value:
                    '${price(a.currentPrice)} · ${DateFormat.MMMd(locale).format(a.priceUpdatedAt)}',
              ),
              if (a.avgBuyPrice != null)
                NavRow(label: l10n.assetAverage, value: price(a.avgBuyPrice!)),
            ],
            if (a.costMinor != null && !debt)
              NavRow(label: l10n.assetCost, value: money(a.costMinor!)),
            if (a.pnlMinor != null && !debt)
              NavRow(
                label: l10n.assetGain,
                value: [
                  signedMoney(a.pnlMinor!, a.currency, locale),
                  if (pct != null) formatPercent(pct, locale),
                ].join(' · '),
              ),
            if (a.interestRatePct != null)
              NavRow(
                label: l10n.assetInterest,
                value: formatPercent(
                  tenths(a.interestRatePct!),
                  locale,
                  signed: false,
                ),
              ),
            if (a.maturityDate != null)
              NavRow(
                label: l10n.assetMaturity,
                value: DateFormat.yMMMd(locale).format(a.maturityDate!),
              ),
            if (share != null)
              NavRow(
                label: l10n.assetShare(assetClassLabel(l10n, a.klass)),
                value: share,
              ),
            if (a.note != null) NavRow(label: l10n.assetNote, value: a.note),
          ],
        ),
      ],
    );
  }
}
