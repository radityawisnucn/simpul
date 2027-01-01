import 'package:flutter/material.dart';

import 'motion.dart';

/// The rounded surface of the mockups.
class SimpulCard extends StatelessWidget {
  const SimpulCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(20),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

/// Rows in one card, split by hairlines.
class RowCard extends StatelessWidget {
  const RowCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SimpulCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
          child,
        ],
      ],
    ),
  );
}

/// Label and value; with [onTap] it is a button and shows a chevron.
class NavRow extends StatelessWidget {
  const NavRow({
    super.key,
    required this.label,
    this.value,
    this.id,
    this.onTap,
    this.open,
  });

  final String label;
  final String? value;
  final String? id;
  final VoidCallback? onTap;

  /// Whether what the row opens under itself is open; null when it leads
  /// elsewhere.
  final bool? open;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 50),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          spacing: 8,
          children: [
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodyLarge!.copyWith(
                      // A field among fields, like SimpulField.
                      color: open == null
                          ? null
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (value != null)
                    Text(value!, style: theme.textTheme.titleMedium),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                switch (open) {
                  null => Icons.chevron_right,
                  true => Icons.expand_less,
                  false => Icons.expand_more,
                },
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
    if (onTap == null) {
      return MergeSemantics(
        // Another node than the button it can turn into: the web engine drops
        // the identifier of one that changes its role.
        key: const ValueKey('plain'),
        child: Semantics(identifier: id, child: row),
      );
    }
    return MergeSemantics(
      child: Semantics(
        identifier: id,
        button: true,
        expanded: open,
        child: PressScale(
          child: InkWell(onTap: onTap, child: row),
        ),
      ),
    );
  }
}
