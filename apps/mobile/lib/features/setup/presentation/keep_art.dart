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

/// The ground of the pictures of Welcome and of the last step: rounded, in the
/// colours of the brand, with the knot large in a corner. [children] are placed
/// on 360 by 340 and scaled; some of the top and bottom is cut off.
class ArtPanel extends StatelessWidget {
  const ArtPanel({
    super.key,
    required this.children,
    this.from = Palet.amethyst400,
    this.to = Palet.amethyst200,
    this.right = false,
  });

  final List<Widget> children;
  final Color from;
  final Color to;

  /// The large knot is in the right corner.
  final bool right;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(36),
    child: AspectRatio(
      aspectRatio: 1.16,
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: 360,
          height: 340,
          child: MediaQuery.withNoTextScaling(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [from, to],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: right ? null : -46,
                  right: right ? -46 : null,
                  bottom: -52,
                  child: _Knot(size: 210, color: Color.lerp(from, to, 0.5)!),
                ),
                ...children,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// The picture over Welcome and over the last step of setup (ADR-0069,
/// ADR-0072): the logo, the app that comes up with [draft] in it, and cards
/// that land around it. Decorative; on the last step all of
/// it can be read on the review.
class KeepArt extends StatelessWidget {
  const KeepArt({
    super.key,
    required this.draft,
    this.t = kAlwaysCompleteAnimation,
    this.logo,
  });

  /// Set when the logo flies in from the splash (ADR-0074): it marks where to,
  /// and the picture draws its own from [landed] on.
  final GlobalKey? logo;
  static const landed = 0.36;

  final SetupDraft draft;

  /// 0 to 1; without it the picture is as it ends.
  final Animation<double> t;

  static double _part(double v, double from, double to, Curve curve) =>
      curve.transform(((v - from) / (to - from)).clamp(0.0, 1.0));

  /// [child] settles in between [from] and [to].
  Widget _lands(double from, double to, Widget child) => AnimatedBuilder(
    animation: t,
    builder: (context, child) {
      final v = _part(t.value, from, to, Curves.easeOutBack);
      return Opacity(
        opacity: v.clamp(0, 1),
        child: Transform.scale(scale: 0.6 + 0.4 * v, child: child),
      );
    },
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: ArtPanel(
        children: [
          // The logo, in the middle first, then over to make room
          // for the name.
          Positioned(
            left: 150,
            top: 27,
            child: SizedBox(key: logo, width: 60, height: 50),
          ),
          Positioned.fill(
            child: AnimatedBuilder(
              animation: t,
              builder: (context, name) {
                final aside = _part(
                  t.value,
                  landed + 0.04,
                  landed + 0.18,
                  Curves.easeInOutCubic,
                );
                final here = logo == null
                    ? _part(t.value, 0, 0.15, Curves.easeOut)
                    : t.value < landed
                    ? 0.0
                    : 1.0;
                return Stack(
                  children: [
                    Positioned.fill(
                      child: Opacity(
                        opacity: here,
                        child: CustomPaint(
                          painter: KnotPainter(
                            Palet.putih,
                            at: Offset(180 - 54 * aside, 52 - 8 * aside),
                            width: 60 - 16 * aside,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 156,
                      top: 28,
                      child: Opacity(opacity: aside, child: name),
                    ),
                  ],
                );
              },
              child: Text(
                l10n.appTitle,
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall!.copyWith(color: Palet.putih),
              ),
            ),
          ),
          Positioned(
            top: 88,
            left: 60,
            right: 60,
            bottom: -48,
            child: AnimatedBuilder(
              animation: t,
              builder: (context, child) => FractionalTranslation(
                translation: Offset(
                  0,
                  1 - _part(t.value, 0.4, 0.78, Curves.easeOutCubic),
                ),
                child: child,
              ),
              child: _Phone(draft: draft),
            ),
          ),
          for (final (i, (art, x, y, turn, zoom)) in const [
            (CardArt.goal, 46.0, 124.0, 0.14, 0.72),
            (CardArt.member, 52.0, 256.0, -0.2, 1.05),
            (CardArt.asset, 306.0, 232.0, 0.16, 0.95),
          ].indexed)
            Positioned(
              left: x,
              top: y,
              child: _lands(
                0.6 + 0.08 * i,
                0.8 + 0.08 * i,
                CustomPaint(painter: StickerCard(art, colors, turn, zoom)),
              ),
            ),
          Positioned(
            right: 24,
            top: 70,
            child: _lands(
              0.8,
              1,
              const CustomPaint(size: Size.square(72), painter: _Sticker()),
            ),
          ),
        ],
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
      CustomPaint(size: Size.square(size), painter: KnotPainter(color));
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

/// The logo around [at] and [width] wide; as large as it can be without them.
class KnotPainter extends CustomPainter {
  const KnotPainter(this.color, {this.at, this.width});

  final Color color;
  final Offset? at;
  final double? width;

  @override
  void paint(Canvas canvas, Size size) => _paintKnot(
    canvas,
    at ?? size.center(Offset.zero),
    width ?? size.width,
    color,
  );

  @override
  bool shouldRepaint(KnotPainter old) =>
      old.color != color || old.at != at || old.width != width;
}

/// A [CardArt] with a white rim, turned and scaled.
class StickerCard extends CustomPainter {
  const StickerCard(this.art, this.colors, this.turn, this.zoom);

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
  bool shouldRepaint(StickerCard old) => old.art != art || old.colors != colors;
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
