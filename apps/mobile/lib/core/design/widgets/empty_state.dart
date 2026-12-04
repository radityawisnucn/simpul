import 'package:flutter/material.dart';

import '../simpul_theme.dart';
import '../tokens.g.dart';

/// Why the list is empty (two-tone) and the one action that fills it (R-27).
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.line1,
    required this.line2,
    required this.actionLabel,
    required this.actionId,
    required this.onAction,
  });

  final String line1;
  final String line2;
  final String actionLabel;
  final String actionId;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<SimpulColors>()!.tokens;
    return Container(
      padding: const EdgeInsets.all(SimpulSpace.s24),
      decoration: BoxDecoration(
        border: Border.all(color: t.outline),
        borderRadius: BorderRadius.circular(SimpulRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            line1,
            style: SimpulType.title2.copyWith(color: t.textSecondary),
          ),
          Text(line2, style: SimpulType.title2.copyWith(color: t.textPrimary)),
          const SizedBox(height: SimpulSpace.s16),
          Semantics(
            identifier: actionId,
            child: FilledButton(onPressed: onAction, child: Text(actionLabel)),
          ),
        ],
      ),
    );
  }
}
