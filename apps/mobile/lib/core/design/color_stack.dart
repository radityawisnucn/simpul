import 'package:flutter/material.dart';

import 'motion.dart';
import 'tokens.dart';

/// Fills for coloured cards, in the order neighbours stay apart. White text
/// passes AA on each, in both themes.
const stackFills = [
  // Muted: a whole card in full amethyst would be the loudest thing on screen.
  Palet.amethystTone50,
  Warna.tileLangit,
  Warna.tilePlum,
  Warna.tileBatu,
  Warna.tileNila,
];

Color stackFill(int i) => stackFills[i % stackFills.length];

typedef StackItem = ({
  /// Semantics identifier of the card.
  String id,
  Color color,
  Widget child,
  VoidCallback? onTap,

  /// A control of its own at the end of the card.
  Widget? trailing,
});

/// Coloured cards lying on each other, each showing its whole row.
class ColorStack extends StatelessWidget {
  const ColorStack({super.key, required this.items});

  final List<StackItem> items;

  static const _corner = Radius.circular(20);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, item) in items.indexed)
        Stack(
          children: [
            // The card above continues behind this one's round corners.
            if (i > 0)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: _corner.y,
                child: ColoredBox(color: items[i - 1].color),
              ),
            Material(
              color: item.color,
              clipBehavior: Clip.antiAlias,
              borderRadius: BorderRadius.vertical(
                top: _corner,
                bottom: i == items.length - 1 ? _corner : Radius.zero,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: MergeSemantics(
                      child: Semantics(
                        identifier: item.id,
                        button: item.onTap != null,
                        child: PressScale(
                          child: PressScale(
                            child: InkWell(
                              onTap: item.onTap,
                              child: item.child,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ?item.trailing,
                ],
              ),
            ),
          ],
        ),
    ],
  );
}

/// What a card in the stack says: a mark, a name, an amount and a small note.
class StackRow extends StatelessWidget {
  const StackRow({
    super.key,
    this.icon,
    required this.title,
    this.detail,
    this.amount,
    this.pill,
    this.dimmed = false,
  });

  /// Null shows the first letter of [title].
  final IconData? icon;
  final String title;
  final String? detail;
  final String? amount;

  /// Under the amount, on a dark pill.
  final String? pill;

  /// Paused, or not its turn yet.
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const ink = Palet.putih;
    return Opacity(
      opacity: dimmed ? 0.72 : 1,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 16, 18),
        child: Row(
          spacing: 12,
          children: [
            ExcludeSemantics(
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Palet.putih,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: icon == null
                    ? Text(
                        title.characters.first.toUpperCase(),
                        textScaler: TextScaler.noScaling,
                        style: text.titleMedium!.copyWith(color: Palet.tinta),
                      )
                    : Icon(icon, size: 22, color: Palet.tinta),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleMedium!.copyWith(color: ink)),
                  if (detail != null)
                    Text(detail!, style: text.bodySmall!.copyWith(color: ink)),
                ],
              ),
            ),
            if (amount != null || pill != null)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 4,
                  children: [
                    if (amount != null)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          amount!,
                          style: text.titleMedium!.copyWith(
                            color: ink,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    if (pill != null)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: Palet.tinta.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          child: Text(
                            pill!,
                            style: text.labelMedium!.copyWith(color: ink),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
