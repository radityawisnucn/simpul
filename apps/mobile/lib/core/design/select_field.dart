import 'package:flutter/material.dart';

typedef SelectOption<T> = ({
  T value,

  /// Semantics identifier of the choice.
  String id,
  String label,
  Widget? leading,
});

/// The menus of the app look alike: this shape and colour, under what opened
/// them.
const menuShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(18)),
);

/// One choice in a menu; the current one has a tick.
class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.id,
    required this.label,
    this.leading,
    this.selected = false,
    this.color,
  });

  final String id;
  final String label;
  final Widget? leading;
  final bool selected;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      identifier: id,
      selected: selected,
      child: Row(
        spacing: 12,
        children: [
          ?leading,
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyLarge!.copyWith(color: color),
            ),
          ),
          if (selected)
            Icon(Icons.check, size: 20, color: theme.colorScheme.onSurface),
        ],
      ),
    );
  }
}

/// A form row that drops its choices down: label on the left like
/// `SimpulField`, the current choice on the right.
class SelectField<T> extends StatelessWidget {
  const SelectField({
    super.key,
    required this.id,
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.hint = '',
  });

  final String id;
  final String label;
  final List<SelectOption<T>> options;

  /// Shows [hint] when no option has this value.
  final T? selected;
  final ValueChanged<T> onSelected;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final at = options.indexWhere((o) => o.value == selected);
    final current = at < 0 ? null : options[at];
    return LayoutBuilder(
      builder: (context, box) => Semantics(
        identifier: id,
        child: PopupMenuButton<int>(
          tooltip: label,
          initialValue: at < 0 ? null : at,
          position: PopupMenuPosition.under,
          color: colors.surface,
          shape: menuShape,
          borderRadius: BorderRadius.circular(14),
          constraints: BoxConstraints(
            minWidth: box.maxWidth,
            maxWidth: box.maxWidth,
            maxHeight: 360,
          ),
          onSelected: (i) => onSelected(options[i].value),
          itemBuilder: (context) => [
            for (final (i, o) in options.indexed)
              PopupMenuItem(
                value: i,
                child: MenuRow(
                  id: o.id,
                  label: o.label,
                  leading: o.leading,
                  selected: i == at,
                ),
              ),
          ],
          child: SelectRow(
            label: label,
            value: current?.label,
            hint: hint,
            leading: current?.leading,
          ),
        ),
      ),
    );
  }
}

/// The closed row of a choice: label on the left like `SimpulField`, what is
/// picked on the right.
class SelectRow extends StatelessWidget {
  const SelectRow({
    super.key,
    required this.label,
    required this.value,
    this.hint = '',
    this.leading,
    this.open = false,
  });

  final String label;

  /// Null shows [hint].
  final String? value;
  final String hint;
  final Widget? leading;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 12, 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        spacing: 10,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: theme.textTheme.bodyLarge!.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 8,
              children: [
                ?leading,
                Flexible(
                  child: Text(
                    value ?? hint,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.titleMedium!.copyWith(
                      color: value == null ? colors.onSurfaceVariant : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            open ? Icons.expand_less : Icons.expand_more,
            size: 20,
            color: colors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
