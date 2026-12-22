import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/api_error.dart';
import '../../../core/design/confirm_dialog.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../../setup/domain/money.dart';
import '../domain/bill.dart';
import 'bills_controller.dart';
import 'mark_paid_sheet.dart';

/// "3 days overdue", "Tomorrow" or the date.
String dueLabel(AppLocalizations l10n, Bill bill, DateTime today) {
  final days = bill.nextDue.difference(today).inDays;
  if (days < 0) return l10n.billsOverdueDays(-days);
  if (days == 0) return l10n.billsToday;
  if (days == 1) return l10n.billsTomorrow;
  return DateFormat.MMMd(l10n.localeName).format(bill.nextDue);
}

/// S57: what is due, soonest first, and what the month has cost so far.
class BillsScreen extends ConsumerWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
    final async = ref.watch(billsProvider);
    final state = async.value ?? const BillsState();
    final currency = ref.watch(moneyViewProvider).currency;
    final today = DateUtils.dateOnly(ref.watch(billsClockProvider)());
    String money(int minor) => formatMoney(minor, currency, l10n.localeName);
    // An item is in the currency of its account, not always the base one.
    String billMoney(Bill b) =>
        formatMoney(b.amountMinor, b.currency, l10n.localeName);

    final unpaid = unpaidThisMonth(state.bills, today, currency);
    final groups = groupBills(state.bills, today);

    Widget section(String title, List<Bill> bills) {
      if (bills.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
            child: Semantics(
              header: true,
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
          ),
          RowCard(
            children: [
              for (final b in bills)
                Semantics(
                  identifier: '${SemanticsIds.billsItem}.${b.id}',
                  button: b.active,
                  child: InkWell(
                    onTap: b.active
                        ? () => _settle(context, ref, b, currency, today)
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(b.name, style: theme.textTheme.bodyLarge),
                                Text(
                                  b.active
                                      ? dueLabel(l10n, b, today)
                                      : l10n.billsPausedHint,
                                  style: b.active && b.nextDue.isBefore(today)
                                      ? muted.copyWith(color: colors.error)
                                      : muted,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            b.kind == BillKind.income
                                ? '+${billMoney(b)}'
                                : billMoney(b),
                            style: theme.textTheme.titleMedium,
                          ),
                          Semantics(
                            container: true,
                            identifier:
                                '${SemanticsIds.billsMoreButton}.${b.id}',
                            child: IconButton(
                              icon: const Icon(Icons.more_vert),
                              tooltip: l10n.billsMore,
                              visualDensity: VisualDensity.compact,
                              onPressed: () => _actions(context, ref, b),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
    }

    return SimpulPage(
      compact: true,
      title: l10n.billsTitle,
      backId: SemanticsIds.billsBackButton,
      onBack: () => context.canPop() ? context.pop() : context.go('/home'),
      trailing: Semantics(
        identifier: SemanticsIds.billsAddButton,
        child: IconButton.filled(
          icon: const Icon(Icons.add),
          tooltip: l10n.billsAdd,
          style: IconButton.styleFrom(
            fixedSize: const Size.square(44),
            backgroundColor: colors.surface,
            foregroundColor: colors.onSurface,
          ),
          onPressed: () => context.push('/bills/new'),
        ),
      ),
      children: !async.hasValue
          ? [
              if (async.isLoading)
                const Center(child: CircularProgressIndicator())
              else ...[
                Semantics(
                  identifier: SemanticsIds.billsLoadErrorText,
                  liveRegion: true,
                  child: Text(l10n.billsLoadFailed),
                ),
                const SizedBox(height: 12),
                Semantics(
                  container: true,
                  identifier: SemanticsIds.billsRetryButton,
                  child: FilledButton(
                    onPressed: () => ref.invalidate(billsProvider),
                    child: Text(l10n.moneyRetry),
                  ),
                ),
              ],
            ]
          : state.bills.isEmpty
          ? [
              Semantics(
                identifier: SemanticsIds.billsEmptyText,
                child: Text(l10n.billsEmpty, style: theme.textTheme.bodyLarge),
              ),
            ]
          : [
              SimpulCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      Text(l10n.billsUnpaid, style: muted),
                      Semantics(
                        identifier: SemanticsIds.billsUnpaidText,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            money(unpaid),
                            style: theme.textTheme.headlineLarge,
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      _SummaryRow(
                        label: l10n.billsPaid,
                        value: money(state.paidInMonth(today)),
                        id: SemanticsIds.billsPaidText,
                      ),
                      _SummaryRow(
                        label: l10n.billsTotal,
                        value: money(unpaid + state.paidInMonth(today)),
                      ),
                      _SummaryRow(
                        label: l10n.billsMonthly,
                        value: money(state.monthlyTotalMinor),
                        id: SemanticsIds.billsMonthlyText,
                      ),
                      if (state.excludesForeign)
                        Semantics(
                          identifier: SemanticsIds.billsMonthlyNoteText,
                          child: Text(l10n.billsMonthlyExcludes, style: muted),
                        ),
                    ],
                  ),
                ),
              ),
              section(l10n.billsOverdue, groups.overdue),
              section(l10n.billsSoon, groups.soon),
              section(l10n.billsLater, groups.later),
              section(l10n.billsIncome, groups.income),
              section(l10n.billsPaused, groups.paused),
            ],
    );
  }

  Future<void> _settle(
    BuildContext context,
    WidgetRef ref,
    Bill bill,
    String currency,
    DateTime today,
  ) async {
    final controller = ref.read(billsProvider.notifier);
    final paid = await showMarkPaidSheet(context, bill, bill.currency, today);
    if (paid == null || !context.mounted) return;
    final done = await _run(
      context,
      () => controller.settle(bill, paid.amountMinor, paid.on),
    );
    if (!done || !context.mounted || bill.kind != BillKind.income) return;
    // The receipt is in Free Funds now: offer to split it (S36), as after
    // an income on the record screen. The user may close it.
    final account = accountsOf(
      ref.read(moneyViewProvider),
    ).where((a) => (a.pocket ?? a.walletId) == bill.accountId).firstOrNull;
    if (account != null && account.budgeted && account.budgets.isNotEmpty) {
      context.push('/allocate?account=${bill.accountId}');
    }
  }

  /// Pause or resume, or delete after asking.
  Future<void> _actions(BuildContext context, WidgetRef ref, Bill bill) async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(billsProvider.notifier);
    final choice = await showModalBottomSheet<_Action>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              container: true,
              identifier: SemanticsIds.billsEditAction,
              child: ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.billsEdit),
                onTap: () => Navigator.pop(context, _Action.edit),
              ),
            ),
            Semantics(
              container: true,
              identifier: bill.active
                  ? SemanticsIds.billsPauseAction
                  : SemanticsIds.billsResumeAction,
              child: ListTile(
                leading: Icon(
                  bill.active ? Icons.pause_circle_outline : Icons.play_arrow,
                ),
                title: Text(bill.active ? l10n.billsPause : l10n.billsResume),
                onTap: () => Navigator.pop(context, _Action.toggle),
              ),
            ),
            Semantics(
              container: true,
              identifier: SemanticsIds.billsDeleteAction,
              child: ListTile(
                leading: const Icon(Icons.delete_outline),
                title: Text(l10n.billsDelete),
                onTap: () => Navigator.pop(context, _Action.delete),
              ),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case _Action.edit:
        await context.push('/bills/${bill.id}/edit');
      case _Action.toggle:
        await _run(context, () => controller.setActive(bill, !bill.active));
      case _Action.delete:
        final sure = await confirmDialog(
          context,
          title: l10n.billsDeleteTitle,
          body: l10n.billsDeleteBody,
          confirmLabel: l10n.billsDelete,
          confirmId: SemanticsIds.billsDeleteConfirmButton,
          cancelId: SemanticsIds.billsDeleteCancelButton,
        );
        if (sure && context.mounted) {
          await _run(context, () => controller.remove(bill));
        }
    }
  }

  /// Runs [call]; a failure becomes a message, and the controller has
  /// already reloaded the list when it says the bill changed. True when it
  /// worked.
  Future<bool> _run(BuildContext context, Future<void> Function() call) async {
    try {
      await call();
      return true;
    } catch (e) {
      if (!context.mounted) return false;
      final l10n = AppLocalizations.of(context);
      final text = switch (problemCode(e)) {
        'RECURRING_PAUSED' => l10n.billsErrorPaused,
        'VERSION_CONFLICT' || 'ARCHIVED' || 'NOT_FOUND' => l10n.billsErrorGone,
        _ => rateLimitMessage(l10n, e) ?? l10n.errorGeneric,
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
      return false;
    }
  }
}

enum _Action { edit, toggle, delete }

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.id});

  final String label;
  final String value;
  final String? id;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 8,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyLarge!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Semantics(
          identifier: id,
          child: Text(value, style: theme.textTheme.titleMedium),
        ),
      ],
    );
  }
}
