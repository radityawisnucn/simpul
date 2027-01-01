import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/envelopes.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../setup/domain/money.dart';
import '../domain/goal_parts.dart';
import 'parts_editor.dart';

/// Changes the parts of [target] and saves them. Parts that add up to more
/// than the target raise it (ADR-0041).
Future<void> showPartsSheet(
  BuildContext context,
  Envelope target,
  String currency,
) => showSimpulSheet<void>(context, (_) => _PartsSheet(target, currency));

class _PartsSheet extends ConsumerStatefulWidget {
  const _PartsSheet(this.target, this.currency);

  final Envelope target;
  final String currency;

  @override
  ConsumerState<_PartsSheet> createState() => _PartsSheetState();
}

class _PartsSheetState extends ConsumerState<_PartsSheet>
    with JournalAttempt<_PartsSheet> {
  List<PartDraft>? _rows;
  var _incomplete = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = AppLocalizations.of(context).localeName;
    _rows ??= [
      for (final p in widget.target.parts)
        PartDraft.of(p, widget.currency, locale),
      if (widget.target.parts.isEmpty) PartDraft(),
    ];
  }

  @override
  void dispose() {
    for (final r in _rows!) {
      r.dispose();
    }
    super.dispose();
  }

  Object _request(int target) =>
      (widget.target.key, target, partsOf(_rows!, widget.currency).join('|'));

  Future<void> _save(int target) async {
    final parts = partsOf(_rows!, widget.currency);
    if (!partsComplete(parts)) {
      setState(() => _incomplete = true);
      return;
    }
    final done = await post(
      _request(target),
      null,
      (repo, _, _) => repo.updateBudget(
        widget.target.key,
        parts: parts,
        targetMinor: target > widget.target.limitMinor ? target : null,
      ),
    );
    if (done != null && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final limit = widget.target.limitMinor;
    String money(int minor) =>
        exactMoney(minor, widget.currency, l10n.localeName);
    final sum = partsTotal(partsOf(_rows!, widget.currency));
    final target = math.max(limit, sum);
    final tooMuch = target > maxAmountMinor;

    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.goalPartsCloseButton,
        onClose: () => Navigator.pop(context),
        middle: Text(l10n.goalPartsTitle, style: theme.textTheme.titleMedium),
      ),
      foot: Semantics(
        identifier: SemanticsIds.goalPartsSaveButton,
        child: FilledButton(
          onPressed: sending || tooMuch ? null : () => _save(target),
          child: saveLabel(l10n.goalPartsSave),
        ),
      ),
      children: [
        Semantics(
          identifier: SemanticsIds.goalPartsNoteText,
          liveRegion: true,
          child: Text(
            tooMuch
                ? l10n.targetErrorTarget(money(maxAmountMinor))
                : sum > limit
                ? l10n.goalPartsRaise(money(sum))
                : l10n.goalPartsLeft(money(limit - sum), money(limit)),
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 12),
        PartsEditor(
          rows: _rows!,
          currency: widget.currency,
          onChanged: () => setState(() => _incomplete = false),
        ),
        if (_incomplete)
          Semantics(
            identifier: SemanticsIds.goalPartsErrorText,
            liveRegion: true,
            child: Text(
              l10n.goalPartsIncomplete,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        ?failureText(_request(target)),
      ],
    );
  }
}
