import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/knot_art.dart';
import '../../../core/design/svg_path.dart';
import '../../../core/design/tokens.dart';
import '../domain/institutions.dart';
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
    this.art = true,
    this.peek,
  });

  final Institution skin;
  final String title;
  final String? balance;

  /// The design picked; null is the bank's default.
  final String? design;

  /// "#RRGGBB" of the plain card; null is the brand colour.
  final String? color;

  /// False keeps the plain card whatever the build has.
  final bool art;

  /// Height of the strip that shows when another card lies on this one.
  final double? peek;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = ref.watch(cardArtProvider).value ?? const <String>[];
    final picked = art ? designFor(skin.code, design, names) : null;
    final custom = cardColor(color);
    final fill = custom ?? Color(skin.color);
    final ink = custom == null
        ? (skin.darkText ? Palet.tinta : Palet.putih)
        : (custom.computeLuminance() > 0.35 ? Palet.tinta : Palet.putih);

    final plain = ColoredBox(
      color: fill,
      child: CustomPaint(
        // Ours, never a stand-in for the bank's logo in an illustration.
        painter: art && peek == null ? _KnotMark(ink) : null,
        child: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleMedium!.copyWith(color: ink),
            ),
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

/// Simpul's knot in the middle of a card without art.
class _KnotMark extends CustomPainter {
  const _KnotMark(this.ink);

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.height * 0.38 / 76;
    canvas
      ..translate(size.width / 2 - 41 * scale, size.height * 0.62 - 38 * scale)
      ..scale(scale)
      ..drawPath(
        svgPath(KnotPaths.knot.$2),
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_KnotMark old) => old.ink != ink;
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
        child: Text(
          text,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            color: Palet.putih,
            fontFeatures: const [FontFeature.tabularFigures()],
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
  String? design,
  String? color,
  VoidCallback onTap,
});

/// Cards on top of each other; the last one lies in front, whole.
class WalletStack extends StatelessWidget {
  const WalletStack({super.key, required this.cards});

  final List<StackedWallet> cards;

  /// How far a card reaches under the next one's round corners.
  static const _tuck = 24.0;

  @override
  Widget build(BuildContext context) {
    // The pill and the name grow with the text.
    final strip = MediaQuery.textScalerOf(context).scale(24) + 32;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, card) in cards.indexed)
          _button(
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
    balance: card.balance,
    design: card.design,
    color: card.color,
    peek: peek,
  );

  Widget _button(StackedWallet card, Widget face) => Semantics(
    identifier: card.id,
    button: true,
    label: '${card.title}, ${card.name}, ${card.balance}',
    container: true,
    onTap: card.onTap,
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
