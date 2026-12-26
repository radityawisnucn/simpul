import 'package:flutter/material.dart';

import '../../../core/design/select_field.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../setup/presentation/wallet_card.dart';

/// The cards of an open group on Wallet, with [tools] above and [actions]
/// below them (ADR-0036, ADR-0039).
class CardPile extends StatefulWidget {
  const CardPile({
    super.key,
    required this.id,
    required this.cards,
    this.tools,
    this.actions,
  });

  /// Identifier of the group; the button for the rest is `<id>.more`.
  final String id;

  /// Top to bottom; the last one lies in front, whole.
  final List<StackedWallet> cards;
  final Widget? tools;
  final Widget? actions;

  /// More cards than this wait behind a button.
  static const shown = 6;

  @override
  State<CardPile> createState() => _CardPileState();
}

class _CardPileState extends State<CardPile> {
  var _all = false;

  @override
  Widget build(BuildContext context) {
    final hidden = _all ? 0 : widget.cards.length - CardPile.shown;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.tools case final tools?)
          Padding(padding: const EdgeInsets.only(bottom: 8), child: tools),
        WalletStack(
          cards: hidden > 0
              ? widget.cards.take(CardPile.shown).toList()
              : widget.cards,
        ),
        if (hidden > 0)
          Semantics(
            identifier: '${widget.id}.more',
            child: TextButton(
              onPressed: () => setState(() => _all = true),
              child: Text(AppLocalizations.of(context).walletGroupMore(hidden)),
            ),
          ),
        if (widget.actions case final actions?)
          Padding(padding: const EdgeInsets.only(top: 12), child: actions),
      ],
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
