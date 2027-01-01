import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/design/motion.dart';
import '../../../core/design/fit_line.dart';
import '../../../core/design/loading.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/smooth_change.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../setup/domain/money.dart';
import '../domain/asset.dart';
import '../domain/decimal.dart';

String assetClassLabel(AppLocalizations l10n, AssetClass klass) =>
    switch (klass) {
      AssetClass.stock => l10n.wealthClassStock,
      AssetClass.crypto => l10n.wealthClassCrypto,
      AssetClass.fund => l10n.wealthClassFund,
      AssetClass.gold => l10n.wealthClassGold,
      AssetClass.deposit => l10n.wealthClassDeposit,
      AssetClass.debt => l10n.wealthClassDebt,
    };

/// "+Rp 485.000"; a loss keeps its minus sign.
String signedMoney(int minor, String currency, String locale) =>
    '${minor > 0 ? '+' : ''}${formatMoney(minor, currency, locale)}';

/// "Rp 16.250": the IDR price of one dollar.
String rateText(String rate, String locale) =>
    '${locale.startsWith('id') ? 'Rp ' : 'Rp'}${formatRate(rate, locale)}';

/// A deposit and a debt are one amount, not units at a price.
bool _isAmount(Asset a) =>
    a.klass == AssetClass.deposit || a.klass == AssetClass.debt;

/// "5 lot", "0,01 koin"; [shown] instead of what is held, in the same unit.
String quantityLabel(AppLocalizations l10n, Asset a, [String? shown]) =>
    unitsText(
      l10n,
      a,
      // Units times a public price is the amount (ADR-0047).
      shown == null && moneyHidden
          ? hiddenDigits
          : formatDecimal(shown ?? a.shownQuantity, l10n.localeName),
    );

/// [amount] with the unit [a] is counted in.
String unitsText(AppLocalizations l10n, Asset a, String amount) =>
    l10n.wealthQuantity(amount, switch (a.klass) {
      AssetClass.stock =>
        inLots(a.klass, a.currency) ? l10n.wealthUnitLot : l10n.wealthUnitShare,
      AssetClass.fund => l10n.wealthUnitUnit,
      AssetClass.gold => l10n.wealthUnitGram,
      AssetClass.crypto => l10n.wealthUnitCoin,
      AssetClass.deposit || AssetClass.debt => '',
    });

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
  final List<Widget> lines;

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
              child: FitLine(
                style: theme.textTheme.headlineLarge!,
                child: SmoothChange(
                  value,
                  child: Text(value, style: theme.textTheme.headlineLarge),
                ),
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
            child: SmoothChange(
              value,
              alignment: Alignment.centerRight,
              child: Text(value, style: theme.textTheme.titleMedium),
            ),
          ),
        ],
      ),
    );
  }
}

/// One holding: name and quantity on the left, value and gain on the right.
/// [value] is already formatted, so the screen decides the currency. A tap
/// opens the edit page.
class AssetRow extends StatelessWidget {
  const AssetRow({
    super.key,
    required this.asset,
    required this.value,
    required this.id,
    this.onTap,
  });

  final Asset asset;
  final String value;
  final String id;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final locale = l10n.localeName;
    final amount = _isAmount(asset);

    final sub = amount
        ? asset.maturityDate == null
              ? null
              : l10n.wealthMatures(
                  DateFormat.yMMMd(locale).format(asset.maturityDate!),
                )
        : l10n.wealthAssetSub(
            quantityLabel(l10n, asset),
            DateFormat.MMMd(locale).format(asset.priceUpdatedAt),
          );
    final tenthsPct = asset.pnlPct == null ? null : tenths(asset.pnlPct!);
    final side = amount
        ? asset.interestRatePct == null
              ? null
              : l10n.wealthRatePerYear(
                  formatPercent(
                    tenths(asset.interestRatePct!),
                    locale,
                    signed: false,
                  ),
                )
        : tenthsPct == null
        ? null
        : formatPercent(tenthsPct, locale);
    final loss = !amount && (tenthsPct ?? 0) < 0;

    return MergeSemantics(
      child: Semantics(
        identifier: id,
        button: onTap != null,
        child: PressScale(
          child: InkWell(
            onTap: onTap,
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
                        SmoothChange(
                          value,
                          alignment: Alignment.centerRight,
                          child: Text(
                            value,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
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
        ),
      ),
    );
  }
}

/// A message with what to do about it, and the buttons that do it. The
/// message is announced when it appears; [textId] tags it.
class WealthNotice extends StatelessWidget {
  const WealthNotice({
    super.key,
    required this.message,
    required this.textId,
    required this.actions,
  });

  final String message;
  final String textId;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SimpulCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Semantics(
              identifier: textId,
              liveRegion: true,
              child: Text(message, style: theme.textTheme.bodyLarge),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}

/// The hero and the holdings to come.
class WealthLoading extends StatelessWidget {
  const WealthLoading({super.key, required this.onRetry, this.rows = 3});

  final VoidCallback onRetry;

  /// How many holdings are drawn.
  final int rows;

  @override
  Widget build(BuildContext context) => Loading(
    label: AppLocalizations.of(context).wealthLoading,
    onRetry: onRetry,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        const SkeletonCard(children: [Bone(), Bone(), Bone()]),
        if (rows > 0) SkeletonRows(rows),
      ],
    ),
  );
}

/// The rate is old: said in words next to an icon, not by colour alone.
class StaleRateNote extends StatelessWidget {
  const StaleRateNote({super.key, required this.text, required this.id});

  final String text;
  final String id;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 20,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          Expanded(
            child: Semantics(
              identifier: id,
              liveRegion: true,
              child: Text(text, style: theme.textTheme.bodySmall),
            ),
          ),
        ],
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
