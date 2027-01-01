import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/message.dart';
import '../../../core/design/confirm_sheet.dart';
import '../../../core/design/drop_menu.dart';
import '../../../core/design/motion.dart';
import '../../../core/design/tokens.dart';
import '../../../core/platform_capabilities.dart';
import '../../../core/screen_brightness.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/member_card.dart';
import 'barcode_painter.dart';
import 'bought_here.dart';
import 'card_code_page.dart';
import 'card_face.dart';
import 'cards_controller.dart';
import 'cards_messages.dart';

enum _Action { favorite, moveUp, moveDown, delete }

/// Cards under one name, or under none.
typedef CardGroup = ({String? title, List<MemberCard> cards});

/// Puts the number on the clipboard and says so.
Future<void> copyCardNumber(BuildContext context, MemberCard card) async {
  final messenger = ScaffoldMessenger.of(context);
  final copied = AppLocalizations.of(context).cardsCopied;
  await Clipboard.setData(ClipboardData(text: card.number));
  showMessage(messenger, copied, body: card.number, icon: Icons.copy);
}

/// The member cards as stacks. A tap opens a card where it lies and folds the
/// rest away; the next one turns it over to its code (ADR-0078).
class MemberDeck extends ConsumerStatefulWidget {
  const MemberDeck({
    super.key,
    required this.idPrefix,
    required this.groups,
    this.top,
    this.bottom,
    this.open,
  });

  /// Identifier of a card, before its id.
  final String idPrefix;
  final List<CardGroup> groups;

  /// Above and below the stacks; gone while a card is open.
  final Widget? top;
  final Widget? bottom;

  /// The card that is open from the start.
  final String? open;

  @override
  ConsumerState<MemberDeck> createState() => _MemberDeckState();
}

class _MemberDeckState extends ConsumerState<MemberDeck> {
  late String? _open = widget.open;
  var _turned = false;
  var _full = false;
  // Kept so the row under a card does not blank while it folds away.
  MemberCard? _last;
  // Read once: a provider is not reachable from dispose.
  late final ScreenBrightness _brightness;
  late final bool _raisesBrightness;
  var _lit = false;

  /// The card in the air, and its group as it would be if let go now.
  String? _held;
  List<String>? _order;

  @override
  void initState() {
    super.initState();
    _brightness = ref.read(screenBrightnessProvider);
    _raisesBrightness = ref.read(platformCapabilitiesProvider).canSetBrightness;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _light();
  }

  @override
  void didUpdateWidget(MemberDeck old) {
    super.didUpdateWidget(old);
    if (_card == null) _open = null;
    _light();
  }

  @override
  void dispose() {
    if (_lit) _brightness.restore();
    super.dispose();
  }

  /// The open card, or none when it is no longer there.
  MemberCard? get _card => [
    for (final g in widget.groups)
      for (final c in g.cards)
        if (c.id == _open) c,
  ].firstOrNull;

  /// The screen is bright while a code is in sight (FR-CRD-04).
  void _light() {
    final lit =
        _raisesBrightness &&
        // Off while another tab is in front.
        TickerMode.valuesOf(context).enabled &&
        _card != null &&
        (_turned || _full);
    if (lit == _lit) return;
    _lit = lit;
    lit ? _brightness.setMax() : _brightness.restore();
  }

  void _set(VoidCallback change) {
    setState(change);
    _light();
  }

  void _tap(String id) => _set(() {
    _turned = _open == id && !_turned;
    _open = id;
  });

  void _close() => _set(() {
    _open = null;
    _turned = false;
  });

  Future<void> _showFull(MemberCard card) async {
    _set(() => _full = true);
    await showCardCode(context, card, bright: _raisesBrightness);
    if (mounted) _set(() => _full = false);
  }

  /// Runs a write; a failure is said in a snack bar with what to do next.
  Future<void> _try(Future<void> Function() write) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      await write();
    } catch (e) {
      showFailure(messenger, cardsFailureText(l10n, e));
    }
  }

  Future<void> _delete(MemberCard card) async {
    final l10n = AppLocalizations.of(context);
    final sure = await confirmSheet(
      context,
      subject: SizedBox(
        width: 230,
        child: CardFace(
          data: faceOf(card),
          minHeight: 100,
          radius: const BorderRadius.all(Radius.circular(18)),
        ),
      ),
      title: l10n.cardsDeleteTitle(card.name),
      body: l10n.cardsDeleteBody,
      confirmLabel: l10n.cardsDelete,
      confirmId: SemanticsIds.cardDetailDeleteConfirmButton,
      cancelId: SemanticsIds.cardDetailDeleteCancelButton,
    );
    if (!sure || !mounted) return;
    await _try(() => ref.read(cardsProvider.notifier).remove(card.id));
  }

  /// [group] with the held card where it is now.
  List<MemberCard> _shown(CardGroup group) {
    final order = _order;
    if (order == null || !group.cards.any((c) => c.id == order.first)) {
      return group.cards;
    }
    return [for (final id in order) ...group.cards.where((c) => c.id == id)];
  }

  /// The held card is at [top] on the screen, over [target] in [at]. They
  /// change places once it is past the middle of the row of [target]: cards
  /// that are still growing must not send it back.
  void _over(CardGroup group, MemberCard target, double top, BuildContext at) {
    final shown = _shown(group);
    final from = shown.indexWhere((c) => c.id == _held);
    final to = shown.indexOf(target);
    // Within the group, and a favourite among favourites.
    if (from < 0 || from == to || shown[from].favorite != target.favorite) {
      return;
    }
    final box = at.findRenderObject()! as RenderBox;
    final past = top - box.localToGlobal(Offset.zero).dy;
    if (to > from ? past < 0 : past > 0) return;
    HapticFeedback.selectionClick();
    final ids = [for (final c in shown) c.id];
    setState(() => _order = ids..insert(to, ids.removeAt(from)));
  }

  Future<void> _drop() async {
    final order = _order;
    setState(() => _held = null);
    if (order == null) return;
    await _try(() => ref.read(cardsProvider.notifier).reorder(order));
    if (mounted && _order == order) setState(() => _order = null);
  }

  @override
  Widget build(BuildContext context) {
    final card = _card;
    _last = card ?? _last;
    final open = card != null;
    return PopScope(
      canPop: !open,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _close();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.top case final top?) _Fold(gone: open, child: top),
          for (final group in widget.groups) ...[
            if (group.title case final title?)
              _Fold(
                gone: open,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
              ),
            for (final (i, c) in _shown(group).indexed)
              _Fold(
                key: ValueKey(c.id),
                gone: open && c.id != card.id,
                child: _movable(group, c, open, _layer(group, i)),
              ),
          ],
          _Fold(
            gone: !open,
            child: switch (_last) {
              null => const SizedBox.shrink(),
              final last => _under(last),
            },
          ),
          if (widget.bottom case final bottom?)
            _Fold(gone: open, child: bottom),
        ],
      ),
    );
  }

  /// Comes loose when held, and makes way for one that is.
  Widget _movable(CardGroup group, MemberCard card, bool open, Widget child) {
    if (group.cards.length < 2) return child;
    return Builder(
      builder: (at) => DragTarget<String>(
        onWillAcceptWithDetails: (_) => _held != null && _held != card.id,
        onMove: (held) => _over(group, card, held.offset.dy, at),
        builder: (context, _, _) => LayoutBuilder(
          builder: (context, box) => LongPressDraggable<String>(
            data: card.id,
            maxSimultaneousDrags: open ? 0 : 1,
            axis: Axis.vertical,
            onDragStarted: () => setState(() => _held = card.id),
            onDragEnd: (_) => _drop(),
            feedback: _Held(
              width: box.maxWidth,
              child: CardFace(
                data: faceOf(card),
                stacked: true,
                minHeight: 112,
              ),
            ),
            // Stays where it is, or the finger would lose what it is on.
            child: Opacity(opacity: _held == card.id ? 0.25 : 1, child: child),
          ),
        ),
      ),
    );
  }

  /// One card of a stack; the last one lies in front, at full height.
  Widget _layer(CardGroup group, int i) {
    final l10n = AppLocalizations.of(context);
    final cards = _shown(group);
    final card = cards[i];
    final open = card.id == _open;
    final turned = open && _turned;
    final front = i == cards.length - 1;
    final radius = BorderRadius.vertical(
      top: const Radius.circular(22),
      bottom: Radius.circular(front || open ? 22 : 0),
    );
    final height = open
        ? 200.0
        : !front
        ? 64.0
        : group.title == null
        ? 180.0
        : 112.0;
    return Stack(
      children: [
        // The card above shows behind this one's round corners.
        if (i > 0 && !open)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 22,
            child: ColoredBox(color: cardGradientOf(cards[i - 1].color).$2),
          ),
        Semantics(
          identifier: '${widget.idPrefix}.${card.id}',
          container: true,
          button: true,
          hint: !open
              ? null
              : turned
              ? l10n.cardsShowFront
              : l10n.cardsShowCode,
          child: PressScale(
            // The code makes the back higher; what is below slides along.
            child: SmoothSize(
              clipBehavior: Clip.none,
              child: _Turn(
                turned: turned,
                front: TweenAnimationBuilder(
                  tween: Tween(end: height),
                  duration: motionOf(context),
                  curve: motionCurve,
                  builder: (context, height, _) => _Pressable(
                    radius: radius,
                    onTap: () => _tap(card.id),
                    child: CardFace(
                      data: faceOf(card),
                      stacked: i > 0 && !open,
                      minHeight: height,
                      radius: radius,
                    ),
                  ),
                ),
                back: _Pressable(
                  radius: radius,
                  onTap: () => _tap(card.id),
                  child: CardFace(
                    data: faceOf(card),
                    minHeight: 200,
                    radius: radius,
                    child: _CodePanel(card: card),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// What can be done with the open card.
  Widget _under(MemberCard card) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cards = ref.watch(cardsProvider).value?.cards ?? const [];
    final index = cards.indexWhere((c) => c.id == card.id);
    // A card moves only among those of its own kind (favourite or not).
    bool movesTo(int i) =>
        index >= 0 &&
        i >= 0 &&
        i < cards.length &&
        cards[i].favorite == card.favorite;
    final controller = ref.read(cardsProvider.notifier);
    return Column(
      children: [
        const SizedBox(height: 12),
        Semantics(
          identifier: SemanticsIds.cardDetailHintText,
          container: true,
          child: Text(
            !_turned
                ? l10n.cardsTurnToCode
                : _raisesBrightness
                ? l10n.cardsBrightnessRaised
                : l10n.cardsDetailHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Semantics(
                container: true,
                identifier: SemanticsIds.cardDetailFullButton,
                child: FilledButton.icon(
                  onPressed: () => _showFull(card),
                  icon: const Icon(Icons.fullscreen),
                  label: Text(l10n.cardsFull),
                ),
              ),
            ),
            Semantics(
              container: true,
              identifier: SemanticsIds.cardDetailEditButton,
              child: IconButton.filled(
                icon: const Icon(Icons.edit_outlined),
                tooltip: l10n.cardsEdit,
                style: cardsRoundButtonStyle(context),
                onPressed: () => context.push('/cards/${card.id}/edit'),
              ),
            ),
            Semantics(
              container: true,
              identifier: SemanticsIds.cardDetailMenuButton,
              child: DropMenu<_Action>(
                icon: const Icon(Icons.more_horiz),
                tooltip: l10n.cardsMenu,
                style: cardsRoundButtonStyle(context),
                onSelected: (action) => switch (action) {
                  _Action.favorite => _try(
                    () => controller.toggleFavorite(card.id),
                  ),
                  _Action.moveUp => _try(() => controller.move(card.id, -1)),
                  _Action.moveDown => _try(() => controller.move(card.id, 1)),
                  _Action.delete => _delete(card),
                },
                itemBuilder: (context) => [
                  _item(
                    _Action.favorite,
                    SemanticsIds.cardDetailFavoriteItem,
                    card.favorite
                        ? l10n.cardsFavoriteRemove
                        : l10n.cardsFavoriteAdd,
                  ),
                  if (movesTo(index - 1))
                    _item(
                      _Action.moveUp,
                      SemanticsIds.cardDetailMoveUpItem,
                      l10n.cardsMoveUp,
                    ),
                  if (movesTo(index + 1))
                    _item(
                      _Action.moveDown,
                      SemanticsIds.cardDetailMoveDownItem,
                      l10n.cardsMoveDown,
                    ),
                  _item(
                    _Action.delete,
                    SemanticsIds.cardDetailDeleteItem,
                    l10n.cardsDelete,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(
          container: true,
          identifier: SemanticsIds.cardDetailDoneButton,
          child: IconButton.filled(
            icon: const Icon(Icons.keyboard_arrow_down),
            tooltip: l10n.cardsClose,
            style: cardsRoundButtonStyle(context),
            onPressed: _close,
          ),
        ),
        BoughtHere(name: card.name),
      ],
    );
  }

  PopupMenuItem<_Action> _item(_Action action, String id, String label) =>
      PopupMenuItem(
        value: action,
        child: Semantics(identifier: id, child: Text(label)),
      );
}

/// A card in the air: a little larger than it lies.
class _Held extends StatelessWidget {
  const _Held({required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 1, end: 1.04),
    duration: motionOf(context),
    curve: motionCurve,
    builder: (context, scale, child) =>
        Transform.scale(scale: scale, child: child),
    child: SizedBox(
      width: width,
      child: Material(type: MaterialType.transparency, child: child),
    ),
  );
}

/// Shrinks to nothing and back. What is gone cannot be reached or read.
class _Fold extends StatelessWidget {
  const _Fold({super.key, required this.gone, required this.child});

  final bool gone;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: gone,
    child: ExcludeFocus(
      excluding: gone,
      child: ExcludeSemantics(
        excluding: gone,
        child: AnimatedOpacity(
          opacity: gone ? 0 : 1,
          duration: motionOf(context),
          curve: motionCurve,
          child: ClipRect(
            // A card at rest keeps its shade over the one above.
            clipBehavior: gone ? Clip.hardEdge : Clip.none,
            child: AnimatedAlign(
              alignment: Alignment.topCenter,
              heightFactor: gone ? 0 : 1,
              duration: motionOf(context),
              curve: motionCurve,
              child: SizedBox(width: double.infinity, child: child),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Turns over its vertical axis; only the side in sight is built.
class _Turn extends StatelessWidget {
  const _Turn({required this.turned, required this.front, required this.back});

  final bool turned;
  final Widget front;
  final Widget back;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(end: turned ? 1 : 0),
    duration: motionOf(context),
    curve: motionCurve,
    builder: (context, t, _) {
      final behind = t >= 0.5;
      return Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateY((behind ? t - 1 : t) * math.pi),
        child: behind ? back : front,
      );
    },
  );
}

/// A tap anywhere on a card, with a ring on top of its colours for the
/// keyboard. Buttons on the card still get their own taps.
class _Pressable extends StatefulWidget {
  const _Pressable({
    required this.radius,
    required this.onTap,
    required this.child,
  });

  final BorderRadius radius;
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  var _focused = false;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      borderRadius: widget.radius,
      onTap: widget.onTap,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: widget.radius,
          border:
              _focused &&
                  FocusManager.instance.highlightMode ==
                      FocusHighlightMode.traditional
              ? Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 3,
                )
              : null,
        ),
        child: widget.child,
      ),
    ),
  );
}

/// The back of a card: its code on white, and the number with "Copy" beside
/// it. Dark bars on white in both themes: that is what scanners read.
class _CodePanel extends StatelessWidget {
  const _CodePanel({required this.card});

  final MemberCard card;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Palet.putih,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: CardCode(
          card: card,
          imageId: SemanticsIds.cardDetailBarcodeImage,
          missingId: SemanticsIds.cardDetailCodeUnavailableText,
          numberId: SemanticsIds.cardDetailNumberText,
          copyId: SemanticsIds.cardDetailCopyButton,
        ),
      ),
    ),
  );
}

/// The code, or why there is none, over the number and "Copy".
class CardCode extends StatelessWidget {
  const CardCode({
    super.key,
    required this.card,
    required this.imageId,
    required this.missingId,
    required this.numberId,
    required this.copyId,
    this.height = 120,
    this.qrSide = BarcodeView.qrSide,
  });

  final MemberCard card;
  final String imageId;
  final String missingId;
  final String numberId;
  final String copyId;
  final double height;
  final double qrSide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final drawable = validateCardNumber(card.number, card.format) == null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        if (drawable)
          Semantics(
            identifier: imageId,
            container: true,
            image: true,
            label: card.number,
            child: ExcludeSemantics(
              child: BarcodeView(card: card, height: height, side: qrSide),
            ),
          )
        else
          Semantics(
            identifier: missingId,
            container: true,
            child: Text(
              l10n.cardsCodeUnavailable,
              textAlign: TextAlign.center,
              style: text.bodyMedium!.copyWith(color: Palet.tinta),
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // As wide as the button, so the number stays under the code.
            const SizedBox(width: 48),
            Flexible(
              child: Semantics(
                identifier: numberId,
                container: true,
                child: Text(
                  card.displayNumber,
                  textAlign: TextAlign.center,
                  style: text.titleMedium!.copyWith(color: Palet.tinta),
                ),
              ),
            ),
            Semantics(
              identifier: copyId,
              container: true,
              child: IconButton(
                icon: const Icon(Icons.copy_outlined, size: 20),
                color: Palet.tinta,
                tooltip: l10n.cardsCopyNumber,
                onPressed: () => copyCardNumber(context, card),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
