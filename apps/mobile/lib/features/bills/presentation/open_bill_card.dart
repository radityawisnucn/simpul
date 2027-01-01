import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/motion.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../domain/bill.dart';
import 'bill_mark.dart';
import 'bill_sheets.dart' show cycleLabel;

/// A bill of the stack, open in its place (ADR-0081). Its head closes it.
class OpenBillCard extends ConsumerWidget {
  const OpenBillCard({
    super.key,
    required this.id,
    required this.bill,
    required this.color,
    required this.amount,
    required this.due,
    required this.onClose,
    required this.onPay,
    required this.onDetail,
    required this.onEdit,
  });

  /// Identifier of its card in the stack.
  final String id;
  final Bill bill;
  final Color color;
  final String amount;
  final String due;
  final VoidCallback onClose;
  final VoidCallback onPay;
  final VoidCallback onDetail;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    const ink = Palet.putih;
    final small = text.bodySmall!.copyWith(color: ink);
    final glass = Palet.putih.withValues(alpha: 0.18);
    final account = accountsOf(
      ref.watch(moneyViewProvider),
    ).where((a) => (a.pocket ?? a.walletId) == bill.accountId).firstOrNull;
    final budget = account?.budgets
        .where((b) => b.key == bill.budgetId)
        .firstOrNull;
    final round = IconButton.styleFrom(
      fixedSize: const Size.square(48),
      backgroundColor: glass,
      foregroundColor: ink,
    );

    return Material(
      color: color,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: _Grow(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              identifier: id,
              container: true,
              button: true,
              expanded: true,
              hint: l10n.billsCardClose,
              child: InkWell(
                onTap: onClose,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Row(
                    spacing: 12,
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: glass,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: BillGlyph(
                            name: bill.name,
                            size: 22,
                            color: ink,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bill.name,
                              style: text.titleMedium!.copyWith(color: ink),
                            ),
                            Text(cycleLabel(l10n, bill), style: small),
                          ],
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_up, color: ink),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(due, style: small),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      amount,
                      style: text.headlineLarge!.copyWith(color: ink),
                    ),
                  ),
                  if (account != null)
                    Text(
                      budget == null
                          ? l10n.billsFrom(account.label)
                          : l10n.billsFromBudget(account.label, budget.name),
                      style: small,
                    ),
                  const SizedBox(height: 16),
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: Semantics(
                          container: true,
                          identifier: SemanticsIds.billsCardPayButton,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Palet.putih,
                              foregroundColor: Palet.tinta,
                            ),
                            onPressed: onPay,
                            child: Text(
                              bill.kind == BillKind.income
                                  ? l10n.billsMarkReceived
                                  : l10n.billsMarkPaid,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                      Semantics(
                        container: true,
                        identifier: SemanticsIds.billsCardDetailButton,
                        child: IconButton.filled(
                          style: round,
                          tooltip: l10n.billsCardDetail,
                          icon: const Icon(Icons.info_outline),
                          onPressed: onDetail,
                        ),
                      ),
                      Semantics(
                        container: true,
                        identifier: SemanticsIds.billsCardEditButton,
                        child: IconButton.filled(
                          style: round,
                          tooltip: l10n.billsEdit,
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: onEdit,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// From the height of its head to its own, once.
class _Grow extends StatelessWidget {
  const _Grow({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.3, end: 1),
    duration: motionOf(context),
    curve: motionCurve,
    builder: (context, t, child) =>
        Align(alignment: Alignment.topCenter, heightFactor: t, child: child),
    child: child,
  );
}
