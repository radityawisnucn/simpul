import 'package:flutter/material.dart';

/// Pill choices that wrap; one is selected. Items are `<idPrefix>.<id>`.
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.idPrefix,
  });

  /// Value, identifier suffix and label.
  final List<(T, String, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final String idPrefix;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Wrap(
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
                    ? colors.primary
                    : colors.surface,
                foregroundColor: value == selected
                    ? colors.onPrimary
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
      ],
    );
  }
}
