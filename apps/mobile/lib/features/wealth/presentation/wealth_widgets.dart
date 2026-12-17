import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/design/row_card.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../setup/domain/money.dart';
import '../domain/asset.dart';

String assetClassLabel(AppLocalizations l10n, AssetClass klass) =>
    switch (klass) {
      AssetClass.stock => l10n.wealthClassStock,
      AssetClass.fund => l10n.wealthClassFund,
      AssetClass.gold => l10n.wealthClassGold,
      AssetClass.crypto => l10n.wealthClassCrypto,
      AssetClass.deposit => l10n.wealthClassDeposit,
    };

/// "+Rp 485.000"; a loss keeps its minus sign.
String signedMoney(int minor, String currency, String locale) =>
    '${minor > 0 ? '+' : ''}${formatMoney(minor, currency, locale)}';

/// A stock is counted in lots of 100 shares (FR-WLT).
const sharesPerLot = 100;

String _quantity(AppLocalizations l10n, Asset a) {
  final (milli, unit) = switch (a.klass) {
    AssetClass.stock => (a.quantityMilli ~/ sharesPerLot, l10n.wealthUnitLot),
    AssetClass.fund => (a.quantityMilli, l10n.wealthUnitUnit),
    AssetClass.gold => (a.quantityMilli, l10n.wealthUnitGram),
    AssetClass.crypto => (a.quantityMilli, l10n.wealthUnitCoin),
    AssetClass.deposit => (a.quantityMilli, ''),
  };
  return l10n.wealthQuantity(formatMilli(milli, l10n.localeName), unit);
}

/// The hero card of S50, S55 and S56: a label, a big figure, then lines.
class WealthHero extends StatelessWidget {
  const WealthHero({
    super.key,
    required this.label,
    required this.value,
    required this.valueId,
    required this.lines,
  });

  final String label;
  final String value;
  final String valueId;
  final List<WealthLine> lines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SimpulCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Semantics(
              identifier: valueId,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(value, style: theme.textTheme.headlineLarge),
              ),
            ),
            const Divider(height: 24),
            for (final line in lines) line,
          ],
        ),
      ),
    );
  }
}

/// Label on the left, figure on the right.
class WealthLine extends StatelessWidget {
  const WealthLine({
    super.key,
    required this.label,
    required this.value,
    required this.id,
  });

  final String label;
  final String value;
  final String id;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyLarge!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Semantics(
            identifier: id,
            child: Text(value, style: theme.textTheme.titleMedium),
          ),
        ],
      ),
    );
  }
}

/// One holding: name and quantity on the left, value and gain on the right.
/// [value] is already formatted, so the screen decides the currency.
class AssetRow extends StatelessWidget {
  const AssetRow({
    super.key,
    required this.asset,
    required this.value,
    required this.id,
  });

  final Asset asset;
  final String value;
  final String id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final locale = l10n.localeName;
    final isDeposit = asset.klass == AssetClass.deposit;

    final sub = isDeposit
        ? asset.maturesOn == null
              ? null
              : l10n.wealthMatures(
                  DateFormat.yMMMd(locale).format(asset.maturesOn!),
                )
        : l10n.wealthAssetSub(
            _quantity(l10n, asset),
            DateFormat.MMMd(locale).format(asset.priceDate),
          );
    final side = isDeposit
        ? asset.rateBp == null
              ? null
              : l10n.wealthRatePerYear(
                  formatPercent(asset.rateBp! ~/ 10, locale, signed: false),
                )
        : formatPercent(asset.gainPermille, locale);
    final loss = !isDeposit && asset.gainPermille < 0;

    return MergeSemantics(
      child: Semantics(
        identifier: id,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 12,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      asset.symbol ?? asset.name,
                      style: theme.textTheme.bodyLarge,
                    ),
                    if (sub != null) Text(sub, style: muted),
                  ],
                ),
              ),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(value, style: theme.textTheme.titleMedium),
                    if (side != null)
                      Text(
                        side,
                        style: loss
                            ? muted.copyWith(color: theme.colorScheme.error)
                            : muted,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A section title with an optional link at the end, as in the mockups.
class WealthSectionTitle extends StatelessWidget {
  const WealthSectionTitle({
    super.key,
    required this.title,
    this.linkLabel,
    this.linkId,
    this.onLink,
  });

  final String title;
  final String? linkLabel;
  final String? linkId;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Semantics(
              header: true,
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
          ),
          if (linkLabel != null)
            Semantics(
              identifier: linkId,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.onSurfaceVariant,
                ),
                onPressed: onLink,
                child: Text(linkLabel!),
              ),
            ),
        ],
      ),
    );
  }
}

/// The tab bar floats over the page without reserving room (the shell hands
/// pages no bottom padding), so lists end with this much space.
class BarClearance extends StatelessWidget {
  const BarClearance({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(height: 88);
}
