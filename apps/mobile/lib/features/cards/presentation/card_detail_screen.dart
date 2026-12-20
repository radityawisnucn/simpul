import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/simpul_page.dart';
import '../../../core/design/tokens.dart';
import '../../../core/platform_capabilities.dart';
import '../../../core/screen_brightness.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/member_card.dart';
import 'barcode_painter.dart';
import 'card_face.dart';
import 'cards_controller.dart';
import 'cards_messages.dart';

enum _Action { favorite, moveUp, moveDown, edit, copy, delete }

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
  // Read once: a provider is not reachable from dispose.
  late final ScreenBrightness _brightness;
  late final bool _raisesBrightness;

  @override
  void initState() {
    super.initState();
    _brightness = ref.read(screenBrightnessProvider);
    _raisesBrightness = ref.read(platformCapabilitiesProvider).canSetBrightness;
    if (_raisesBrightness) _brightness.setMax();
  }

  @override
  void dispose() {
    if (_raisesBrightness) _brightness.restore();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/cards');

  /// Runs a write; a failure is said in a snack bar with what to do next.
  Future<bool> _try(Future<void> Function() write) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      await write();
      return true;
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(cardsFailureText(l10n, e))),
      );
      return false;
    }
  }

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
    final controller = ref.read(cardsProvider.notifier);
    if (await _try(() => controller.remove(card.id)) && mounted) _close();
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
    final cards = ref.watch(cardsProvider).value?.cards ?? const [];
    final index = cards.indexWhere((c) => c.id == widget.id);
    final card = _card = index < 0 ? _card : cards[index];
    if (card == null) return const SizedBox.shrink();
    final controller = ref.read(cardsProvider.notifier);
    // A card moves only among those of its own kind (favourite or not).
    final canMoveUp = index > 0 && cards[index - 1].favorite == card.favorite;
    final canMoveDown =
        index >= 0 &&
        index < cards.length - 1 &&
        cards[index + 1].favorite == card.favorite;
    final drawable =
        card.format != CodeFormat.qr &&
        validateCardNumber(card.number, card.format) == null;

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
            _Action.favorite => _try(() => controller.toggleFavorite(card.id)),
            _Action.moveUp => _try(() => controller.move(card.id, -1)),
            _Action.moveDown => _try(() => controller.move(card.id, 1)),
            _Action.edit => context.push('/cards/${card.id}/edit'),
            _Action.copy => _copy(card),
            _Action.delete => _delete(card),
          },
          itemBuilder: (context) => [
            _item(
              _Action.favorite,
              SemanticsIds.cardDetailFavoriteItem,
              card.favorite ? l10n.cardsFavoriteRemove : l10n.cardsFavoriteAdd,
            ),
            if (canMoveUp)
              _item(
                _Action.moveUp,
                SemanticsIds.cardDetailMoveUpItem,
                l10n.cardsMoveUp,
              ),
            if (canMoveDown)
              _item(
                _Action.moveDown,
                SemanticsIds.cardDetailMoveDownItem,
                l10n.cardsMoveDown,
              ),
            _item(
              _Action.edit,
              SemanticsIds.cardDetailEditItem,
              l10n.cardsEdit,
            ),
            _item(
              _Action.copy,
              SemanticsIds.cardDetailCopyItem,
              l10n.cardsCopyNumber,
            ),
            _item(
              _Action.delete,
              SemanticsIds.cardDetailDeleteItem,
              l10n.cardsDelete,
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
                    if (drawable)
                      Semantics(
                        identifier: SemanticsIds.cardDetailBarcodeImage,
                        image: true,
                        label: card.number,
                        child: ExcludeSemantics(child: BarcodeView(card: card)),
                      )
                    else
                      Semantics(
                        identifier: SemanticsIds.cardDetailCodeUnavailableText,
                        container: true,
                        child: Text(
                          l10n.cardsCodeUnavailable,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium!.copyWith(
                            color: Palet.tinta,
                          ),
                        ),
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
        Semantics(
          identifier: SemanticsIds.cardDetailHintText,
          container: true,
          child: Text(
            _raisesBrightness
                ? l10n.cardsBrightnessRaised
                : l10n.cardsDetailHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  PopupMenuItem<_Action> _item(_Action value, String id, String label) =>
      PopupMenuItem(
        value: value,
        child: Semantics(identifier: id, child: Text(label)),
      );
}
