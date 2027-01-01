import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/domain/money.dart';
import '../../setup/presentation/keep_art.dart';
import '../../setup/presentation/wallet_card.dart';
import '../../wealth/domain/asset.dart' show formatPercent;
import 'cards_art.dart';

// What Simpul is for, one picture each (ADR-0074), on the ground of the first
// one. Pictures of the app are light in dark mode too, like a photo of it.

/// 0 before [from], 1 after [to] on the picture's 0..1 clock, eased by [curve].
double _span(
  Animation<double> t,
  double from,
  double to, [
  Curve curve = Curves.easeOutCubic,
]) => curve.transform(((t.value - from) / (to - from)).clamp(0.0, 1.0));

Institution _skin(String code) =>
    institutions.firstWhere((i) => i.code == code);

/// Fades in while it comes up by [rise], and grows out of [scale].
class _Lands extends StatelessWidget {
  const _Lands(
    this.t,
    this.from,
    this.to, {
    this.rise = 24,
    this.scale = 1,
    required this.child,
  });

  final Animation<double> t;
  final double from;
  final double to;
  final double rise;
  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: t,
    builder: (context, child) {
      final v = _span(t, from, to);
      final grown = scale == 1
          ? 1.0
          : scale + (1 - scale) * _span(t, from, to, Curves.easeOutBack);
      return Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, rise * (1 - v)),
          child: Transform.scale(scale: grown, child: child),
        ),
      );
    },
    child: child,
  );
}

TextStyle _words(BuildContext context, {double size = 14, Color? color}) =>
    Theme.of(context).textTheme.labelLarge!.copyWith(
      fontSize: size,
      color: color ?? Warna.text,
      height: 1.25,
    );

/// A piece of the app.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.child, this.padding = 16, this.radius = 22});

  final Widget child;
  final double padding;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: Warna.surface,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: const [
        BoxShadow(
          color: Color(0x24160A41),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: child,
  );
}

class _Mark extends StatelessWidget {
  const _Mark(this.icon, this.color);

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 34,
    height: 34,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(11),
    ),
    child: Icon(icon, size: 18, color: color),
  );
}

/// The banks on the cards picture, back to front.
const introBanks = ['mandiri', 'bni', 'bca'];

/// Every account in one place: cards fan out and add up to one figure.
class IntroCardsArt extends StatelessWidget {
  const IntroCardsArt({super.key, required this.t});

  final Animation<double> t;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget card(String code, double left, double top, double angle, int i) =>
        Positioned(
          left: left,
          top: top,
          width: 214,
          child: AnimatedBuilder(
            animation: t,
            builder: (context, child) {
              final v = _span(t, 0.08 * i, 0.08 * i + 0.45);
              return Opacity(
                // Fast: two cards half faded on each other look muddy.
                opacity: (v * 3).clamp(0, 1),
                child: Transform.translate(
                  offset: Offset(0, 70 * (1 - v)),
                  child: Transform.rotate(angle: angle * v, child: child),
                ),
              );
            },
            child: WalletCard(skin: _skin(code), title: _skin(code).name),
          ),
        );
    return ArtPanel(
      from: Palet.dataNila,
      to: Palet.amethyst200,
      right: true,
      children: [
        card(introBanks[0], 26, 34, -0.13, 0),
        card(introBanks[1], 118, 66, 0.1, 1),
        card(introBanks[2], 66, 112, -0.03, 2),
        Positioned(
          left: 40,
          right: 40,
          bottom: 34,
          child: _Lands(
            t,
            0.5,
            0.8,
            child: _Sheet(
              padding: 14,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.totalBalance,
                      style: _words(context, color: Warna.textSub),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: t,
                    builder: (context, _) => Text(
                      exactMoney(
                        (29800 * _span(t, 0.55, 1)).round() * 1000,
                        'IDR',
                        l10n.localeName,
                      ),
                      style: _words(context, size: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// What may still be spent: the balance divides over Budgets, and what is left
/// counts up as Dana Bebas.
class IntroBudgetsArt extends StatelessWidget {
  const IntroBudgetsArt({super.key, required this.t});

  final Animation<double> t;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = [
      (Icons.restaurant, l10n.introBudgetFood, 0.34, Palet.dataPlum),
      (
        Icons.directions_car_outlined,
        l10n.introBudgetTransport,
        0.2,
        Palet.dataLangit,
      ),
      (
        Icons.receipt_long_outlined,
        l10n.introBudgetBills,
        0.16,
        Palet.dataBatuBiru,
      ),
    ];
    return ArtPanel(
      from: Palet.amethyst600,
      to: Palet.amethyst300,
      children: [
        Positioned(
          left: 38,
          right: 38,
          top: 34,
          child: _Lands(
            t,
            0,
            0.3,
            child: _Sheet(
              padding: 20,
              radius: 28,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.freeFunds,
                    textAlign: TextAlign.center,
                    style: _words(context, color: Warna.textSub),
                  ),
                  AnimatedBuilder(
                    animation: t,
                    builder: (context, _) => Text(
                      exactMoney(
                        (2400 * _span(t, 0.3, 0.9)).round() * 1000,
                        'IDR',
                        l10n.localeName,
                      ),
                      textAlign: TextAlign.center,
                      style: _words(context, size: 30),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // The whole balance; what no Budget takes stays purple.
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: SizedBox(
                      height: 12,
                      child: ColoredBox(
                        color: Palet.amethyst500,
                        child: AnimatedBuilder(
                          animation: t,
                          builder: (context, _) => Row(
                            children: [
                              for (final (i, (_, _, share, color))
                                  in rows.indexed)
                                SizedBox(
                                  width:
                                      244 *
                                      share *
                                      _span(t, 0.3 + 0.12 * i, 0.6 + 0.12 * i),
                                  height: 12,
                                  child: ColoredBox(color: color),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final (i, (icon, name, share, color)) in rows.indexed)
                    _Lands(
                      t,
                      0.3 + 0.12 * i,
                      0.55 + 0.12 * i,
                      rise: 10,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          spacing: 12,
                          children: [
                            _Mark(icon, color),
                            Expanded(child: Text(name, style: _words(context))),
                            Text(
                              exactMoney(
                                (share * 8000).round() * 1000,
                                'IDR',
                                l10n.localeName,
                              ),
                              style: _words(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// One sentence, typed or said, becomes a transaction.
class IntroRecordArt extends StatelessWidget {
  const IntroRecordArt({super.key, required this.t});

  final Animation<double> t;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final line = l10n.introQuickLine;
    return ArtPanel(
      from: Palet.dataPlum,
      to: Palet.amethyst100,
      right: true,
      children: [
        Positioned(
          left: 30,
          right: 30,
          top: 44,
          child: _Lands(
            t,
            0,
            0.18,
            child: _Sheet(
              padding: 10,
              radius: 32,
              child: Row(
                spacing: 10,
                children: [
                  const SizedBox(width: 4),
                  Expanded(
                    child: AnimatedBuilder(
                      animation: t,
                      builder: (context, _) => Text(
                        line.substring(
                          0,
                          (line.length * _span(t, 0.15, 0.5, Curves.linear))
                              .round(),
                        ),
                        maxLines: 1,
                        style: _words(context, size: 16),
                      ),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: t,
                    builder: (context, child) {
                      // Three breaths while it listens.
                      final on = t.value > 0.15 && t.value < 0.5;
                      final beat = on
                          ? math
                                .sin((t.value - 0.15) / 0.35 * 3 * math.pi)
                                .abs()
                          : 0.0;
                      return Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Palet.amethyst500,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Palet.amethyst300.withValues(alpha: 0.5),
                              spreadRadius: 9 * beat,
                            ),
                          ],
                        ),
                        child: child,
                      );
                    },
                    child: const Icon(Icons.mic, size: 22, color: Palet.putih),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 52,
          right: 52,
          top: 132,
          child: _Lands(
            t,
            0.54,
            0.78,
            rise: -34,
            scale: 0.8,
            child: _Sheet(
              radius: 26,
              child: Column(
                spacing: 12,
                children: [
                  const _Mark(Icons.local_cafe_outlined, Palet.dataPlum),
                  Text(
                    exactMoney(25000, 'IDR', l10n.localeName),
                    style: _words(context, size: 28),
                  ),
                  FittedBox(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        for (final (i, label) in [
                          'GoPay',
                          l10n.introBudgetFood,
                          l10n.activityToday,
                        ].indexed)
                          _Lands(
                            t,
                            0.66 + 0.06 * i,
                            0.82 + 0.06 * i,
                            rise: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Warna.chip,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                label,
                                style: _words(context, size: 13),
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
        ),
        Positioned(
          right: 36,
          top: 118,
          child: _Lands(
            t,
            0.84,
            1,
            rise: 0,
            scale: 0.3,
            child: const CircleAvatar(
              radius: 19,
              backgroundColor: Palet.tinta,
              child: Icon(Icons.check, size: 21, color: Palet.putih),
            ),
          ),
        ),
      ],
    );
  }
}

/// What the money is for: a goal that fills up, an asset that follows the
/// market and a bill that is seen in time.
class IntroGrowthArt extends StatelessWidget {
  const IntroGrowthArt({super.key, required this.t});

  final Animation<double> t;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const soft = Color(0xD1FFFFFF);
    return ArtPanel(
      from: Palet.dataLangit,
      to: Palet.amethyst100,
      children: [
        Positioned(
          left: 24,
          top: 36,
          width: 172,
          child: _Lands(
            t,
            0,
            0.3,
            child: Transform.rotate(
              angle: -0.06,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Palet.amethyst500,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.flight_takeoff,
                      size: 46,
                      color: Palet.putih,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.setupGoalHoliday,
                      textAlign: TextAlign.center,
                      style: _words(context, size: 20, color: Palet.putih),
                    ),
                    AnimatedBuilder(
                      animation: t,
                      builder: (context, _) {
                        final share = 0.62 * _span(t, 0.25, 0.8);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 8,
                          children: [
                            Text(
                              '${(share * 100).round()}%',
                              textAlign: TextAlign.center,
                              style: _words(context, color: soft),
                            ),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: LinearProgressIndicator(
                                value: share,
                                minHeight: 10,
                                color: Palet.putih,
                                backgroundColor: Palet.amethyst300,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 22,
          top: 62,
          width: 158,
          child: _Lands(
            t,
            0.2,
            0.5,
            child: _Sheet(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text('Bitcoin', style: _words(context, size: 16)),
                  Text(
                    formatPercent(128, l10n.localeName),
                    style: _words(context, color: Palet.dataLangit),
                  ),
                  SizedBox(
                    height: 54,
                    width: double.infinity,
                    child: CustomPaint(painter: _Line(t)),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 76,
          right: 38,
          bottom: 36,
          child: _Lands(
            t,
            0.5,
            0.8,
            child: _Sheet(
              padding: 13,
              child: Row(
                spacing: 12,
                children: [
                  const _Mark(Icons.bolt, Palet.dataNila),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.introChipBill, style: _words(context)),
                        Text(
                          l10n.introChipBillDue,
                          style: _words(
                            context,
                            size: 12,
                            color: Warna.textSub,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _Lands(
                    t,
                    0.78,
                    0.98,
                    rise: 0,
                    scale: 0.3,
                    child: const CircleAvatar(
                      radius: 14,
                      backgroundColor: Palet.tinta,
                      child: Icon(
                        Icons.notifications_active_outlined,
                        size: 15,
                        color: Palet.putih,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 52,
          top: 262,
          child: _Lands(
            t,
            0.66,
            0.9,
            scale: 0.5,
            child: Builder(
              builder: (context) => CustomPaint(
                painter: StickerCard(
                  CardArt.cash,
                  Theme.of(context).colorScheme,
                  -0.2,
                  0.62,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A price over time, drawn from the left.
class _Line extends CustomPainter {
  _Line(this.t) : super(repaint: t);

  final Animation<double> t;

  static const _at = [0.72, 0.6, 0.68, 0.46, 0.52, 0.3, 0.36, 0.1];

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (final (i, y) in _at.indexed) {
      final p = Offset(
        size.width * i / (_at.length - 1),
        4 + (size.height - 8) * y,
      );
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    final v = _span(t, 0.4, 0.9, Curves.easeInOut);
    final line = Paint()
      ..color = Palet.dataLangit
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final m in path.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * v), line);
    }
  }

  @override
  bool shouldRepaint(_Line old) => false;
}
