import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../money.dart';
import '../simpul_theme.dart';
import '../tokens.g.dart';

/// One Amplop in a list: monogram, spent of budget, remaining (DESIGN.md 7).
class AmplopRow extends StatelessWidget {
  const AmplopRow({
    super.key,
    required this.name,
    required this.color,
    required this.spentMinor,
    required this.budgetMinor,
    required this.currency,
  });

  final String name;
  final Color color;
  final int spentMinor;
  final int budgetMinor;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).extension<SimpulColors>()!.tokens;
    final locale = Localizations.localeOf(context).languageCode;
    String fmt(int m) => formatMoney(m, currency: currency, locale: locale);
    final remaining = budgetMinor - spentMinor;
    final over = remaining < 0;
    final initials = name
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    // Above 1.5x text the amount moves under the name so neither is squeezed
    // into a narrow column (spec 12.4: amounts wrap, never clip).
    final stacked = MediaQuery.textScalerOf(context).scale(10) >= 15;
    final amount = over
        ? Text(
            breakableMoney(l10n.amplopOver(fmt(-remaining))),
            textAlign: stacked ? TextAlign.start : TextAlign.end,
            style: SimpulType.moneyRow.copyWith(color: t.overspent),
          )
        : MoneyText(
            remaining,
            currency: currency,
            style: SimpulType.moneyRow,
            color: t.textPrimary,
          );

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SimpulSpace.s20,
        vertical: SimpulSpace.s12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(SimpulRadius.sm),
            ),
            // Decorative and hidden from screen readers; the name beside it
            // scales, the 40 pt tile keeps its initials at 1x.
            child: ExcludeSemantics(
              child: MediaQuery.withNoTextScaling(
                child: Text(
                  initials,
                  style: SimpulType.headline.copyWith(color: t.onAmplop),
                ),
              ),
            ),
          ),
          const SizedBox(width: SimpulSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: SimpulType.headline.copyWith(color: t.textPrimary),
                ),
                // No wrap hints here: the space before "dari" is the better break.
                Text(
                  l10n.amplopSpentOf(fmt(spentMinor), fmt(budgetMinor)),
                  style: SimpulType.subhead.copyWith(color: t.textSecondary),
                ),
                if (stacked) amount,
                const SizedBox(height: SimpulSpace.s8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: budgetMinor <= 0
                        ? 0
                        : (spentMinor / budgetMinor).clamp(0.0, 1.0),
                    minHeight: 6,
                    color: over ? t.overspent : color,
                    backgroundColor: t.surfaceContainer,
                  ),
                ),
              ],
            ),
          ),
          if (!stacked) ...[const SizedBox(width: SimpulSpace.s12), amount],
        ],
      ),
    );
  }
}
