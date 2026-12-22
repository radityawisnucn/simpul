import 'package:flutter/material.dart';

/// Button that opens a picker: the current choice plus a chevron.
class PickerButton extends StatelessWidget {
  const PickerButton(this.id, this.label, this.onTap, {super.key});

  final String id;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: id,
    child: OutlinedButton.icon(
      onPressed: onTap,
      iconAlignment: IconAlignment.end,
      icon: const Icon(Icons.expand_more, size: 18),
      label: Text(label),
    ),
  );
}
