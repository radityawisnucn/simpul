import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/design/knot_art.dart';
import '../../../core/design/svg_path.dart';
import '../../../core/design/tokens.dart';

/// The splash (ADR-0068): what money is kept in goes round as cards, comes
/// together as one card, and that ties itself into the knot. [t] is 0 to 1.
/// `web/index.html` draws the same with the same figures.
///
/// Only fills and strokes: no layer, blur or shadow, so a phone that is still
/// starting up keeps its frame rate.
class CardsArt extends CustomPainter {
  CardsArt(this.t, this.colors, this.page, {Color? knot, this.above = 40})
    : knot = knot ?? colors.primary,
      super(repaint: t);

  final Animation<double> t;
  final ColorScheme colors;

  /// What the cards at the back fade into.
  final Color page;

  /// What the cards become.
  final Color knot;

  /// The knot ends this far above the middle of the page.
  final double above;

  /// Where the knot ends on a page of [size], and how wide.
  static Offset endOn(Size size) => size.center(const Offset(0, -40));
  static const endWidth = 91 * 1.35;
  static const _reach = Offset(116, 34);

  /// How far the ring turns, in radians.
  static const _turn = 1.6 * math.pi;

  static final Path _knot = svgPath(
    KnotPaths.knot.$2,
  ).shift(const Offset(-41, -38));

  static double _part(double v, double from, double to, Curve curve) =>
      curve.transform(((v - from) / (to - from)).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2 - above);
    final together = _part(v, 0.44, 0.64, Curves.easeInOutCubic);
    if (together < 1) {
      _ring(canvas, v, together);
    } else {
      _tie(canvas, v);
    }
    canvas.restore();
  }

  void _ring(Canvas canvas, double v, double together) {
    final turned = _turn * _part(v, 0, 0.64, Curves.easeOutSine);
    final cards = [
      for (final (i, face) in CardArt.values.indexed)
        (face, i, i * 2 * math.pi / CardArt.values.length + turned),
    ]..sort((a, b) => math.sin(a.$3).compareTo(math.sin(b.$3)));
    for (final (face, i, angle) in cards) {
      final here = _part(v, 0.02 * i, 0.02 * i + 0.12, Curves.easeOut);
      // 0 at the back of the ring, 1 in front.
      final near = (math.sin(angle) + 1) / 2;
      final far = (1 - near) * (1 - together);
      canvas
        ..save()
        ..translate(
          math.cos(angle) * _reach.dx * (1 - together),
          math.sin(angle) * _reach.dy * (1 - together),
        )
        ..rotate(0.16 * math.cos(angle) * (1 - together))
        ..scale((1 - 0.42 * far) * (0.7 + 0.3 * here));
      face.paint(
        canvas,
        colors,
        shown: here,
        haze: 0.45 * far,
        page: page,
        together: together,
        into: knot,
      );
      canvas.restore();
    }
  }

  void _tie(Canvas canvas, double v) {
    // The card draws in as the thread comes out of it.
    final gone = _part(v, 0.64, 0.8, Curves.easeInCubic);
    if (gone < 1) {
      final size = CardArt.size * (1 - gone);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: size.width,
            height: size.height,
          ),
          Radius.circular(10 + 19 * gone),
        ),
        Paint()..color = knot,
      );
    }
    final tied = _part(v, 0.66, 0.84, Curves.easeInOut);
    if (tied == 0) return;
    canvas.scale(1.35 * (0.6 + 0.4 * _part(v, 0.7, 0.94, Curves.easeOutBack)));
    final line = Paint()
      ..color = knot
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final m in _knot.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * tied), line);
    }
  }

  @override
  bool shouldRepaint(CardsArt old) =>
      old.colors != colors || old.page != page || old.knot != knot;
}

/// What is on the cards: a debit card, an e-wallet, a member card, an asset, a
/// goal and cash. Marks are drawn from the middle of the card.
enum CardArt {
  debit(
    'M-34 16L-8 16',
    'M-34 -10L-18 -10L-18 3L-34 3ZM20 -15C23.3 -15 26 -12.3 26 -9C26 -5.7'
        ' 23.3 -3 20 -3C16.7 -3 14 -5.7 14 -9C14 -12.3 16.7 -15 20 -15ZM29 '
        '-15C32.3 -15 35 -12.3 35 -9C35 -5.7 32.3 -3 29 -3C25.7 -3 23 -5.7 23'
        ' -9C23 -12.3 25.7 -15 29 -15Z',
  ),
  ewallet(
    'M-34 16L-12 16M14 -8C19 -4 19 4 14 8M21 -14C30 -6 30 6 21 14',
    'M6 -4C8.2 -4 10 -2.2 10 0C10 2.2 8.2 4 6 4C3.8 4 2 2.2 2 0C2 -2.2 '
        '3.8 -4 6 -4Z',
  ),
  member(
    'M-32 -13L-6 -13',
    'M-34 0L-31 0L-31 18L-34 18ZM-28 0L-24 0L-24 18L-28 18ZM-21 0L-19 '
        '0L-19 18L-21 18ZM-15 0L-10 0L-10 18L-15 18ZM-6 0L-4 0L-4 18L-6 18ZM0'
        ' 0L4 0L4 18L0 18ZM8 0L10 0L10 18L8 18ZM14 0L19 0L19 18L14 18ZM23 '
        '0L25 0L25 18L23 18ZM29 0L33 0L33 18L29 18Z',
  ),
  asset('M-32 14L-14 0L-2 8L18 -14M6 -14L18 -14L18 -2', ''),
  goal('M-8 18L-8 -17M-8 -16L16 -16L10 -8L16 0L-8 0', ''),
  cash(
    'M0 -11C6.1 -11 11 -6.1 11 0C11 6.1 6.1 11 0 11C-6.1 11 -11 6.1 -11 '
        '0C-11 -6.1 -6.1 -11 0 -11Z',
    'M-32 -18.5C-30.1 -18.5 -28.5 -16.9 -28.5 -15C-28.5 -13.1 -30.1 -11.5'
        ' -32 -11.5C-33.9 -11.5 -35.5 -13.1 -35.5 -15C-35.5 -16.9 -33.9 -18.5'
        ' -32 -18.5ZM32 11.5C33.9 11.5 35.5 13.1 35.5 15C35.5 16.9 33.9 18.5 '
        '32 18.5C30.1 18.5 28.5 16.9 28.5 15C28.5 13.1 30.1 11.5 32 11.5Z',
  );

  const CardArt(this._line, this._fill);

  final String _line;
  final String _fill;

  Path get line => svgPath(_line);
  Path get fill => svgPath(_fill);

  static const size = Size(92, 58);

  /// Draws the card around the origin. [together] turns it into a plain one
  /// in the colour [into], [haze] lets it fade into [page].
  void paint(
    Canvas canvas,
    ColorScheme colors, {
    double shown = 1,
    double haze = 0,
    Color page = Palet.putih,
    double together = 0,
    Color? into,
  }) {
    final (ground, ink) = this.colors(colors);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: size.width,
          height: size.height,
        ),
        const Radius.circular(10),
      ),
      Paint()
        ..color = Color.lerp(
          Color.lerp(ground, into ?? colors.primary, together),
          page,
          haze,
        )!.withValues(alpha: shown),
    );
    // The marks go before the cards lie on each other.
    final marks = shown * (1 - together * 2).clamp(0.0, 1.0);
    if (marks == 0) return;
    final color = ink.withValues(alpha: marks);
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(fill, Paint()..color = color);
  }

  /// Ground and marks.
  (Color, Color) colors(ColorScheme scheme) => switch (this) {
    debit => (scheme.primary, Palet.putih),
    ewallet => (Palet.dataLangit, Palet.putih),
    member => (Palet.amethyst200, Palet.tinta),
    asset => (Palet.dataBatuBiru, Palet.putih),
    goal => (Palet.dataPlum, Palet.putih),
    cash => (Palet.dataNila, Palet.putih),
  };
}
