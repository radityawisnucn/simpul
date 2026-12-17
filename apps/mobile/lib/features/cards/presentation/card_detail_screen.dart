import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/simpul_page.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/member_card.dart';
import 'barcode_painter.dart';
import 'card_face.dart';
import 'cards_controller.dart';

enum _Action { favorite, copy, delete }

/// S61: the card large, with its code on a white panel.
class CardDetailScreen extends ConsumerStatefulWidget {
  const CardDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<CardDetailScreen> createState() => _CardDetailScreenState();
}

class _CardDetailScreenState extends ConsumerState<CardDetailScreen> {
  // Kept so the page does not blank while it closes after a delete.
  MemberCard? _card;

  void _close() => context.canPop() ? context.pop() : context.go('/cards');

  Future<void> _delete(MemberCard card) async {
    final l10n = AppLocalizations.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.cardsDeleteTitle),
        content: Text(l10n.cardsDeleteBody(card.name)),
        actions: [
          Semantics(
            identifier: SemanticsIds.cardDetailDeleteCancelButton,
            child: TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
          ),
          Semantics(
            identifier: SemanticsIds.cardDetailDeleteConfirmButton,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.cardsDelete),
            ),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    ref.read(cardsProvider.notifier).remove(card.id);
    _close();
  }

  Future<void> _copy(MemberCard card) async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = AppLocalizations.of(context).cardsCopied;
    await Clipboard.setData(ClipboardData(text: card.number));
    messenger.showSnackBar(SnackBar(content: Text(copied)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final found = ref.watch(
      cardsProvider.select(
        (cards) => cards.where((c) => c.id == widget.id).firstOrNull,
      ),
    );
    final card = _card = found ?? _card;
    if (card == null) return const SizedBox.shrink();

    return SimpulPage(
      compact: true,
      title: card.name,
      backId: SemanticsIds.cardDetailBackButton,
      onBack: _close,
      trailing: Semantics(
        identifier: SemanticsIds.cardDetailMenuButton,
        child: PopupMenuButton<_Action>(
          icon: const Icon(Icons.more_horiz),
          tooltip: l10n.cardsMenu,
          style: cardsRoundButtonStyle(context),
          onSelected: (action) => switch (action) {
            _Action.favorite =>
              ref.read(cardsProvider.notifier).toggleFavorite(card.id),
            _Action.copy => _copy(card),
            _Action.delete => _delete(card),
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: _Action.favorite,
              child: Semantics(
                identifier: SemanticsIds.cardDetailFavoriteItem,
                child: Text(
                  card.favorite
                      ? l10n.cardsFavoriteRemove
                      : l10n.cardsFavoriteAdd,
                ),
              ),
            ),
            PopupMenuItem(
              value: _Action.copy,
              child: Semantics(
                identifier: SemanticsIds.cardDetailCopyItem,
                child: Text(l10n.cardsCopyNumber),
              ),
            ),
            PopupMenuItem(
              value: _Action.delete,
              child: Semantics(
                identifier: SemanticsIds.cardDetailDeleteItem,
                child: Text(l10n.cardsDelete),
              ),
            ),
          ],
        ),
      ),
      actions: [
        Semantics(
          identifier: SemanticsIds.cardDetailDoneButton,
          child: FilledButton(onPressed: _close, child: Text(l10n.cardsDone)),
        ),
      ],
      children: [
        CardFace(
          data: faceOf(card),
          minHeight: 220,
          child: Padding(
            padding: const EdgeInsets.only(top: 24),
            // Dark bars on white in both themes: that is what scanners read.
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Palet.putih,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    Semantics(
                      identifier: SemanticsIds.cardDetailBarcodeImage,
                      image: true,
                      label: card.number,
                      child: ExcludeSemantics(child: BarcodeView(card: card)),
                    ),
                    Semantics(
                      identifier: SemanticsIds.cardDetailNumberText,
                      child: Text(
                        card.displayNumber,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium!.copyWith(
                          color: Palet.tinta,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.cardsDetailHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
