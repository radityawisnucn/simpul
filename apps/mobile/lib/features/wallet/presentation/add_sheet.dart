import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../setup/presentation/wallet_sheets.dart';

/// Asks what to add to Wallet, then opens the form for it (ADR-0044).
Future<void> showAddSheet(BuildContext context) async {
  final router = GoRouter.of(context);
  final what = await showSimpulSheet<String>(context, (_) => const _AddSheet());
  if (what == null) return;
  if (what != 'wallet') {
    router.push(what == 'asset' ? '/wallet/assets/new' : '/cards/new');
  } else if (context.mounted) {
    await addWallet(context);
  }
}

/// The sheets of setup: the bank, then its card. Back leads to the banks.
Future<void> addWallet(BuildContext context) async {
  while (true) {
    if (!context.mounted) return;
    final institution = await showInstitutionSheet(context);
    if (institution == null || !context.mounted) return;
    final back = await showWalletSheet(
      context,
      institution: institution,
      toServer: true,
    );
    if (back != true) return;
  }
}

class _AddSheet extends StatelessWidget {
  const _AddSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget row(String what, IconData icon, String title, String detail) =>
        MergeSemantics(
          child: Semantics(
            identifier: '${SemanticsIds.walletAddItem}.$what',
            button: true,
            child: InkWell(
              onTap: () => Navigator.pop(context, what),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  spacing: 14,
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: theme.colorScheme.secondaryContainer,
                      foregroundColor: theme.colorScheme.onSurface,
                      child: Icon(icon, size: 22),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: theme.textTheme.titleMedium),
                          Text(
                            detail,
                            style: theme.textTheme.bodySmall!.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.walletAddCloseButton,
        onClose: () => Navigator.pop(context),
        middle: Text(l10n.walletAddWhat, style: theme.textTheme.titleMedium),
      ),
      children: [
        RowCard(
          children: [
            row(
              'wallet',
              Icons.account_balance_wallet_outlined,
              l10n.navWallet,
              l10n.kindsCashDetail,
            ),
            row(
              'asset',
              Icons.show_chart,
              l10n.walletAddAsset,
              l10n.kindsInvestmentsDetail,
            ),
            row(
              'member',
              Icons.card_membership,
              l10n.moreCards,
              l10n.memberMenuDetail,
            ),
          ],
        ),
      ],
    );
  }
}
