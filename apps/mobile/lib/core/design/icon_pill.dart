import 'package:flutter/material.dart';

import 'motion.dart';

/// A choice of a form as a pill with an icon, in the middle of the sheet
/// (ADR-0074, after Worthful). With [open] it shows what is chosen, and what
/// it offers opens under the row.
class IconPill extends StatelessWidget {
  const IconPill({
    super.key,
    required this.id,
    required this.label,
    required this.onTap,
    this.icon,
    this.color,
    this.leading,
    this.selected = false,
    this.open,
  });

  final String id;
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  /// Of the icon while it is not [selected].
  final Color? color;

  /// In place of [icon].
  final Widget? leading;
  final bool selected;

  /// Null for a choice that opens nothing.
  final bool? open;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ink = selected ? colors.surface : colors.onSurface;
    return MergeSemantics(
      child: Semantics(
        identifier: id,
        button: true,
        selected: open == null ? selected : null,
        expanded: open,
        child: PressScale(
          child: Padding(
            // 38 high on screen, 44 to the finger.
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: onTap,
                child: AnimatedContainer(
                  duration: motionOf(context),
                  curve: motionCurve,
                  constraints: const BoxConstraints(minHeight: 38),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? colors.onSurface : colors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: open ?? false
                          ? colors.onSurface
                          : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 7,
                    children: [
                      if (leading != null)
                        leading!
                      else if (icon != null)
                        Icon(icon, size: 17, color: selected ? ink : color),
                      Flexible(
                        child: Text(
                          label,
                          style: theme.textTheme.labelLarge!.copyWith(
                            color: ink,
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

/// Pills in the middle, as many in a row as fit.
class PillWrap extends StatelessWidget {
  const PillWrap({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: children,
    ),
  );
}
