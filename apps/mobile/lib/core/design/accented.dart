import 'package:flutter/material.dart';

/// A headline with one word in the brand colour: the part between two `*`.
class Accented extends StatelessWidget {
  const Accented(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  static String plain(String text) => text.replaceAll('*', '');

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, part) in text.split('*').indexed)
            TextSpan(
              text: part,
              style: i.isOdd ? TextStyle(color: color) : null,
            ),
        ],
      ),
      style: style ?? Theme.of(context).textTheme.headlineLarge,
    );
  }
}
