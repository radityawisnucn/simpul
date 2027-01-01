import 'package:flutter/material.dart';

/// One line of [style] that shrinks its [child] to the width it has but never
/// its own height, so a longer figure moves nothing below it (ADR-0050).
class FitLine extends StatelessWidget {
  const FitLine({
    super.key,
    required this.style,
    required this.child,
    this.alignment = AlignmentDirectional.centerStart,
  });

  final TextStyle style;
  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => SizedBox(
    height:
        (MediaQuery.textScalerOf(context).scale(style.fontSize!) *
                style.height!)
            .ceilToDouble(),
    child: FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: child),
  );
}
