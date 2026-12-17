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
import 'wealth_controller.dart';
import 'wealth_widgets.dart';

/// How many holdings the overview lists before "All".
const _previewAssets = 3;

/// S50: net worth, the Wallets and the biggest holdings.
class WealthScreen extends ConsumerStatefulWidget {
  const WealthScreen({super.key});

  @override
  ConsumerState<WealthScreen> createState() => _WealthScreenState();
}

class _WealthScreenState extends ConsumerState<WealthScreen> {
  /// What the user picked; null shows the base currency.
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final assets = ref.watch(assetsProvider);
    final summary = ref.watch(wealthSummaryProvider);
    final rate = ref.watch(fxRateProvider);
    final locale = l10n.localeName;

    // Without a rate nothing can be converted.
    final shown = rate == null ? view.currency : _picked ?? view.currency;
    String money(int minor) => formatMoney(
      rate?.convert(minor, from: view.currency, to: shown) ?? minor,
      shown,
      locale,
    );
    final top = groupAssets(assets).expand((g) => g.$2).toList()
      ..sort((a, b) => b.valueMinor.compareTo(a.valueMinor));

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
            _CurrencyToggle(
              selected: shown,
              canConvert: rate != null,
              onSelected: (c) => setState(() => _picked = c),
            ),
          ],
        ),
        const SizedBox(height: 16),
        WealthHero(
          label: l10n.wealthNet,
          value: money(summary.netMinor),
          valueId: SemanticsIds.wealthNetText,
          lines: [
            WealthLine(
              label: l10n.wealthRowWallets,
              value: money(summary.walletsMinor),
              id: SemanticsIds.wealthWalletsText,
            ),
            WealthLine(
              label: l10n.wealthRowInvestments,
              value: money(summary.investmentsMinor),
              id: SemanticsIds.wealthInvestmentsText,
            ),
            WealthLine(
              label: l10n.wealthRowDebts,
              value: money(summary.debtsMinor),
              id: SemanticsIds.wealthDebtsText,
            ),
            if (rate != null)
              WealthLine(
                label: l10n.wealthRowRate(
                  DateFormat.MMMd(locale).format(rate.asOf),
                ),
                value: formatMoney(rate.idrPerUsd, 'IDR', locale),
                id: SemanticsIds.wealthRateText,
              ),
          ],
        ),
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
                  note: pocketCount(l10n, w),
                  onTap: () => context.go('/wallet/${w.id}'),
                ),
            ],
          ),
        WealthSectionTitle(
          title: l10n.wealthSectionInvestments,
          linkLabel: assets.isEmpty ? null : l10n.wealthAll,
          linkId: SemanticsIds.wealthAllButton,
          onLink: () => context.go('/wealth/assets'),
        ),
        if (assets.isEmpty) ...[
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
        ] else
          RowCard(
            children: [
              for (final a in top.take(_previewAssets))
                AssetRow(
                  asset: a,
                  value: money(a.valueMinor),
                  id: '${SemanticsIds.wealthAssetItem}.${a.id}',
                ),
            ],
          ),
        const BarClearance(),
      ],
    );
  }
}

/// IDR | USD, as a track with the chosen one raised.
class _CurrencyToggle extends StatelessWidget {
  const _CurrencyToggle({
    required this.selected,
    required this.canConvert,
    required this.onSelected,
  });

  final String selected;
  final bool canConvert;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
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
              _Segment(
                code: code,
                active: code == selected,
                enabled: canConvert,
                onTap: () => onSelected(code),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.code,
    required this.active,
    required this.enabled,
    required this.onTap,
  });

  final String code;
  final bool active;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      identifier: '${SemanticsIds.wealthCurrencyItem}.${code.toLowerCase()}',
      button: true,
      selected: active,
      enabled: enabled,
      child: Material(
        color: active ? colors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 56, minHeight: 40),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  code,
                  style: theme.textTheme.labelLarge!.copyWith(
                    color: active || enabled
                        ? colors.onSurface
                        : colors.onSurfaceVariant.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
