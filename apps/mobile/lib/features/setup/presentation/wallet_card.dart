import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/motion.dart';
import '../../../core/design/knot_art.dart';
import '../../../core/design/smooth_change.dart';
import '../../../core/design/svg_path.dart';
import '../../../core/design/tokens.dart';
import '../domain/institutions.dart';
import '../domain/setup_draft.dart' show WalletType;
import 'card_art.dart';

/// Width over height of a bank card (ISO 7810).
const cardRatio = 1.586;

const _radius = Radius.circular(20);

/// "#RRGGBB" as a colour; null when it is not one.
Color? cardColor(String? hex) {
  final v = hex == null || hex.length != 7
      ? null
      : int.tryParse(hex.substring(1), radix: 16);
  return v == null ? null : Color(0xFF000000 | v);
}

/// One card: the bank's art when this build has it, else a plain card in the
/// brand colour with the bank's name. The only other text is the balance.
class WalletCard extends ConsumerWidget {
  const WalletCard({
    super.key,
    required this.skin,
    required this.title,
    this.balance,
    this.design,
    this.color,
    this.peek,
    this.detail,
    this.mark,
  });

  final Institution skin;
  final String title;
  final String? balance;

  /// The design picked; null is the bank's default.
  final String? design;

  /// "#RRGGBB" of the plain card; null is the brand colour.
  final String? color;

  /// Height of the strip that shows when another card lies on this one.
  final double? peek;

  /// A small line under the title of a plain card.
  final String? detail;

  /// Beside the title of a plain card instead of the knot, 22 wide.
  final Widget? mark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = ref.watch(cardArtProvider).value ?? const <String>[];
    final picked = designFor(skin.code, design, names);
    final custom = cardColor(color);
    final fill = custom ?? Color(skin.color);
    final ink = custom == null
        ? (skin.darkText ? Palet.tinta : Palet.putih)
        : (custom.computeLuminance() > 0.35 ? Palet.tinta : Palet.putih);

    final plain = CustomPaint(
      painter: _MetalCard(
        fill: fill,
        ink: ink,
        chip: skin.type != WalletType.cash,
        knot: mark == null,
      ),
      child: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            44,
            16,
            // Clear of the balance.
            balance == null ? 16 : 140,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium!.copyWith(color: ink),
              ),
              if (detail case final d?)
                Text(
                  d,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall!.copyWith(color: ink),
                ),
            ],
          ),
        ),
      ),
    );
    final face = Stack(
      fit: StackFit.expand,
      children: [
        // The name on a picture is the picture's; a reader gets it from the
        // button around the card.
        if (picked == null)
          plain
        else
          Image.asset(
            cardArtPath(picked),
            fit: BoxFit.fitWidth,
            alignment: Alignment.topCenter,
            excludeFromSemantics: true,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => plain,
          ),
        if (mark case final m?) Positioned(left: 14, top: 16, child: m),
        if (balance != null)
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: BalancePill(balance!),
            ),
          ),
      ],
    );
    final strip = peek;
    final shape = strip == null
        ? const BorderRadius.all(_radius)
        : const BorderRadius.vertical(top: _radius);
    final card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: const [
          BoxShadow(
            color: Color(0x29000000),
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: shape, child: face),
    );
    return strip == null
        ? AspectRatio(aspectRatio: cardRatio, child: card)
        : SizedBox(height: strip, child: card);
  }
}

/// A card without art: brushed metal in the brand's colour, a small knot by
/// the name, a chip, and the knot again, large and faint, in the corner
/// (ADR-0035).
class _MetalCard extends CustomPainter {
  const _MetalCard({
    required this.fill,
    required this.ink,
    required this.chip,
    required this.knot,
  });

  final Color fill;
  final Color ink;
  final bool chip;

  /// Beside the name.
  final bool knot;

  void _knot(Canvas canvas, Offset middle, double width, Paint paint) {
    canvas
      ..save()
      ..translate(middle.dx, middle.dy)
      ..scale(width / 82)
      ..translate(-41, -38)
      ..drawPath(
        svgPath(KnotPaths.knot.$2),
        paint
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    // The whole card, also when only its top strip shows.
    final card = Offset.zero & Size(size.width, size.width / cardRatio);
    final u = card.width / 320;
    Color lit(double by) => Color.lerp(fill, Palet.putih, by)!;
    Color dim(double by) => Color.lerp(fill, Palet.tinta, by)!;
    // Deep under white words, pale under dark ones: the name keeps its contrast.
    final satin = ink == Palet.putih
        ? [dim(0.2), dim(0.1), lit(0.13), dim(0.12), dim(0.52)]
        : [lit(0.26), lit(0.18), lit(0.46), lit(0.14), dim(0.2)];
    canvas.drawRect(
      card,
      Paint()
        ..shader = LinearGradient(
          begin: const Alignment(-1, -0.8),
          end: const Alignment(1, 0.9),
          stops: const [0, 0.28, 0.5, 0.74, 1],
          colors: satin,
        ).createShader(card),
    );
    // The brush: hairlines that only show where the light falls.
    final brush = Paint()
      ..strokeWidth = 0.6 * u
      ..color = Palet.putih.withValues(alpha: 0.045);
    for (var y = 1.5 * u; y < card.height; y += 3 * u) {
      canvas.drawLine(Offset(0, y), Offset(card.width, y), brush);
    }

    _knot(
      canvas,
      Offset(card.width * 0.86, card.height * 0.8),
      190 * u,
      Paint()
        ..strokeWidth = 11
        ..color = ink.withValues(alpha: 0.13),
    );
    // Beside the name, whose size does not follow the card.
    if (knot) {
      _knot(
        canvas,
        const Offset(28, 27),
        21,
        Paint()
          ..strokeWidth = 10
          ..color = ink,
      );
    }

    if (chip) {
      final plate = Rect.fromLTWH(18, card.height * 0.42, 40 * u, 30 * u);
      final body = RRect.fromRectAndRadius(plate, Radius.circular(6 * u));
      final line = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9 * u
        ..color = const Color(0x8C5A4416);
      canvas
        ..drawRRect(
          body,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF3E2AE), Color(0xFFC9A654), Color(0xFFE9D08E)],
            ).createShader(plate),
        )
        ..drawRRect(body, line)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: plate.center,
              width: 14 * u,
              height: 16 * u,
            ),
            Radius.circular(4 * u),
          ),
          line,
        );
      for (final dy in [-4.0, 4.0]) {
        final y = plate.center.dy + dy * u;
        canvas
          ..drawLine(
            Offset(plate.left, y),
            Offset(plate.center.dx - 7 * u, y),
            line,
          )
          ..drawLine(
            Offset(plate.center.dx + 7 * u, y),
            Offset(plate.right, y),
            line,
          );
      }
      // Pay by tap.
      for (var i = 0; i < 3; i++) {
        canvas.drawArc(
          Rect.fromCircle(
            center: Offset(plate.right + 6 * u, plate.center.dy),
            radius: (6 + 5 * i) * u,
          ),
          -0.65,
          1.3,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 1.9 * u
            ..color = ink.withValues(alpha: 0.75),
        );
      }
    }

    // A lit edge all round.
    canvas.drawRRect(
      RRect.fromRectAndRadius(card.deflate(0.6), _radius),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Palet.putih.withValues(alpha: 0.5),
            Palet.putih.withValues(alpha: 0.06),
            Palet.putih.withValues(alpha: 0.22),
          ],
        ).createShader(card),
    );
  }

  @override
  bool shouldRepaint(_MetalCard old) =>
      old.fill != fill ||
      old.ink != ink ||
      old.chip != chip ||
      old.knot != knot;
}

/// The balance on a card: a dark pill reads on every art and colour.
class BalancePill extends StatelessWidget {
  const BalancePill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Palet.tinta.withValues(alpha: 0.82),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SmoothChange(
          text,
          alignment: Alignment.centerRight,
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleMedium!.copyWith(
              color: Palet.putih,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    ),
  );
}

typedef StackedWallet = ({
  /// Semantics identifier of the card.
  String id,
  Institution skin,
  String title,

  /// Read out, not drawn.
  String name,
  String balance,

  /// Under the title; null leaves it out.
  String? detail,
  String? design,
  String? color,

  /// See [WalletCard.mark].
  Widget? mark,
  VoidCallback onTap,
});

/// Cards on top of each other; the last one lies in front, whole.
class WalletStack extends StatelessWidget {
  const WalletStack({super.key, required this.cards, this.open});

  final List<StackedWallet> cards;

  /// Drawn in place of the card with this id, between the others.
  final (String id, Widget card)? open;

  /// How far a card reaches under the next one's round corners.
  static const _tuck = 24.0;

  @override
  Widget build(BuildContext context) {
    // The pill and the name grow with the text.
    final scaler = MediaQuery.textScalerOf(context);
    final strip =
        scaler.scale(24) +
        32 +
        (cards.any((c) => c.detail != null) ? scaler.scale(16) - 6 : 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, card) in cards.indexed)
          if (open case (final id, final opened) when id == card.id)
            Padding(
              key: ValueKey(('open', id)),
              padding: EdgeInsets.only(bottom: i == cards.length - 1 ? 0 : 8),
              child: opened,
            )
          else
            _button(
              // Another card in this place does not change smoothly into it.
              ValueKey((i, card.id)),
              card,
              i == cards.length - 1
                  ? _face(card, null)
                  : SizedBox(
                      height: strip,
                      child: OverflowBox(
                        alignment: Alignment.topCenter,
                        maxHeight: strip + _tuck,
                        child: _face(card, strip + _tuck),
                      ),
                    ),
            ),
      ],
    );
  }

  Widget _face(StackedWallet card, double? peek) => WalletCard(
    skin: card.skin,
    title: card.title,
    balance: card.balance.isEmpty ? null : card.balance,
    design: card.design,
    color: card.color,
    peek: peek,
    detail: card.detail,
    mark: card.mark,
  );

  Widget _button(Key key, StackedWallet card, Widget face) => Semantics(
    key: key,
    identifier: card.id,
    button: true,
    label: [
      card.title,
      if (card.name != card.title) card.name,
      if (card.balance.isNotEmpty) card.balance,
      ?card.detail,
    ].join(', '),
    container: true,
    onTap: card.onTap,
    child: PressScale(
      child: Stack(
        children: [
          ExcludeSemantics(child: face),
          // On top of the card, so focus and ripple show.
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: const BorderRadius.vertical(top: _radius),
                excludeFromSemantics: true,
                onTap: card.onTap,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The card in small, for list rows and pickers.
class WalletSwatch extends StatelessWidget {
  const WalletSwatch(
    this.skin, {
    super.key,
    this.design,
    this.color,
    this.width = 48,
  });

  final Institution skin;
  final String? design;
  final String? color;
  final double width;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: width,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(width / 8),
        // Drawn at card size and shrunk, so the plain card's name stays inside.
        child: FittedBox(
          child: SizedBox(
            width: 192,
            child: MediaQuery.withNoTextScaling(
              child: WalletCard(
                skin: skin,
                title: skin.name,
                design: design,
                color: color,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
