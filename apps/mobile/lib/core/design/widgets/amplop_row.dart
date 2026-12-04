import 'package:flutter/material.dart';

import 'monogram.dart';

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

    // Above 1.5x text the amount moves under the name so neither is squeezed
    // into a narrow column (spec 12.4: amounts wrap, never clip).
    final stacked = MediaQuery.textScalerOf(context).scale(10) >= 15;
    final align = stacked ? CrossAxisAlignment.start : CrossAxisAlignment.end;
    final amount = Column(
      crossAxisAlignment: align,
      children: [
        if (over)
          Text(
            l10n.amplopOverLabel,
            style: SimpulType.footnote.copyWith(color: t.overspent),
          ),
        MoneyText(
          over ? -remaining : remaining,
          currency: currency,
          style: SimpulType.moneyRow,
          color: over ? t.overspent : t.textPrimary,
          textAlign: stacked ? TextAlign.start : TextAlign.end,
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SimpulSpace.s20,
        vertical: SimpulSpace.s12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Monogram(label: name, color: color, shape: MonogramShape.square),
          const SizedBox(width: SimpulSpace.s12),
          Expanded(
            flex: 3,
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
          // The amount gets at most 2/5 of the row and wraps at separators.
          if (!stacked) ...[
            const SizedBox(width: SimpulSpace.s12),
            Expanded(flex: 2, child: amount),
          ],
        ],
      ),
    );
  }
}
