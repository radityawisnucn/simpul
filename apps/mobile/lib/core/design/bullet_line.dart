import 'package:flutter/material.dart';

/// One line of a short list, its dot level with the first row of text.
class BulletLine extends StatelessWidget {
  const BulletLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge!;
    final line = MediaQuery.textScalerOf(context).scale(style.fontSize!);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        SizedBox(
          height: line * style.height!,
          child: const Icon(Icons.circle, size: 6),
        ),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}
