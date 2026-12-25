import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/notched_card.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../setup/domain/money.dart';
import '../../wealth/domain/asset.dart';
import '../../wealth/presentation/wealth_widgets.dart' show assetClassLabel;

/// The assets of one class as cards in a wallet: open, they stick out above
/// its pocket and the pocket shows what they are worth together (ADR-0028).
class AssetFolder extends StatefulWidget {
  const AssetFolder({
    super.key,
    required this.klass,
    required this.icon,
    required this.assets,
    required this.summary,
    required this.allMinor,
    this.startsOpen = false,
  });

  final AssetClass klass;
  final IconData icon;
  final List<Asset> assets;

  /// Null while it loads or when it failed: names without amounts.
  final WealthSummary? summary;

  /// Wallets and assets together, for the share of this class.
  final int allMinor;
  final bool startsOpen;

  @override
  State<AssetFolder> createState() => _AssetFolderState();
}

class _AssetFolderState extends State<AssetFolder> {
  /// More than this would push the total off the screen.
  static const _shown = 4;
  static const _fill = Palet.amethyst900;
  static const _strips = [
    Palet.putih,
    Palet.amethyst100,
    Palet.amethyst200,
    Palet.amethyst100,
  ];

  late var _open = widget.startsOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final s = widget.summary;
    final debt = widget.klass == AssetClass.debt;
    final values = s?.valueById ?? const <String, int>{};
    final known = widget.assets.every((a) => values.containsKey(a.id));
    final sum = known
        ? widget.assets.fold(0, (sum, a) => sum + values[a.id]!)
        : null;
    String money(int minor) =>
        formatMoney(debt ? -minor : minor, s!.currency, l10n.localeName);
    final share = sum == null || debt || widget.allMinor <= 0 || sum < 0
        ? null
        : formatPercent(
            // BigInt: a rupiah total times 1000 can pass 2^53 on web.
            (BigInt.from(sum) *
                    BigInt.from(1000) ~/
                    BigInt.from(widget.allMinor))
                .toInt(),
            l10n.localeName,
            signed: false,
          );
    final label = assetClassLabel(l10n, widget.klass);
    const ink = Palet.putih;
    final soft = ink.withValues(alpha: 0.72);
    final time = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 320);

    // The dearest on top, like the first card of a wallet.
    final cards = known
        ? ([...widget.assets]
            ..sort((a, b) => values[b.id]!.compareTo(values[a.id]!)))
        : widget.assets;
    final strips = cards.take(_shown).toList();
    final more = cards.length - strips.length;
    final row = MediaQuery.textScalerOf(context).scale(16) + 32;

    Widget strip(int i, Asset a) => Positioned(
      left: 0,
      right: 0,
      top: i * row,
      // Its end lies behind the next card or the pocket.
      height: row + 24,
      child: Semantics(
        container: true,
        identifier: '${SemanticsIds.walletAssetItem}.${a.id}',
        button: true,
        child: Material(
          color: _strips[i % _strips.length],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push(
              '/wallet/assets/${Uri.encodeComponent(a.id)}/edit',
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: row,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    spacing: 12,
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: a.name,
                            children: [
                              if (a.symbol case final symbol?
                                  when symbol != a.name)
                                TextSpan(
                                  text: '  $symbol',
                                  style: text.labelMedium!.copyWith(
                                    color: Palet.batu600,
                                  ),
                                ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium!.copyWith(color: Palet.tinta),
                        ),
                      ),
                      if (values[a.id] case final value?)
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 120),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              money(value),
                              style: text.titleMedium!.copyWith(
                                color: Palet.tinta,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final head = MergeSemantics(
      child: Semantics(
        identifier: '${SemanticsIds.walletClassItem}.${widget.klass.name}',
        button: true,
        expanded: _open,
        child: InkWell(
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 12, 14),
            child: Row(
              spacing: 12,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Palet.amethyst200,
                  child: Icon(widget.icon, size: 20, color: Palet.tinta),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: text.titleMedium!.copyWith(color: ink),
                      ),
                      Text(
                        [
                          ?share,
                          [
                            ...strips.map((a) => a.symbol ?? a.name),
                            if (more > 0) l10n.walletGroupMore(more),
                          ].join(', '),
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall!.copyWith(color: soft),
                      ),
                    ],
                  ),
                ),
                if (sum != null && !_open)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 140),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        money(sum),
                        style: text.titleMedium!.copyWith(color: ink),
                      ),
                    ),
                  ),
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: time,
                  child: const Icon(Icons.expand_more, color: ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    ButtonStyle button({required bool filled}) => OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
      backgroundColor: filled ? ink : null,
      foregroundColor: filled ? Palet.tinta : ink,
      side: BorderSide(color: filled ? ink : ink.withValues(alpha: 0.32)),
      shape: const StadiumBorder(),
    );

    final pocket = NotchedCard(
      color: _fill,
      radius: 18,
      top: -16,
      share: 0.34,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 28, 0, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            CustomPaint(
              painter: DashedPainter(ink.withValues(alpha: 0.24), width: 1),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 18,
                ),
                child: Column(
                  children: [
                    if (sum != null)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          money(sum),
                          style: text.headlineLarge!.copyWith(color: ink),
                        ),
                      ),
                    Text(
                      l10n.walletGroupTotal(label),
                      style: text.bodyMedium!.copyWith(color: soft),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: Semantics(
                    container: true,
                    identifier:
                        '${SemanticsIds.walletClassAddButton}.${widget.klass.name}',
                    child: OutlinedButton.icon(
                      style: button(filled: false),
                      onPressed: () => context.push('/wallet/assets/new'),
                      icon: const Icon(Icons.add, size: 20),
                      label: FittedBox(child: Text(l10n.walletGroupAdd)),
                    ),
                  ),
                ),
                Expanded(
                  child: Semantics(
                    container: true,
                    identifier:
                        '${SemanticsIds.walletClassOpenButton}.${widget.klass.name}',
                    child: OutlinedButton.icon(
                      style: button(filled: true),
                      onPressed: () => context.go('/wallet/assets'),
                      icon: const Icon(Icons.list, size: 20),
                      label: FittedBox(child: Text(l10n.walletGroupOpen)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    // Where the pocket starts: its tab covers the foot of the last card.
    final reach = strips.length * row - 4;
    return NotchedCard(
      color: _fill,
      top: 10,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          head,
          AnimatedSize(
            duration: time,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !_open
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                    child: Stack(
                      children: [
                        for (final (i, a) in strips.indexed) strip(i, a),
                        Padding(
                          padding: EdgeInsets.only(top: reach),
                          child: pocket,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
