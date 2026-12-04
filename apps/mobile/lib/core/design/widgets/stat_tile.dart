import 'package:flutter/material.dart';

import '../simpul_theme.dart';
import '../tokens.g.dart';

/// Small lavender figure tile, used two-up under the hero card (D-60).
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<SimpulColors>()!.tokens;
    return Container(
      padding: const EdgeInsets.all(SimpulSpace.s16),
      decoration: BoxDecoration(
        color: t.primaryContainer,
        borderRadius: BorderRadius.circular(SimpulRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Icon(icon, color: t.onPrimaryContainer, size: 20),
          ),
          const SizedBox(height: SimpulSpace.s12),
          Text(
            label,
            style: SimpulType.footnote.copyWith(color: t.onPrimaryContainer),
          ),
          Text(
            value,
            style: SimpulType.moneyRow.copyWith(color: t.onPrimaryContainer),
          ),
        ],
      ),
    );
  }
}
