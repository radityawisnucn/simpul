import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/ask_text_dialog.dart';
import '../../../core/design/budget_icons.dart';
import '../../../core/design/confirm_dialog.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/select_field.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../activity/presentation/session_transactions.dart';
import '../../home/presentation/home_blocks.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../record/presentation/saved_message.dart';
import '../../setup/domain/money.dart';
import '../../setup/domain/setup_draft.dart';
import '../../setup/presentation/amount_field.dart';
import '../domain/goal_parts.dart';
import '../domain/target_progress.dart';
import '../../../core/design/color_stack.dart';
import 'budget_choice_dialog.dart';
import 'goal_parts_list.dart';
import 'target_date_picker.dart';

/// S42 and S43: one Budget, where its money is and what moved it. A server
/// user can also rename it, change its type, limit, period or target, or
/// archive it.
class BudgetDetailScreen extends ConsumerStatefulWidget {
  const BudgetDetailScreen({
    super.key,
    required this.budgetKey,
    this.list = '/budgets',
  });

  /// The Budget's key: the server id, the name only in the sample.
  final String budgetKey;

  /// Where back leads: the Budgets, or the Target tab.
  final String list;

  @override
  ConsumerState<BudgetDetailScreen> createState() => _BudgetDetailScreenState();
}

class _BudgetDetailScreenState extends ConsumerState<BudgetDetailScreen>
    with JournalAttempt<BudgetDetailScreen> {
  Object? _request;

  Future<void> _run(
    Object request,
    Future<JournalOutcome> Function(MoneyRepository repo) send, {
    bool leave = false,
  }) async {
    _request = request;
    final outcome = await post(request, null, (repo, _, _) => send(repo));
    if (outcome != null && leave && mounted) context.go(widget.list);
  }

  Future<void> _rename(Envelope e) async {
    final l10n = AppLocalizations.of(context);
    final name = await askText(
      context,
      title: l10n.budgetRenameTitle,
      inputId: SemanticsIds.budgetNameInput,
      saveId: SemanticsIds.budgetDialogSaveButton,
      initial: e.name,
      maxLength: maxNameLength,
      valid: (t) => t.trim().isNotEmpty,
    );
    if (name == null) return;
    await _run((
      'rename',
      name.trim(),
    ), (repo) => repo.updateBudget(widget.budgetKey, name: name.trim()));
  }

  Future<void> _pickIcon(Envelope e) async {
    final l10n = AppLocalizations.of(context);
    final icon = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.budgetEditIcon),
        // Room for six finger-sized icons in a row.
        insetPadding: const EdgeInsets.all(16),
        contentPadding: const EdgeInsets.all(16),
        content: SingleChildScrollView(
          child: BudgetIconPicker(
            idPrefix: SemanticsIds.budgetIconItem,
            selected: budgetIconKey(e.icon, e.name),
            onSelected: (icon) => Navigator.pop(context, icon),
          ),
        ),
      ),
    );
    if (icon == null || icon == e.icon) return;
    await _run(('icon', icon), (repo) => repo.updateBudget(e.key, icon: icon));
  }

  /// A limit, or for a savings goal its target.
  Future<void> _amount(Envelope e) async {
    final l10n = AppLocalizations.of(context);
    final currency = ref.read(moneyViewProvider).currency;
    final minor = await askMoney(
      context,
      title: e.target ? l10n.budgetEditTargetTitle : l10n.budgetEditLimitTitle,
      inputId: SemanticsIds.budgetLimitInput,
      saveId: SemanticsIds.budgetDialogSaveButton,
      currency: currency,
      initialMinor: e.limitMinor,
      // The parts always fit in the target (BR-53).
      valid: (minor) => minor > 0 && minor >= partsTotal(e.parts),
    );
    if (minor == null) return;
    await _run(
      ('amount', minor),
      (repo) => e.target
          ? repo.updateBudget(widget.budgetKey, targetMinor: minor)
          : repo.updateBudget(widget.budgetKey, limitMinor: minor),
    );
  }

  Future<void> _kind(Envelope e) async {
    final l10n = AppLocalizations.of(context);
    final kind = await chooseDialog(
      context,
      title: l10n.budgetKindTitle,
      options: [
        ('NEEDS', 'NEEDS', l10n.reportRatioNeeds),
        ('WANTS', 'WANTS', l10n.reportRatioWants),
        ('SAVINGS', 'SAVINGS', l10n.reportRatioSavings),
      ],
      selected: e.kind,
      idPrefix: SemanticsIds.budgetKindOption,
    );
    if (kind == null || kind == e.kind || !mounted) return;
    // Only a goal with a target loses something by leaving SAVINGS.
    if (e.target && e.limitMinor > 0 && kind != 'SAVINGS') {
      final sure = await _confirmTargetLoss(
        e,
        title: l10n.budgetKindDropTitle,
        confirmLabel: l10n.budgetKindDropConfirm,
        confirmId: SemanticsIds.budgetKindConfirmButton,
        cancelId: SemanticsIds.budgetKindCancelButton,
      );
      if (!sure) return;
    }
    await _run(('kind', kind), (repo) => repo.updateBudget(e.key, kind: kind));
  }

  Future<bool> _confirmTargetLoss(
    Envelope e, {
    required String title,
    required String confirmLabel,
    required String confirmId,
    required String cancelId,
  }) {
    final l10n = AppLocalizations.of(context);
    final amount = formatMoney(
      e.limitMinor,
      ref.read(moneyViewProvider).currency,
      l10n.localeName,
    );
    return confirmDialog(
      context,
      title: title,
      body: e.targetDate == null
          ? l10n.budgetKindDropBodyNoDate(amount)
          : l10n.budgetKindDropBody(
              amount,
              DateFormat.yMMMMd(l10n.localeName).format(e.targetDate!),
            ),
      confirmLabel: confirmLabel,
      confirmId: confirmId,
      cancelId: cancelId,
    );
  }

  /// The Budget stays as a plain one; its money is not touched.
  Future<void> _removeTarget(Envelope e) async {
    final l10n = AppLocalizations.of(context);
    final sure = await _confirmTargetLoss(
      e,
      title: l10n.budgetTargetRemoveTitle,
      confirmLabel: l10n.budgetTargetRemove,
      confirmId: SemanticsIds.budgetTargetRemoveConfirmButton,
      cancelId: SemanticsIds.budgetTargetRemoveCancelButton,
    );
    if (!sure) return;
    await _run((
      'removeTarget',
      e.key,
    ), (repo) => repo.updateBudget(e.key, targetMinor: 0));
  }

  /// A period keeps the limit; a Budget with none is asked for one first.
  Future<void> _period(Envelope e) async {
    final l10n = AppLocalizations.of(context);
    final currency = ref.read(moneyViewProvider).currency;
    final period = await chooseDialog(
      context,
      title: l10n.budgetPeriodTitle,
      hint: l10n.budgetPeriodHint,
      options: [
        ('DAILY', 'DAILY', l10n.freqDaily),
        ('WEEKLY', 'WEEKLY', l10n.freqWeekly),
        ('MONTHLY', 'MONTHLY', l10n.freqMonthly),
      ],
      selected: e.period,
      idPrefix: SemanticsIds.budgetPeriodOption,
    );
    if (period == null || period == e.period || !mounted) return;
    int? limit;
    if (e.period == 'NONE') {
      limit = await askMoney(
        context,
        title: l10n.budgetEditLimitTitle,
        inputId: SemanticsIds.budgetLimitInput,
        saveId: SemanticsIds.budgetDialogSaveButton,
        currency: currency,
        valid: (minor) => minor > 0,
      );
      if (limit == null) return;
    }
    await _run((
      'period',
      period,
      limit,
    ), (repo) => repo.updateBudget(e.key, period: period, limitMinor: limit));
  }

  Future<void> _date(Envelope e) async {
    final date = await pickTargetDate(
      context,
      DateUtils.dateOnly(DateTime.now()),
      initial: e.targetDate,
    );
    if (date == null) return;
    await _run((
      'date',
      date,
    ), (repo) => repo.updateBudget(e.key, targetDate: date));
  }

  /// Moves what [minor] says from Free Funds of [account] into the Budget.
  Future<void> _cover(Envelope e, Account account, int minor) async {
    final l10n = AppLocalizations.of(context);
    final view = ref.read(moneyViewProvider);
    final message = SavedMessage.of(context);
    final accountId = account.pocket ?? account.walletId;
    final request = _request = ('cover', accountId, minor);
    final done = await post(
      request,
      null,
      (repo, key, at) => repo.transferBudgets(
        accountId: accountId,
        fromBudgetId: view.freeFundsId!,
        toBudgetId: e.key,
        amountMinor: minor,
        idempotencyKey: key,
        occurredAt: at,
      ),
    );
    if (done == null) return;
    message.show(
      l10n.budgetCovered(
        exactMoney(minor, view.currency, l10n.localeName),
        e.name,
      ),
      journalId: done.journalId,
    );
  }

  Future<void> _archive() async {
    final l10n = AppLocalizations.of(context);
    final sure = await confirmDialog(
      context,
      title: l10n.budgetArchiveTitle,
      body: l10n.budgetArchiveBody,
      confirmLabel: l10n.budgetArchiveConfirm,
      confirmId: SemanticsIds.budgetArchiveConfirmButton,
      cancelId: SemanticsIds.budgetArchiveCancelButton,
    );
    if (!sure) return;
    await _run(
      ('archive', widget.budgetKey),
      (repo) => repo.archiveBudget(widget.budgetKey),
      leave: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final e = envelopesOf(
      view,
    ).where((e) => e.key == widget.budgetKey).firstOrNull;
    String money(int minor) =>
        formatMoney(minor, view.currency, l10n.localeName);
    final history = [
      for (final t in transactionsOf(ref, l10n))
        if (t.budget == widget.budgetKey) t,
    ];

    Widget section(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.titleMedium),
      ),
    );

    PopupMenuItem<VoidCallback> action(
      String id,
      String label,
      VoidCallback onTap, {
      bool danger = false,
    }) => PopupMenuItem(
      value: onTap,
      child: MenuRow(
        id: id,
        label: label,
        color: danger ? theme.colorScheme.error : null,
      ),
    );

    final reached = e != null && targetReached(e.coveredMinor, e.limitMinor);
    final percent = e == null
        ? 0
        : targetProgressPercent(e.coveredMinor, e.limitMinor);

    return SimpulPage(
      title: e?.name,
      backId: SemanticsIds.budgetDetailBackButton,
      onBack: () => context.go(widget.list),
      trailing: e == null || !serverMode
          ? null
          : Semantics(
              identifier: SemanticsIds.budgetEditButton,
              child: PopupMenuButton<VoidCallback>(
                enabled: !sending,
                tooltip: l10n.goalEdit,
                position: PopupMenuPosition.under,
                color: theme.colorScheme.surface,
                shape: menuShape,
                icon: const Icon(Icons.edit_outlined, size: 20),
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(44),
                  backgroundColor: theme.colorScheme.surface,
                  foregroundColor: theme.colorScheme.onSurface,
                ),
                onSelected: (edit) => edit(),
                itemBuilder: (context) => [
                  action(
                    SemanticsIds.budgetRenameButton,
                    l10n.budgetRename,
                    () => _rename(e),
                  ),
                  // A goal is drawn after its name.
                  if (!e.target)
                    action(
                      SemanticsIds.budgetIconButton,
                      l10n.budgetEditIcon,
                      () => _pickIcon(e),
                    ),
                  action(
                    e.target
                        ? SemanticsIds.budgetTargetButton
                        : SemanticsIds.budgetLimitButton,
                    e.target ? l10n.budgetEditTarget : l10n.budgetEditLimit,
                    () => _amount(e),
                  ),
                  action(
                    SemanticsIds.budgetKindButton,
                    l10n.budgetKind,
                    () => _kind(e),
                  ),
                  if (!e.target)
                    action(
                      SemanticsIds.budgetPeriodButton,
                      l10n.budgetPeriod,
                      () => _period(e),
                    ),
                  if (e.target && e.limitMinor > 0)
                    action(
                      SemanticsIds.budgetDateButton,
                      l10n.budgetEditDate,
                      () => _date(e),
                    ),
                  if (e.target && e.limitMinor > 0)
                    action(
                      SemanticsIds.budgetTargetRemoveButton,
                      l10n.budgetTargetRemove,
                      () => _removeTarget(e),
                    ),
                  action(
                    SemanticsIds.budgetArchiveButton,
                    l10n.budgetArchive,
                    _archive,
                    danger: true,
                  ),
                ],
              ),
            ),
      children: e == null
          ? [Text(l10n.envelopeListEmpty)]
          : [
              if (serverMode) ...[
                ?(_request == null ? null : failureText(_request!)),
                const SizedBox(height: 12),
              ],
              if (e.target && e.limitMinor > 0) ...[
                Semantics(
                  identifier: SemanticsIds.budgetDetailProgressText,
                  child: Text(
                    l10n.budgetProgress(percent),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 6),
                ExcludeSemantics(
                  child: LinearProgressIndicator(
                    value: percent / 100,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                    backgroundColor: theme.colorScheme.secondaryContainer,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              RowCard(
                children: [
                  if (e.target) ...[
                    NavRow(
                      label: l10n.budgetSaved,
                      value: money(e.remainingMinor),
                    ),
                    if (e.coveredMinor > e.remainingMinor)
                      NavRow(
                        label: l10n.goalPartPaid,
                        value: money(e.coveredMinor - e.remainingMinor),
                      ),
                    NavRow(label: l10n.budgetGoal, value: money(e.limitMinor)),
                    if (e.targetDate != null)
                      NavRow(
                        label: l10n.targetDate,
                        value: DateFormat.yMMMMd(
                          l10n.localeName,
                        ).format(e.targetDate!),
                      ),
                    if (reached)
                      NavRow(label: l10n.budgetReached)
                    else if (e.requiredPerPeriodMinor != null)
                      Semantics(
                        identifier: SemanticsIds.budgetDetailNeededText,
                        child: NavRow(
                          label: l10n.budgetNeeded,
                          value: money(e.requiredPerPeriodMinor!),
                        ),
                      ),
                  ] else ...[
                    NavRow(
                      label: l10n.budgetRemaining,
                      value: money(e.remainingMinor),
                    ),
                    NavRow(
                      label: l10n.spent,
                      value: money(
                        view.budgetSpent[e.key] ??
                            e.limitMinor - e.remainingMinor,
                      ),
                    ),
                    NavRow(label: l10n.budgetLimit, value: money(e.limitMinor)),
                  ],
                ],
              ),
              if (serverMode && view.freeFundsId != null)
                for (final a in accountsOf(view))
                  for (final b in a.budgets)
                    if (b.key == e.key && b.remainingMinor < 0)
                      _Shortfall(
                        account: a,
                        missingMinor: -b.remainingMinor,
                        busy: sending,
                        onCover: (minor) => _cover(e, a, minor),
                      ),
              if (e.target) ...[
                const SizedBox(height: 12),
                GoalPartsList(
                  target: e,
                  color: stackFill(
                    envelopesOf(view)
                        .where((e) => e.target)
                        .toList()
                        .indexWhere((t) => t.key == e.key),
                  ),
                  currency: view.currency,
                  editable: serverMode,
                ),
              ],
              section(l10n.budgetInWallets),
              RowCard(
                children: [
                  for (final c in e.cells)
                    NavRow(label: c.label, value: money(c.remainingMinor)),
                ],
              ),
              if (history.isNotEmpty) ...[
                section(l10n.budgetHistory),
                TransactionCard(history),
              ],
            ],
    );
  }
}

/// What the Budget is short of in one account, and the button that takes it
/// from the Free Funds there (ADR-0064).
class _Shortfall extends StatelessWidget {
  const _Shortfall({
    required this.account,
    required this.missingMinor,
    required this.busy,
    required this.onCover,
  });

  final Account account;
  final int missingMinor;
  final bool busy;
  final ValueChanged<int> onCover;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String money(int minor) =>
        formatMoney(minor, account.currency, l10n.localeName);
    final free = math.max(account.freeFundsMinor, 0);
    final cover = math.min(missingMinor, free);
    final id = account.pocket ?? account.walletId;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(
            cover == missingMinor
                ? l10n.budgetShort(account.label, money(missingMinor))
                : l10n.budgetShortFree(
                    account.label,
                    money(missingMinor),
                    money(free),
                  ),
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Semantics(
            identifier: '${SemanticsIds.budgetCoverButton}.$id',
            child: cover == 0
                ? OutlinedButton(
                    onPressed: () => context.push('/transfer'),
                    child: Text(l10n.budgetCoverTransfer),
                  )
                : FilledButton(
                    onPressed: busy ? null : () => onCover(cover),
                    child: Text(l10n.budgetCover(money(cover))),
                  ),
          ),
        ],
      ),
    );
  }
}
