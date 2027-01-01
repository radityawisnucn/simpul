import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../core/share_picture.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/envelopes.dart';
import 'goal_ticket.dart';

/// Shows the ticket as it will be sent, then hands it to the share sheet as a
/// picture. No amount is on it unless the user turns them on (ADR-0041).
Future<void> showShareGoalSheet(
  BuildContext context, {
  required Envelope target,
  required Color color,
  required String currency,
}) => showSimpulSheet<void>(
  context,
  (_) => _ShareGoalSheet(target, color, currency),
);

class _ShareGoalSheet extends ConsumerStatefulWidget {
  const _ShareGoalSheet(this.target, this.color, this.currency);

  final Envelope target;
  final Color color;
  final String currency;

  @override
  ConsumerState<_ShareGoalSheet> createState() => _ShareGoalSheetState();
}

class _ShareGoalSheetState extends ConsumerState<_ShareGoalSheet> {
  final _picture = GlobalKey();
  var _amounts = false;
  var _sending = false;

  Future<void> _share() async {
    setState(() => _sending = true);
    final slug = widget.target.name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    await sharePicture(
      context,
      ref,
      picture: _picture,
      name: slug.isEmpty ? 'target.png' : 'target-$slug.png',
    );
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.goalShareCloseButton,
        onClose: () => Navigator.pop(context),
        middle: Text(l10n.goalShareTitle, style: theme.textTheme.titleMedium),
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: RepaintBoundary(
              key: _picture,
              child: GoalTicket(
                target: widget.target,
                color: widget.color,
                currency: widget.currency,
                amounts: _amounts,
                picture: true,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          identifier: SemanticsIds.goalShareAmountsSwitch,
          child: SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(l10n.goalShareAmounts),
            value: _amounts,
            onChanged: (v) => setState(() => _amounts = v),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          identifier: SemanticsIds.goalShareSendButton,
          child: FilledButton(
            onPressed: _sending ? null : _share,
            child: Text(l10n.goalShareSend),
          ),
        ),
      ],
    );
  }
}
