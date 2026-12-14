import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../../../l10n/gen/app_localizations.dart';

/// The welcome illustration: four threads tied into one knot. Decorative.
class KnotArt extends StatelessWidget {
  const KnotArt({super.key});

  static const size = Size(328, 388);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = theme.textTheme.labelMedium!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    // Part of the drawing: labels stay next to their dots at any text scale.
    // Right-hand labels hang from their right edge so longer words grow inward.
    Widget label(double top, String text, {double? left, double? right}) =>
        Positioned(
          left: left,
          right: right,
          top: top,
          child: Text(text, style: style, textScaler: TextScaler.noScaling),
        );

    return ExcludeSemantics(
      child: SizedBox.fromSize(
        size: size,
        child: Stack(
          children: [
            Positioned(
              top: 4,
              child: CustomPaint(
                size: const Size(328, 382),
                painter: _KnotPainter(theme.colorScheme),
              ),
            ),
            label(0, l10n.knotWallet, left: 17),
            label(22, l10n.knotPocket, right: 20),
            label(372, l10n.knotBudget, left: 21),
            label(358, l10n.knotAsset, right: 24),
          ],
        ),
      ),
    );
  }
}

class _KnotPainter extends CustomPainter {
  const _KnotPainter(this.colors);

  final ColorScheme colors;

  static const _wallet = (
    Offset(5, 5),
    'M0 0L1.8 9.6L3.8 18.9L5.8 27.8L7.9 36.3L10.1 44.5L12.4 52.3L14.8 59.8L'
        '17.3 66.9L19.9 73.7L22.6 80.3L25.4 86.5L28.3 92.4L31.4 98L34.5 103.4L3'
        '7.7 108.4L41.1 113.3L44.6 117.8L48.1 122.2L51.8 126.3L55.6 130.2L59.6 '
        '133.8L63.6 137.3L67.8 140.6L72.1 143.6L76.5 146.5L81.1 149.3L85.8 151.'
        '9L90.6 154.3L95.5 156.6L100.6 158.7L105.8 160.8L111.2 162.7L116.7 164.'
        '5L122.3 166.2L128 167.8L133.9 169.4L140 170.9L146.2 172.3L152.5 173.7L'
        '159 175',
  );

  static const _pocket = (
    Offset(179, 27),
    'M144 0L142.2 10.9L140.3 21.4L138.3 31.5L136.3 41.1L134.2 50.3L132 59.2'
        'L129.8 67.6L127.5 75.7L125.1 83.4L122.6 90.8L120 97.8L117.3 104.5L114.'
        '6 110.9L111.8 116.9L108.8 122.7L105.8 128.1L102.7 133.3L99.5 138.2L96.'
        '2 142.9L92.8 147.3L89.2 151.4L85.6 155.3L81.9 159L78 162.5L74.1 165.8L'
        '70 168.9L65.8 171.8L61.5 174.6L57.1 177.2L52.6 179.6L47.9 181.9L43.1 1'
        '84.1L38.2 186.1L33.1 188.1L27.9 189.9L22.6 191.7L17.2 193.3L11.6 194.9'
        'L5.9 196.5L0 198',
  );

  static const _budget = (
    Offset(9, 150),
    'M0 227L1.8 214.5L3.7 202.5L5.6 190.9L7.7 179.9L9.8 169.3L12.1 159.2L14'
        '.4 149.5L16.9 140.2L19.4 131.3L22 122.9L24.8 114.8L27.6 107.2L30.6 99.'
        '9L33.6 92.9L36.8 86.3L40.1 80.1L43.4 74.2L46.9 68.5L50.5 63.2L54.2 58.'
        '2L58.1 53.4L62 48.9L66.1 44.7L70.3 40.7L74.6 36.9L79.1 33.4L83.6 30L88'
        '.3 26.9L93.1 23.9L98.1 21.1L103.2 18.5L108.4 16L113.7 13.6L119.2 11.4L'
        '124.8 9.3L130.6 7.3L136.5 5.4L142.5 3.5L148.7 1.7L155 0',
  );

  static const _asset = (
    Offset(149, 225),
    'M170 138L168.2 130.4L166.3 123.1L164.3 116.1L162.1 109.4L159.9 102.9L1'
        '57.5 96.8L155 90.9L152.4 85.2L149.6 79.8L146.8 74.7L143.8 69.8L140.7 6'
        '5.2L137.5 60.7L134.1 56.5L130.6 52.5L127 48.7L123.3 45.1L119.5 41.7L11'
        '5.5 38.4L111.3 35.4L107.1 32.5L102.7 29.7L98.2 27.2L93.5 24.7L88.7 22.'
        '4L83.8 20.3L78.8 18.2L73.6 16.3L68.2 14.5L62.7 12.8L57.1 11.2L51.4 9.7'
        'L45.4 8.3L39.4 6.9L33.2 5.6L26.9 4.4L20.4 3.3L13.7 2.1L6.9 1L0 0',
  );

  static const _knot = (
    Offset(123, 150),
    'M41 30L44.9 30.1L48.8 30.6L52.6 31.3L56.3 32.3L59.9 33.5L63.3 35L66.4 '
        '36.7L69.4 38.6L72.1 40.7L74.5 43L76.6 45.4L78.3 47.9L79.8 50.4L80.9 53'
        'L81.6 55.6L82 58.2L82 60.7L81.7 63.1L81 65.4L80 67.5L78.6 69.4L77 71.2'
        'L75.1 72.7L72.9 73.9L70.5 74.9L67.9 75.5L65.1 75.9L62.2 75.9L59.1 75.6'
        'L56 75L52.8 74.1L49.7 72.8L46.5 71.2L43.5 69.3L40.5 67.1L37.6 64.6L34.'
        '9 61.9L32.4 59L30.1 55.8L28 52.5L26.2 49L24.6 45.5L23.3 41.8L22.3 38.1'
        'L21.6 34.4L21.2 30.7L21.1 27.1L21.3 23.6L21.8 20.2L22.5 17L23.5 14L24.'
        '8 11.2L26.3 8.7L28 6.5L29.9 4.5L31.9 2.9L34.1 1.7L36.3 0.7L38.6 0.2L41'
        ' 0L43.4 0.2L45.7 0.7L47.9 1.7L50.1 2.9L52.1 4.5L54 6.5L55.7 8.7L57.2 1'
        '1.2L58.5 14L59.5 17L60.2 20.2L60.7 23.6L60.9 27.1L60.8 30.7L60.4 34.4L'
        '59.7 38.1L58.7 41.8L57.4 45.5L55.8 49L54 52.5L51.9 55.8L49.6 59L47.1 6'
        '1.9L44.4 64.6L41.5 67.1L38.5 69.3L35.5 71.2L32.3 72.8L29.2 74.1L26 75L'
        '22.9 75.6L19.8 75.9L16.9 75.9L14.1 75.5L11.5 74.9L9.1 73.9L6.9 72.7L5 '
        '71.2L3.4 69.4L2 67.5L1 65.4L0.3 63.1L0 60.7L0 58.2L0.4 55.6L1.1 53L2.2'
        ' 50.4L3.7 47.9L5.4 45.4L7.5 43L9.9 40.7L12.6 38.6L15.6 36.7L18.7 35L22'
        '.1 33.5L25.7 32.3L29.4 31.3L33.2 30.6L37.1 30.1L41 30Z',
  );

  /// Reads the absolute M, L, C and Z commands the export uses.
  static Path _parse((Offset, String) data) {
    final path = Path();
    for (final command in RegExp('([MLCZ])([^MLCZ]*)').allMatches(data.$2)) {
      final n = [
        for (final number in RegExp(r'-?[\d.]+').allMatches(command[2]!))
          double.parse(number[0]!),
      ];
      switch (command[1]) {
        case 'M':
          path.moveTo(n[0], n[1]);
        case 'L':
          path.lineTo(n[0], n[1]);
        case 'C':
          path.cubicTo(n[0], n[1], n[2], n[3], n[4], n[5]);
        default:
          path.close();
      }
    }
    return path.shift(data.$1);
  }

  @override
  void paint(Canvas canvas, Size size) {
    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final (data, color) in [
      (_wallet, colors.onSurface),
      (_pocket, colors.primary),
      (_budget, Palet.amethyst300),
      (_asset, colors.onSurfaceVariant),
    ]) {
      final path = _parse(data);
      canvas.drawPath(path, stroke(color, 3));
      // Each thread starts at the centre of its dot.
      final start = path.computeMetrics().first.getTangentForOffset(0)!;
      canvas.drawCircle(start.position, 5, Paint()..color = color);
    }
    canvas.drawPath(_parse(_knot), stroke(colors.primary, 4));
  }

  @override
  bool shouldRepaint(_KnotPainter old) => old.colors != colors;
}
