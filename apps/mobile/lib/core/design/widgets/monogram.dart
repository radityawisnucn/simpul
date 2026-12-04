import 'package:flutter/material.dart';

import '../simpul_theme.dart';
import '../tokens.g.dart';

enum MonogramShape { circle, square }

/// Colored initials standing in for a logo (no official bank logos).
/// Decorative: hidden from screen readers, kept at 1x so the 40 pt tile never clips.
class Monogram extends StatelessWidget {
  const Monogram({
    super.key,
    required this.label,
    required this.color,
    this.shape = MonogramShape.circle,
  });

  final String label;
  final Color color;
  final MonogramShape shape;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<SimpulColors>()!.tokens;
    final initials = label
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          shape: shape == MonogramShape.circle
              ? BoxShape.circle
              : BoxShape.rectangle,
          borderRadius: shape == MonogramShape.square
              ? BorderRadius.circular(SimpulRadius.sm)
              : null,
        ),
        child: SizedBox.square(
          dimension: 40,
          child: Center(
            child: MediaQuery.withNoTextScaling(
              child: Text(
                initials,
                style: SimpulType.headline.copyWith(color: t.onAmplop),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
