import 'package:flutter/material.dart';

import 'notched_card.dart';

/// Pill choices that wrap; one is selected. Items are `<idPrefix>.<id>`.
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.idPrefix,
    this.more = const [],
    this.centered = false,
  });

  /// In the middle of the sheet.
  final bool centered;

  /// Value, identifier suffix and label.
  final List<(T, String, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final String idPrefix;

  /// What follows the choices, such as a way to the rest of them.
  final List<Widget> more;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final row = Wrap(
      alignment: centered ? WrapAlignment.center : WrapAlignment.start,
      spacing: 8,
      children: [
        for (final (value, id, label) in options)
          Semantics(
            identifier: '$idPrefix.$id',
            selected: value == selected,
            child: TextButton(
              // 36 high on screen, 44 to the finger.
              style: TextButton.styleFrom(
                backgroundColor: value == selected
                    ? colors.onSurface
                    : colors.surface,
                foregroundColor: value == selected
                    ? colors.surface
                    : colors.onSurface,
                minimumSize: const Size(44, 36),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: const StadiumBorder(),
                textStyle: Theme.of(context).textTheme.labelMedium,
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
              onPressed: () => onSelected(value),
              child: Text(label),
            ),
          ),
        ...more,
      ],
    );
    return centered ? SizedBox(width: double.infinity, child: row) : row;
  }
}

/// A dashed pill in line with the choices: adds one to them.
class DashedPill extends StatelessWidget {
  const DashedPill({
    super.key,
    required this.id,
    required this.label,
    required this.onPressed,
  });

  final String id;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      identifier: id,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 36),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: const StadiumBorder(),
          textStyle: theme.textTheme.labelMedium,
          tapTargetSize: MaterialTapTargetSize.padded,
          backgroundBuilder: (context, states, child) => CustomPaint(
            foregroundPainter: DashedPainter(
              theme.colorScheme.outline,
              width: 1,
            ),
            child: child,
          ),
        ),
        onPressed: onPressed,
        icon: const Icon(Icons.add, size: 16),
        label: Text(label),
      ),
    );
  }
}
