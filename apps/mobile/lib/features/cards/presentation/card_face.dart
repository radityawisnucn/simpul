import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/design/motion.dart';
import '../../../core/design/scrim.dart';
import '../../../core/design/tokens.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/member_card.dart';

/// Top to bottom of a card face.
(Color, Color) cardGradientOf(Color base) => (
  Color.lerp(base, Palet.putih, 0.08)!,
  Color.lerp(base, Palet.tinta, 0.45)!,
);

/// WCAG contrast ratio of two opaque colours.
double contrastRatio(Color a, Color b) {
  final (hi, lo) = a.computeLuminance() >= b.computeLuminance()
      ? (a, b)
      : (b, a);
  return (hi.computeLuminance() + 0.05) / (lo.computeLuminance() + 0.05);
}

/// White or near-black text, whichever reads better on [ground]. The header
/// of a face sits on the lighter end of the gradient.
Color cardInk(Color ground) =>
    contrastRatio(Palet.putih, ground) >= contrastRatio(Palet.tinta, ground)
    ? Palet.putih
    : Palet.tinta;

/// Two letters: the initials of two words, or the first two letters.
String monogram(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  if (words.isEmpty) return '';
  final letters = words.length > 1
      ? words.take(2).map((w) => w.characters.first).join()
      : words.first.characters.take(2).toString();
  return letters.toUpperCase();
}

ButtonStyle cardsRoundButtonStyle(BuildContext context) {
  final colors = Theme.of(context).colorScheme;
  return IconButton.styleFrom(
    fixedSize: const Size.square(44),
    backgroundColor: colors.surface,
    foregroundColor: colors.onSurface,
  );
}

/// What a face needs; a form preview has no card yet.
typedef FaceData = ({
  String name,
  String? note,
  String lastFour,
  bool favorite,
  Color color,
  CardDesign design,
});

FaceData faceOf(MemberCard c) => (
  name: c.name,
  note: c.note,
  lastFour: c.lastFour,
  favorite: c.favorite,
  color: c.color,
  design: c.design,
);

/// A card: gradient, pattern, monogram, name, note and the masked number.
/// [child] sits under the header, e.g. the code on the detail screen.
class CardFace extends StatelessWidget {
  const CardFace({
    super.key,
    required this.data,
    this.child,
    this.minHeight = 0,
    this.stacked = false,
    this.radius = const BorderRadius.all(Radius.circular(22)),
  });

  final FaceData data;
  final Widget? child;
  final double minHeight;

  /// Lies on top of another card.
  final bool stacked;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final (from, to) = cardGradientOf(data.color);
    final ink = TextStyle(color: cardInk(from));
    final masked = '${data.favorite ? '★ ' : ''}••••${data.lastFour}';
    final ends = l10n.cardsEndsIn(data.lastFour);
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [from, to],
        ),
        borderRadius: radius,
        border: Border.all(color: ink.color!.withValues(alpha: 0.1)),
        boxShadow: [
          if (stacked)
            const BoxShadow(
              color: cardShade,
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: PatternPainter(data.design, ink.color!),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // The number drops to its own line when it does not fit.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 10,
                      children: [
                        ExcludeSemantics(
                          child: CircleAvatar(
                            radius: 16,
                            backgroundColor: Palet.putih,
                            child: Text(
                              monogram(data.name),
                              textScaler: TextScaler.noScaling,
                              style: text.labelMedium!.copyWith(
                                color: Palet.amethyst800,
                              ),
                            ),
                          ),
                        ),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleMedium!.merge(ink),
                              ),
                              if (data.note != null)
                                Text(
                                  data.note!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.labelMedium!.merge(ink),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Semantics(
                      label: data.favorite
                          ? '${l10n.cardsFavorite}, $ends'
                          : ends,
                      excludeSemantics: true,
                      child: Text(masked, style: text.labelMedium!.merge(ink)),
                    ),
                  ],
                ),
                ?child,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Rings, waves and squares in a light tint over the gradient.
class PatternPainter extends CustomPainter {
  const PatternPainter(this.design, this.tone);

  final CardDesign design;
  final Color tone;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = tone.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;
    final s = math.min(size.width, size.height);
    switch (design) {
      case CardDesign.plain:
        break;
      case CardDesign.rings:
        canvas.drawCircle(
          Offset(size.width * 0.9, size.height * 0.1),
          s * 0.6,
          paint,
        );
        canvas.drawCircle(
          Offset(size.width * 0.72, size.height * 0.95),
          s * 0.4,
          paint,
        );
      case CardDesign.waves:
        paint.strokeWidth = 3;
        for (var k = 0; k < 4; k++) {
          final y = size.height * (0.45 + 0.14 * k);
          final path = Path()..moveTo(0, y);
          for (var x = 0.0; x < size.width; x += size.width / 4) {
            final w = size.width / 4;
            path.relativeCubicTo(w / 3, -s * 0.18, 2 * w / 3, s * 0.18, w, 0);
          }
          canvas.drawPath(path, paint);
        }
      case CardDesign.squares:
        paint.strokeWidth = 10;
        for (final (cx, cy, half) in [
          (size.width * 0.88, size.height * 0.15, s * 0.4),
          (size.width * 0.7, size.height * 0.9, s * 0.28),
        ]) {
          canvas
            ..save()
            ..translate(cx, cy)
            ..rotate(math.pi / 8)
            ..drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(
                  center: Offset.zero,
                  width: half * 2,
                  height: half * 2,
                ),
                Radius.circular(half * 0.25),
              ),
              paint,
            )
            ..restore();
        }
    }
  }

  @override
  bool shouldRepaint(PatternPainter old) =>
      old.design != design || old.tone != tone;
}

typedef StackedCard = ({String id, MemberCard card, VoidCallback onTap});

/// Cards on top of each other; the last one lies in front, at full height.
class CardStack extends StatelessWidget {
  const CardStack({super.key, required this.cards, this.frontHeight = 180});

  final List<StackedCard> cards;

  /// Of the last one, which lies whole.
  final double frontHeight;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [for (var i = 0; i < cards.length; i++) _layer(i)],
  );

  Widget _layer(int i) {
    final item = cards[i];
    final front = i == cards.length - 1;
    final radius = BorderRadius.vertical(
      top: const Radius.circular(22),
      bottom: Radius.circular(front ? 22 : 0),
    );
    return Stack(
      children: [
        // The card above shows behind this one's round corners.
        if (i > 0)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 22,
            child: ColoredBox(
              color: cardGradientOf(cards[i - 1].card.color).$2,
            ),
          ),
        MergeSemantics(
          child: Semantics(
            identifier: item.id,
            button: true,
            child: PressScale(
              child: Stack(
                children: [
                  CardFace(
                    data: faceOf(item.card),
                    stacked: i > 0,
                    minHeight: front ? frontHeight : 64,
                    radius: radius,
                  ),
                  // On top of the face, so focus and ripple show.
                  Positioned.fill(
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(borderRadius: radius, onTap: item.onTap),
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
