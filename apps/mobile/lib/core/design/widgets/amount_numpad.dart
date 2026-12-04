import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../semantics_ids.dart';
import '../money.dart';
import '../simpul_theme.dart';
import '../tokens.g.dart';

const _maxMinor = 999999999999999; // 15 digits

/// Applies one numpad key to an amount in minor units.
/// Keys: '0'..'9', '000', 'del'. Input past 15 digits is ignored.
int numpadPress(int minor, String key) {
  if (key == 'del') return minor ~/ 10;
  final next = key == '000' ? minor * 1000 : minor * 10 + int.parse(key);
  return next > _maxMinor ? minor : next;
}

/// Amount display plus the custom keypad (spec 12.2: no system keyboard).
class AmountNumpad extends StatelessWidget {
  const AmountNumpad({
    super.key,
    required this.minor,
    required this.currency,
    required this.onChanged,
    this.availableMinor,
  });

  final int minor;
  final String currency;
  final ValueChanged<int> onChanged;
  final int? availableMinor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).extension<SimpulColors>()!.tokens;
    final locale = Localizations.localeOf(context).languageCode;
    Widget key(String k) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(SimpulSpace.s4),
        child: Semantics(
          identifier: SemanticsIds.numpadKey(k),
          button: true,
          label: k == 'del'
              ? MaterialLocalizations.of(context).deleteButtonTooltip
              : k,
          excludeSemantics: true,
          child: Material(
            color: t.surfaceContainer,
            borderRadius: BorderRadius.circular(SimpulRadius.sm),
            child: InkWell(
              borderRadius: BorderRadius.circular(SimpulRadius.sm),
              onTap: () => onChanged(numpadPress(minor, k)),
              child: SizedBox(
                height: 64,
                child: Center(
                  child: k == 'del'
                      ? Icon(Icons.backspace_outlined, color: t.textPrimary)
                      : Text(
                          k,
                          style: SimpulType.title2.copyWith(
                            color: t.textPrimary,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          identifier: SemanticsIds.addTxnAmountDisplay,
          liveRegion: true,
          child: MoneyText(
            minor,
            currency: currency,
            style: SimpulType.moneyLarge,
            color: t.textPrimary,
          ),
        ),
        if (availableMinor != null)
          Text(
            l10n.numpadAvailable(
              formatMoney(availableMinor!, currency: currency, locale: locale),
            ),
            style: SimpulType.footnote.copyWith(color: t.textSecondary),
          ),
        const SizedBox(height: SimpulSpace.s16),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
          ['000', '0', 'del'],
        ])
          Row(children: [for (final k in row) key(k)]),
      ],
    );
  }
}
