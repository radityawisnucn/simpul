import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/domain/money.dart';
import '../../wealth/domain/asset.dart' show WealthSummary;

/// Card choice for all Wallets together.
const totalCard = 'total';

/// The sheet's "Manage wallets" answer.
const manageWallets = 'manage';

/// The picked Wallet, else the first; null stands for total assets.
WalletView? _walletOf(MoneyView view, String? selected) => selected == totalCard
    ? null
    : view.wallets.where((w) => w.id == selected).firstOrNull ??
          view.wallets.firstOrNull;

class ActiveCard extends StatelessWidget {
  const ActiveCard({
    super.key,
    required this.view,
    required this.selected,
    required this.onTap,
    this.converted,
  });

  final MoneyView view;
  final String? selected;

  /// The total in the currency picked on the toggle; a Wallet keeps its own.
  final WealthSummary? converted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: SemanticsIds.homeActiveCardButton,
    button: true,
    child: Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: _CardRow(
            view: view,
            wallet: _walletOf(view, selected),
            converted: converted,
          ),
        ),
      ),
    ),
  );
}

/// Swatch, names and balance of a Wallet, or of all of them.
class _CardRow extends StatelessWidget {
  const _CardRow({
    required this.view,
    required this.wallet,
    this.converted,
    this.trailing,
  });

  final MoneyView view;
  final WalletView? wallet;
  final WealthSummary? converted;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final w = wallet;
    final title = w == null
        ? l10n.walletsTotal
        : '${w.institutionName} · ${w.name}';
    final detail = w == null
        ? l10n.combinedWallets(view.walletsInTotal)
        : (w.digits == null ? null : '•• ${w.digits}');
    final total = converted;
    final amount = formatMoney(
      w?.balanceMinor ?? total?.accountsMinor ?? view.totalMinor,
      w?.currency ?? total?.currency ?? view.currency,
      l10n.localeName,
    );

    return Row(
      spacing: 12,
      children: [
        _Swatch(w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              if (detail != null)
                Text(
                  detail,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 120),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(amount, style: theme.textTheme.titleMedium),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.wallet);

  final WalletView? wallet;

  @override
  Widget build(BuildContext context) {
    final w = wallet;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final skin = w == null ? null : institutionFor(w.institutionCode);
    return ExcludeSemantics(
      child: Container(
        width: 52,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: skin == null
              ? (dark ? WarnaDark.chip : Warna.chip)
              : Color(skin.color),
          borderRadius: BorderRadius.circular(8),
        ),
        child: skin == null
            ? Icon(
                Icons.account_balance_wallet_outlined,
                size: 20,
                color: dark ? WarnaDark.onChip : Warna.onChip,
              )
            : Text(
                skin.name.characters.first.toUpperCase(),
                textScaler: TextScaler.noScaling,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  color: skin.darkText ? Palet.tinta : Palet.putih,
                ),
              ),
      ),
    );
  }
}

/// S86: resolves to a Wallet id, [totalCard], [manageWallets] or null.
Future<String?> showCardSheet(
  BuildContext context,
  MoneyView view,
  String? selected, {
  WealthSummary? converted,
}) {
  final l10n = AppLocalizations.of(context);
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  final current = _walletOf(view, selected)?.id ?? totalCard;

  return showModalBottomSheet<String>(
    context: context,
    // Above the tab bar.
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: theme.scaffoldBackgroundColor,
    builder: (context) {
      Widget option(String id, WalletView? wallet) => Semantics(
        identifier: '${SemanticsIds.homeCardOptionItem}.$id',
        inMutuallyExclusiveGroup: true,
        checked: id == current,
        child: Material(
          color: id == current ? colors.primaryContainer : colors.surface,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: () => Navigator.pop(context, id),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: _CardRow(
                view: view,
                wallet: wallet,
                converted: converted,
                trailing: Icon(
                  id == current
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: id == current ? colors.primary : colors.outline,
                ),
              ),
            ),
          ),
        ),
      );

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.pickCardTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
            ),
            Text(
              l10n.pickCardHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall!.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            option(totalCard, null),
            for (final w in view.wallets) option(w.id, w),
            Semantics(
              identifier: SemanticsIds.homeManageWalletsButton,
              child: TextButton(
                onPressed: () => Navigator.pop(context, manageWallets),
                child: Text(l10n.manageWallets),
              ),
            ),
          ],
        ),
      );
    },
  );
}
