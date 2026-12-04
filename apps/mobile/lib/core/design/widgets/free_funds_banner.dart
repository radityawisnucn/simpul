import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../semantics_ids.dart';
import '../money.dart';
import '../simpul_theme.dart';
import '../tokens.g.dart';
import 'allocation_ribbon.dart';

/// Home's single hero number, in three states (D-56, DESIGN.md 7).
class FreeFundsBanner extends StatelessWidget {
  const FreeFundsBanner({
    super.key,
    required this.amountMinor,
    required this.currency,
    required this.segments,
    required this.onAllocate,
    required this.onFix,
  });

  final int amountMinor;
  final String currency;
  final List<({Color color, int minor})> segments;
  final VoidCallback onAllocate;
  final VoidCallback onFix;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).extension<SimpulColors>()!.tokens;
    final negative = amountMinor < 0;
    final zero = amountMinor == 0;

    Widget action(String id, String label, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(top: SimpulSpace.s16),
      child: SizedBox(
        width: double.infinity,
        child: Semantics(
          identifier: id,
          child: FilledButton(onPressed: onTap, child: Text(label)),
        ),
      ),
    );

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: negative ? t.overspentContainer : t.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(SimpulRadius.lg)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(SimpulSpace.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.freeFundsLabel,
              style: SimpulType.subhead.copyWith(color: t.textSecondary),
            ),
            const SizedBox(height: SimpulSpace.s4),
            MoneyText(
              amountMinor,
              currency: currency,
              style: SimpulType.moneyHero,
              color: negative
                  ? t.overspent
                  : zero
                  ? t.textSecondary
                  : t.textPrimary,
            ),
            if (negative)
              Padding(
                padding: const EdgeInsets.only(top: SimpulSpace.s8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.warning_amber_rounded, color: t.overspent),
                    const SizedBox(width: SimpulSpace.s8),
                    Expanded(
                      child: Text(
                        l10n.freeFundsNegative,
                        style: SimpulType.callout.copyWith(
                          color: t.onOverspentContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (zero)
              Padding(
                padding: const EdgeInsets.only(top: SimpulSpace.s8),
                child: Text(
                  l10n.freeFundsAllSet,
                  style: SimpulType.callout.copyWith(color: t.textPrimary),
                ),
              ),
            const SizedBox(height: SimpulSpace.s16),
            AllocationRibbon(segments: segments),
            if (amountMinor > 0)
              action(
                SemanticsIds.homeAllocateButton,
                l10n.freeFundsAllocate,
                onAllocate,
              ),
            if (negative)
              action(
                SemanticsIds.homeFixFreeFundsButton,
                l10n.freeFundsFix,
                onFix,
              ),
          ],
        ),
      ),
    );
  }
}
