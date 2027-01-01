import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/drop_menu.dart';
import '../../../core/design/motion.dart';
import '../../../core/design/smooth_change.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/wallet_card.dart';
import '../../wealth/domain/asset.dart' show WealthSummary;
import 'home_blocks.dart';

/// The card picked on Home, a Wallet id or [totalCard]; null until there is a
/// pick. Lasts while the app is open and belongs to one user.
class ActiveCardPick extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(sessionUserProvider);
    return null;
  }

  void pick(String card) => state = card;
}

final activeCardProvider = NotifierProvider<ActiveCardPick, String?>(
  ActiveCardPick.new,
);

/// Card choice for all Wallets together.
const totalCard = 'total';

/// The menu's "Manage wallets" answer.
const manageWallets = 'manage';

/// The picked Wallet, else the first; null stands for total assets.
WalletView? walletOf(MoneyView view, String? selected) => selected == totalCard
    ? null
    : view.wallets.where((w) => w.id == selected).firstOrNull ??
          view.wallets.firstOrNull;

/// The active card. A tap drops the other Wallets down under it.
class ActiveCard extends StatelessWidget {
  const ActiveCard({
    super.key,
    required this.view,
    required this.selected,
    required this.onPick,
    this.converted,
  });

  final MoneyView view;
  final String? selected;

  /// The total in the currency picked on the toggle; a Wallet keeps its own.
  final WealthSummary? converted;

  /// Gets a Wallet id, [totalCard] or [manageWallets].
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final current = walletOf(view, selected)?.id ?? totalCard;

    PopupMenuItem<String> option(String id, WalletView? wallet) =>
        PopupMenuItem(
          value: id,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Semantics(
            identifier: '${SemanticsIds.homeCardOptionItem}.$id',
            inMutuallyExclusiveGroup: true,
            checked: id == current,
            child: WalletRow(
              view: view,
              wallet: wallet,
              converted: converted,
              trailing: SizedBox(
                width: 20,
                child: id == current
                    ? Icon(Icons.check, size: 20, color: colors.onSurface)
                    : null,
              ),
            ),
          ),
        );

    return LayoutBuilder(
      builder: (context, box) => Semantics(
        identifier: SemanticsIds.homeActiveCardButton,
        child: PressScale(
          child: Material(
            color: colors.surface,
            borderRadius: BorderRadius.circular(18),
            child: DropMenu<String>(
              tooltip: l10n.switchCard,
              borderRadius: BorderRadius.circular(18),
              constraints: BoxConstraints(
                minWidth: box.maxWidth,
                maxWidth: box.maxWidth,
                maxHeight: 400,
              ),
              onSelected: onPick,
              itemBuilder: (context) => [
                option(totalCard, null),
                for (final w in view.wallets) option(w.id, w),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: manageWallets,
                  child: Semantics(
                    identifier: SemanticsIds.homeManageWalletsButton,
                    child: Text(l10n.manageWallets),
                  ),
                ),
              ],
              builder: (context, open) => Padding(
                padding: const EdgeInsets.all(10),
                child: AnimatedSwitcher(
                  duration: motionOf(context),
                  switchInCurve: motionCurve,
                  child: WalletRow(
                    key: ValueKey(current),
                    view: view,
                    wallet: walletOf(view, selected),
                    converted: converted,
                    trailing: AnimatedRotation(
                      turns: open ? 0.5 : 0,
                      duration: motionOf(context),
                      curve: motionCurve,
                      child: const Icon(Icons.expand_more),
                    ),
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

/// Swatch, names and balance of a Wallet, or of all of them.
class WalletRow extends StatelessWidget {
  const WalletRow({
    super.key,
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

    final stacked = largeText(context);
    final side = stacked
        ? AlignmentDirectional.centerStart
        : AlignmentDirectional.centerEnd;
    final figure = FittedBox(
      fit: BoxFit.scaleDown,
      // The whole of the Wallets follows the switch.
      child: SmoothChange(
        amount,
        alignment: side,
        child: Text(amount, style: theme.textTheme.titleMedium),
      ),
    );

    return Row(
      spacing: 12,
      children: [
        _Swatch(w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WholeWords(title, style: theme.textTheme.titleMedium!),
              if (detail != null)
                Text(
                  detail,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              if (stacked) figure,
            ],
          ),
        ),
        if (!stacked)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: figure,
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
    if (w != null) {
      return WalletSwatch(
        institutionFor(w.institutionCode),
        design: w.design,
        color: w.color,
      );
    }
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: Container(
        width: 48,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: dark ? WarnaDark.chip : Warna.chip,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(
          Icons.account_balance_wallet_outlined,
          size: 20,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}
