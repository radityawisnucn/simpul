import 'package:flutter/material.dart';

import 'row_card.dart';

/// Rows with a box each. A row without [onTap] cannot be changed now.
class CheckCard extends StatelessWidget {
  const CheckCard({super.key, required this.rows});

  final List<({String id, String label, bool on, VoidCallback? onTap})> rows;

  @override
  Widget build(BuildContext context) => RowCard(
    children: [
      for (final r in rows)
        Semantics(
          identifier: r.id,
          child: CheckboxListTile(
            title: Text(r.label),
            value: r.on,
            onChanged: r.onTap == null ? null : (_) => r.onTap!(),
          ),
        ),
    ],
  );
}
