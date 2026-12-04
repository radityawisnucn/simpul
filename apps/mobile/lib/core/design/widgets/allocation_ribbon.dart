import 'package:flutter/material.dart';

import '../simpul_theme.dart';
import '../tokens.g.dart';

/// Pita Alokasi: one segment per Amplop, sized by its share (DESIGN.md 2).
class AllocationRibbon extends StatelessWidget {
  const AllocationRibbon({super.key, required this.segments});

  final List<({Color color, int minor})> segments;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<SimpulColors>()!.tokens;
    final parts = segments.where((s) => s.minor > 0).toList();
    Widget bar(Color c) => Container(
      height: 8,
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(4),
      ),
    );
    if (parts.isEmpty) return bar(t.surfaceContainer);
    return ExcludeSemantics(
      child: Row(
        children: [
          for (final (i, s) in parts.indexed) ...[
            if (i > 0) const SizedBox(width: SimpulSpace.s2),
            Expanded(flex: s.minor, child: bar(s.color)),
          ],
        ],
      ),
    );
  }
}
