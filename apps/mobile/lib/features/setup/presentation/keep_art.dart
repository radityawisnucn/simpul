import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/design/knot_art.dart';
import '../../../core/design/svg_path.dart';
import '../../../core/design/tokens.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../welcome/presentation/cards_art.dart';
import '../domain/institutions.dart';
import '../domain/money.dart';
import '../domain/setup_draft.dart';
import 'wallet_card.dart';

/// The picture over the last step (ADR-0069): the app with what was just
/// filled in, and cards, a knot and a coin floating around it. Decorative; all
/// of it can be read on the review.
class KeepArt extends StatelessWidget {
  const KeepArt({super.key, required this.draft});

  final SetupDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: AspectRatio(
          aspectRatio: 1.06,
          // Drawn at one size and scaled: the pieces keep their places.
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: 360,
              height: 340,
              child: MediaQuery.withNoTextScaling(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Palet.amethyst400, Palet.amethyst200],
                          ),
                        ),
                      ),
                    ),
                    const Positioned(
                      left: -46,
                      bottom: -52,
                      child: _Knot(size: 210, color: Palet.amethyst300),
                    ),
                    Positioned(
                      top: 22,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 10,
                        children: [
                          const _Knot(size: 30, color: Palet.putih),
                          Text(
                            l10n.appTitle,
                            style: Theme.of(context).textTheme.headlineSmall!
                                .copyWith(color: Palet.putih),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 80,
                      left: 60,
                      right: 60,
                      bottom: -40,
                      child: _Phone(draft: draft),
                    ),
                    for (final (art, x, y, turn, zoom) in const [
                      (CardArt.member, 52.0, 250.0, -0.2, 1.05),
                      (CardArt.asset, 306.0, 226.0, 0.16, 0.95),
                      (CardArt.goal, 46.0, 116.0, 0.14, 0.72),
                    ])
                      Positioned(
                        left: x,
                        top: y,
                        child: CustomPaint(
                          painter: _CardPainter(art, colors, turn, zoom),
                        ),
                      ),
                    const Positioned(
                      right: 24,
                      top: 62,
                      child: CustomPaint(
                        size: Size.square(72),
                        painter: _Sticker(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The logo in one colour.
class _Knot extends StatelessWidget {
  const _Knot({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _KnotPainter(color));
}

void _paintKnot(Canvas canvas, Offset middle, double width, Color color) {
  canvas
    ..save()
    ..translate(middle.dx, middle.dy)
    ..scale(width / 91)
    ..translate(-41, -38)
    ..drawPath(
      svgPath(KnotPaths.knot.$2),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeJoin = StrokeJoin.round,
    )
    ..restore();
}

class _KnotPainter extends CustomPainter {
  const _KnotPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      _paintKnot(canvas, size.center(Offset.zero), size.width, color);

  @override
  bool shouldRepaint(_KnotPainter old) => old.color != color;
}

class _CardPainter extends CustomPainter {
  const _CardPainter(this.art, this.colors, this.turn, this.zoom);

  final CardArt art;
  final ColorScheme colors;
  final double turn;
  final double zoom;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..rotate(turn)
      ..scale(zoom);
    // A white rim, like a sticker.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: CardArt.size.width + 8,
          height: CardArt.size.height + 8,
        ),
        const Radius.circular(14),
      ),
      Paint()..color = Palet.putih,
    );
    art.paint(canvas, colors);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CardPainter old) =>
      old.art != art || old.colors != colors;
}

/// A scalloped badge with the knot on it.
class _Sticker extends CustomPainter {
  const _Sticker();

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.center(Offset.zero);
    final r = size.width / 2;
    const waves = 18;
    final edge = Path();
    for (var i = 0; i <= 180; i++) {
      final a = i * 2 * math.pi / 180;
      final at =
          mid +
          Offset(math.cos(a), math.sin(a)) *
              (r * (0.95 + 0.05 * math.cos(a * waves)));
      i == 0 ? edge.moveTo(at.dx, at.dy) : edge.lineTo(at.dx, at.dy);
    }
    canvas.drawPath(edge..close(), Paint()..color = Palet.putih);
    _paintKnot(canvas, mid, size.width * 0.56, Palet.amethyst500);
  }

  @override
  bool shouldRepaint(_Sticker old) => false;
}

/// The top of a phone with the total and the first Wallets of [draft]. Always
/// light: it is a picture of the app, not a part of it.
class _Phone extends StatelessWidget {
  const _Phone({required this.draft});

  final SetupDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final small = text.bodySmall!.copyWith(color: Warna.textSub);
    final ink = text.labelLarge!.copyWith(color: Warna.text);
    String money(int minor, String currency) =>
        exactMoney(minor, currency, l10n.localeName);
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: const BoxDecoration(
        color: Palet.tinta,
        borderRadius: BorderRadius.vertical(top: Radius.circular(38)),
      ),
      child: Container(
        clipBehavior: Clip.antiAlias,
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
        decoration: const BoxDecoration(
          color: Warna.bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxHeight: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 64,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Palet.tinta,
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.totalBalance,
                textAlign: TextAlign.center,
                style: small,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  money(draft.totalMinor(draft.currency), draft.currency),
                  style: text.headlineSmall!.copyWith(color: Warna.text),
                ),
              ),
              const SizedBox(height: 14),
              for (final w in draft.wallets.take(3))
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Warna.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    spacing: 8,
                    children: [
                      WalletSwatch(
                        institutionFor(w.institutionCode),
                        design: w.design,
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          w.institutionName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ink,
                        ),
                      ),
                      Flexible(
                        flex: 3,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            money(w.balanceMinor, w.currency),
                            style: ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
