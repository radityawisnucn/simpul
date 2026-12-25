import 'package:flutter/material.dart';

import '../../../core/design/notched_card.dart';
import '../../../core/design/select_field.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../setup/presentation/wallet_card.dart';

/// One kind of money or asset on Wallet (ADR-0036). Closed it is a dark
/// pocket with its total; open the pocket is gone and its cards lie on the
/// page, with [tools] above them and [actions] below.
class CardGroup extends StatefulWidget {
  const CardGroup({
    super.key,
    required this.id,
    required this.icon,
    required this.label,
    required this.detail,
    required this.total,
    required this.cards,
    required this.open,
    required this.onToggle,
    this.tools,
    this.actions,
    this.empty,
  });

  /// Semantics identifier of the head.
  final String id;
  final IconData icon;
  final String label;
  final String detail;

  /// Null while the amounts are not known.
  final String? total;

  /// Top to bottom; the last one lies in front, whole.
  final List<StackedWallet> cards;
  final bool open;
  final VoidCallback onToggle;
  final Widget? tools;
  final Widget? actions;

  /// Shown instead of cards when a filter leaves none.
  final String? empty;

  /// More cards than this wait behind a button.
  static const shown = 6;

  @override
  State<CardGroup> createState() => _CardGroupState();
}

class _CardGroupState extends State<CardGroup> {
  var _all = false;

  @override
  void didUpdateWidget(CardGroup old) {
    super.didUpdateWidget(old);
    if (!widget.open) _all = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final time = Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 320,
    );
    final hidden = _all ? 0 : widget.cards.length - CardGroup.shown;
    final cards = hidden > 0
        ? widget.cards.take(CardGroup.shown).toList()
        : widget.cards;

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.tools case final tools?)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: tools),
        if (cards.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              widget.empty ?? '',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          )
        else
          WalletStack(cards: cards),
        if (hidden > 0)
          Semantics(
            identifier: '${widget.id}.more',
            child: TextButton(
              onPressed: () => setState(() => _all = true),
              child: Text(l10n.walletGroupMore(hidden)),
            ),
          ),
        if (widget.actions case final actions?)
          Padding(padding: const EdgeInsets.only(top: 12), child: actions),
      ],
    );

    return AnimatedPadding(
      duration: time,
      curve: Curves.easeOutCubic,
      // The open cards stand apart from the groups below.
      padding: EdgeInsets.only(bottom: widget.open ? 28 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TweenAnimationBuilder(
            tween: Tween(end: widget.open ? 1.0 : 0.0),
            duration: time,
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => _head(theme, v, time),
          ),
          AnimatedSize(
            duration: time,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: widget.open ? body : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  /// [v] is 0 as a pocket, 1 as a plain heading.
  Widget _head(ThemeData theme, double v, Duration time) {
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final ink = Color.lerp(Palet.putih, colors.onSurface, v)!;
    final soft = Color.lerp(
      Palet.putih.withValues(alpha: 0.72),
      colors.onSurfaceVariant,
      v,
    )!;
    return NotchedCard(
      color: Palet.amethyst900.withValues(alpha: 1 - v),
      top: 10 * (1 - v),
      child: MergeSemantics(
        child: Semantics(
          identifier: widget.id,
          button: true,
          expanded: widget.open,
          child: InkWell(
            onTap: widget.onToggle,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16 * (1 - v),
                20 - 8 * v,
                12 * (1 - v),
                14 - 2 * v,
              ),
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
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.label,
                            style: text.titleMedium!.copyWith(color: ink),
                          ),
                        ),
                        Text(
                          widget.detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall!.copyWith(color: soft),
                        ),
                      ],
                    ),
                  ),
                  if (widget.total case final total?)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 130),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          total,
                          style: text.titleMedium!.copyWith(color: ink),
                        ),
                      ),
                    ),
                  AnimatedRotation(
                    turns: widget.open ? 0.5 : 0,
                    duration: time,
                    child: Icon(Icons.expand_more, color: ink),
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

/// How the cards of a group are ordered.
enum CardSort { own, value, name }

/// The button that drops the orders down; [CardSort.own] only where the user
/// has an order of their own.
class SortButton extends StatelessWidget {
  const SortButton({
    super.key,
    required this.sort,
    required this.onSort,
    this.own = false,
  });

  final CardSort sort;
  final ValueChanged<CardSort> onSort;
  final bool own;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String label(CardSort s) => switch (s) {
      CardSort.own => l10n.walletSortOwn,
      CardSort.value => l10n.walletSortValue,
      CardSort.name => l10n.walletSortName,
    };
    return Semantics(
      container: true,
      identifier: SemanticsIds.walletSortButton,
      child: PopupMenuButton<CardSort>(
        tooltip: l10n.walletSort,
        position: PopupMenuPosition.under,
        shape: menuShape,
        color: theme.colorScheme.surface,
        onSelected: onSort,
        itemBuilder: (context) => [
          for (final s in CardSort.values)
            if (own || s != CardSort.own)
              PopupMenuItem(
                value: s,
                child: MenuRow(
                  id: '${SemanticsIds.walletSortItem}.${s.name}',
                  label: label(s),
                  selected: s == sort,
                ),
              ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              const Icon(Icons.swap_vert, size: 20),
              Text(label(sort), style: theme.textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}
