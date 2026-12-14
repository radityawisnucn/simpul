import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../domain/institutions.dart';

/// Logo-free skin: brand colour, monogram and names (docs/design/skins).
class WalletCard extends StatelessWidget {
  const WalletCard({
    super.key,
    required this.skin,
    required this.title,
    this.name,
    this.balance,
    this.minHeight = 0,
    this.stacked = false,
    this.radius = const BorderRadius.all(Radius.circular(22)),
  });

  final Institution skin;
  final String title;
  final String? name;
  final String? balance;
  final double minHeight;

  /// Lies on top of another card.
  final bool stacked;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ink = skin.darkText ? Palet.tinta : Palet.putih;
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.all(14),
      alignment: Alignment.topLeft,
      decoration: BoxDecoration(
        color: Color(skin.color),
        borderRadius: radius,
        // Keeps two stacked cards of the same bank apart.
        boxShadow: [
          if (stacked)
            const BoxShadow(
              color: Color(0x33000000),
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
        ],
      ),
      // The balance drops to its own line when it does not fit beside the name.
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                ExcludeSemantics(
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: ink.withValues(alpha: 0.15),
                    child: Text(
                      title.characters.first.toUpperCase(),
                      textScaler: TextScaler.noScaling,
                      style: text.labelMedium!.copyWith(color: ink),
                    ),
                  ),
                ),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: text.labelMedium!.copyWith(color: ink),
                      ),
                      if (name != null)
                        Text(
                          name!,
                          style: text.titleMedium!.copyWith(color: ink),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (balance != null)
              // A dark pill reads on every brand colour.
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Palet.tinta.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      balance!,
                      style: text.titleMedium!.copyWith(color: Palet.putih),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The skin in small, for list rows.
class WalletSwatch extends StatelessWidget {
  const WalletSwatch(this.skin, {super.key});

  final Institution skin;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 40,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Color(skin.color),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        skin.name.characters.first.toUpperCase(),
        textScaler: TextScaler.noScaling,
        style: Theme.of(context).textTheme.labelMedium!.copyWith(
          color: skin.darkText ? Palet.tinta : Palet.putih,
        ),
      ),
    ),
  );
}
