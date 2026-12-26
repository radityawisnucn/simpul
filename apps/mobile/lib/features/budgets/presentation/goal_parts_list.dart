import 'package:flutter/material.dart';

import '../../../core/design/row_card.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/envelopes.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/amount_field.dart' show amountText;
import '../domain/goal_parts.dart';
import '../domain/target_progress.dart';
import 'goal_ticket.dart' show partIcon;
import 'parts_sheet.dart';
import 'share_goal_sheet.dart';

/// What a goal is for, part by part, each with what the savings cover of it
/// (BR-53), and the ways to change the parts and to share the goal.
class GoalPartsList extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = target;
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
                id: '${SemanticsIds.goalPartItem}.$i',
                name: t.parts[i].name,
                detail: has == t.parts[i].amountMinor
                    ? money(has)
                    : l10n.goalPartSaved(
                        money(has),
                        amountText(
                          t.parts[i].amountMinor,
                          currency,
                          l10n.localeName,
                        ),
                      ),
                percent: targetProgressPercent(has, t.parts[i].amountMinor),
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
      ],
    );
  }
}

class _Part extends StatelessWidget {
  const _Part({
    required this.id,
    required this.name,
    required this.detail,
    required this.percent,
  });

  final String id;
  final String name;
  final String detail;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final full = percent == 100;
    return MergeSemantics(
      child: Semantics(
        identifier: id,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            spacing: 12,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(partIcon(name), size: 22, color: colors.onSurface),
              ),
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
              DecoratedBox(
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  color: full
                      ? colors.primaryContainer
                      : colors.secondaryContainer,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Text(
                    '$percent%',
                    style: theme.textTheme.titleSmall!.copyWith(
                      color: full
                          ? colors.onPrimaryContainer
                          : colors.onSurface,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
