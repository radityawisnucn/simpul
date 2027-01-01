import 'package:flutter/material.dart';

import 'motion.dart';

/// One way on, as wide as the screen and round at the ends: an icon and a few
/// words in the middle. The [main] one is dark, the others light with a rim.
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.id,
    required this.label,
    required this.onTap,
    this.icon,
    this.main = false,
    this.busy = false,
  });

  final String id;
  final String label;

  /// Null while it cannot be pressed.
  final VoidCallback? onTap;
  final Widget? icon;
  final bool main;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ink = main ? colors.surface : colors.onSurface;
    return MergeSemantics(
      child: Semantics(
        identifier: id,
        button: true,
        enabled: onTap != null,
        child: PressScale(
          child: Material(
            color: main ? colors.onSurface : colors.surface,
            clipBehavior: Clip.antiAlias,
            shape: StadiumBorder(
              side: main
                  ? BorderSide.none
                  : BorderSide(color: colors.outlineVariant),
            ),
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 12,
                    children: [
                      if (busy)
                        SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: ink,
                          ),
                        )
                      else if (icon != null)
                        IconTheme.merge(
                          data: IconThemeData(color: ink, size: 22),
                          child: icon!,
                        ),
                      Flexible(
                        child: AnimatedSwitcher(
                          duration: motionOf(context),
                          transitionBuilder: (child, t) => FadeTransition(
                            opacity: t,
                            child: SlideTransition(
                              position: t.drive(
                                Tween(
                                  begin: const Offset(0, 0.5),
                                  end: Offset.zero,
                                ),
                              ),
                              child: child,
                            ),
                          ),
                          child: Text(
                            label,
                            key: ValueKey(label),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium!.copyWith(
                              color: ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
