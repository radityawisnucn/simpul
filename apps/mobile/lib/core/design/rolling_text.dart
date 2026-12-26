import 'package:flutter/material.dart';

/// [text] whose digits roll to their new value one by one, like a counter.
/// Read as one piece of text.
class RollingText extends StatelessWidget {
  const RollingText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    // Digits of one width: nothing beside a rolling digit moves.
    final style = this.style.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final still = MediaQuery.disableAnimationsOf(context);
    final chars = text.characters.toList();
    final painter = TextPainter(
      text: TextSpan(text: '0', style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final size = painter.size;
    painter.dispose();

    return Semantics(
      label: text,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          // Numbers are read left to right in every language.
          textDirection: TextDirection.ltr,
          children: [
            for (final (i, c) in chars.indexed)
              // Counted from the right: a units digit stays a units digit
              // when the number grows.
              KeyedSubtree(
                key: ValueKey(chars.length - i),
                child: switch (int.tryParse(c)) {
                  final int digit => _Digit(
                    digit,
                    size: size,
                    style: style,
                    duration: still
                        ? Duration.zero
                        : Duration(milliseconds: 260 + 30 * (chars.length - i)),
                  ),
                  null => Text(c, style: style),
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _Digit extends StatelessWidget {
  const _Digit(
    this.digit, {
    required this.size,
    required this.style,
    required this.duration,
  });

  final int digit;
  final Size size;
  final TextStyle style;
  final Duration duration;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: SizedBox.fromSize(
      size: size,
      child: TweenAnimationBuilder(
        tween: Tween<double>(end: digit.toDouble()),
        duration: duration,
        curve: Curves.easeOutCubic,
        builder: (context, at, _) {
          final from = at.floor();
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final d in {from, at.ceil()})
                Positioned(
                  top: (d - at) * size.height,
                  child: Text('$d', style: style),
                ),
            ],
          );
        },
      ),
    ),
  );
}
