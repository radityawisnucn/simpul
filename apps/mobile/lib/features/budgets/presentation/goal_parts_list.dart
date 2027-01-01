import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/message.dart';
import '../../../core/design/ring_icon.dart';
import '../../../core/design/row_card.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/envelopes.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/amount_field.dart' show amountText;
import '../domain/goal_parts.dart';
import 'goal_ticket.dart' show partIcon;
import 'parts_sheet.dart';
import 'share_goal_sheet.dart';

/// What a goal is for, part by part, each with what the savings cover of it
/// (BR-53), and the ways to change the parts and to share the goal.
class GoalPartsList extends ConsumerStatefulWidget {
  const GoalPartsList({
    super.key,
    required this.target,
    required this.color,
    required this.currency,
    required this.editable,
    this.adding = 0,
  });

  final Envelope target;
  final Color color;
  final String currency;

  /// Off for money in memory, which has no server to keep the parts.
  final bool editable;
  final int adding;

  @override
  ConsumerState<GoalPartsList> createState() => _GoalPartsListState();
}

class _GoalPartsListState extends ConsumerState<GoalPartsList>
    with JournalAttempt<GoalPartsList> {
  Object? _request;

  /// Marks part [i] as paid, or takes the mark off. It moves no money, so the
  /// expense is offered, filled in (ADR-0041).
  Future<void> _togglePaid(int i) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final t = widget.target;
    final part = t.parts[i];
    final parts = [
      for (final (at, p) in t.parts.indexed)
        at == i ? (name: p.name, amountMinor: p.amountMinor, paid: !p.paid) : p,
    ];
    final request = _request = (t.key, parts.join('|'));
    final done = await post(
      request,
      null,
      (repo, _, _) => repo.updateBudget(t.key, parts: parts),
    );
    if (done == null || part.paid) return;
    final amount = plainMoney(part.amountMinor, widget.currency);
    // The expense starts on the account that holds most of the goal.
    final held = t.cells.fold(
      null as ({String label, int remainingMinor})?,
      (most, c) => c.remainingMinor > (most?.remainingMinor ?? 0) ? c : most,
    );
    // Its dot would end up in the note.
    final account = held?.label.replaceAll(' · ', ' ') ?? '';
    final line = '${part.name} $amount ${t.name} $account';
    showMessage(
      messenger,
      l10n.goalPartPaidSaved(part.name),
      body: l10n.goalPartPaidNote,
      icon: partIcon(part.name),
      actions: [
        (
          id: SemanticsIds.messageNextButton,
          label: l10n.goalPartRecord,
          onTap: () => router.push('/add', extra: line),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final GoalPartsList(target: t, :color, :currency, :editable, :adding) =
        widget;
    String money(int minor) => formatMoney(minor, currency, l10n.localeName);
    final saved = t.remainingMinor + adding;
    final open = t.limitMinor - partsTotal(t.parts);
    void edit() => showPartsSheet(context, t, currency);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 0, 6),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.goalPartsTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ),
              Semantics(
                identifier: SemanticsIds.goalShareButton,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.onSurfaceVariant,
                  ),
                  icon: const Icon(Icons.ios_share, size: 18),
                  label: Text(l10n.goalShare),
                  onPressed: () => showShareGoalSheet(
                    context,
                    target: t,
                    color: color,
                    currency: currency,
                  ),
                ),
              ),
            ],
          ),
        ),
        RowCard(
          children: [
            for (final (i, has) in fillParts(saved, t.parts).indexed)
              _Part(
                index: i,
                name: t.parts[i].name,
                detail: t.parts[i].paid
                    ? l10n.goalPartPaidAmount(money(has))
                    : has == t.parts[i].amountMinor
                    ? l10n.goalPartReady(money(has))
                    : l10n.goalPartSaved(
                        money(has),
                        amountText(
                          t.parts[i].amountMinor,
                          currency,
                          l10n.localeName,
                        ),
                      ),
                share: has / t.parts[i].amountMinor,
                paid: t.parts[i].paid,
                onPaid: !editable || sending ? null : () => _togglePaid(i),
                checks: editable,
              ),
            if (t.parts.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Text(
                  l10n.goalPartsEmpty,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else if (open > 0)
              NavRow(label: l10n.goalPartsOpen, value: money(open)),
            if (editable && t.limitMinor > 0)
              NavRow(
                id: SemanticsIds.goalPartsEditButton,
                label: t.parts.isEmpty ? l10n.goalPartsAdd : l10n.goalPartsEdit,
                onTap: edit,
              ),
          ],
        ),
        ?(_request == null ? null : failureText(_request!)),
      ],
    );
  }
}

class _Part extends StatelessWidget {
  const _Part({
    required this.index,
    required this.name,
    required this.detail,
    required this.share,
    required this.paid,
    required this.onPaid,
    required this.checks,
  });

  final int index;
  final String name;
  final String detail;

  /// How much of it is covered, 0 to 1.
  final double share;
  final bool paid;
  final VoidCallback? onPaid;

  /// Shows the mark at the end of the row.
  final bool checks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: MergeSemantics(
              child: Semantics(
                identifier: '${SemanticsIds.goalPartItem}.$index',
                child: Row(
                  spacing: 12,
                  children: [
                    RingIcon(partIcon(name), value: share),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: theme.textTheme.titleMedium),
                          Text(
                            detail,
                            style: theme.textTheme.bodySmall!.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (checks)
            Semantics(
              identifier: '${SemanticsIds.goalPartPaidButton}.$index',
              checked: paid,
              child: IconButton(
                icon: Icon(
                  paid ? Icons.check_circle : Icons.circle_outlined,
                  size: 26,
                ),
                color: paid ? colors.primary : colors.outline,
                tooltip: paid
                    ? l10n.goalPartUnmark(name)
                    : l10n.goalPartMark(name),
                onPressed: onPaid,
              ),
            ),
        ],
      ),
    );
  }
}
