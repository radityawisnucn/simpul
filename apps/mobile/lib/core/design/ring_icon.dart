import 'package:flutter/material.dart';

/// An icon on a plain tile. With [value] a ring around it fills to that part,
/// from 0 to 1; [alert] draws the ring in the error colour (ADR-0039).
class RingIcon extends StatelessWidget {
  const RingIcon(this.icon, {super.key, this.value, this.alert = false});

  final IconData icon;
  final double? value;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final ring = value;
    final tile = DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.onSurface.withValues(alpha: 0.05),
        shape: ring == null
            ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
            : const CircleBorder(),
      ),
      child: Center(child: Icon(icon, size: 20, color: colors.onSurface)),
    );
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: ring == null ? 40 : 48,
        child: ring == null
            ? tile
            : Stack(
                fit: StackFit.expand,
                children: [
                  Padding(padding: const EdgeInsets.all(5), child: tile),
                  CircularProgressIndicator(
                    value: ring.clamp(0, 1),
                    strokeWidth: 3.5,
                    strokeAlign: BorderSide.strokeAlignInside,
                    strokeCap: StrokeCap.round,
                    color: alert ? colors.error : colors.primary,
                    backgroundColor: colors.secondaryContainer,
                  ),
                ],
              ),
      ),
    );
  }
}
