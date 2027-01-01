import 'package:flutter/material.dart';

/// What a button that drops a menu down looks like: icon, current choice and
/// two arrows. 44 high, to the eye and to the finger.
class MenuPill extends StatelessWidget {
  const MenuPill({super.key, required this.icon, required this.label});

  final IconData icon;
  final Widget label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: colors.surface,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Icon(icon, size: 18, color: colors.onSurface),
          // One line at any text size: the pill stays as high as its neighbours.
          Flexible(
            child: FittedBox(fit: BoxFit.scaleDown, child: label),
          ),
          Icon(Icons.unfold_more, size: 18, color: colors.onSurfaceVariant),
        ],
      ),
    );
  }
}
