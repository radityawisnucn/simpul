import 'package:flutter/material.dart';

import '../../../core/design/notched_card.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'accounts.dart';

/// What the entry sheet records.
enum EntryKind { expense, income, transfer }

/// The pill in the head of the entry sheet; a small menu opens under it.
class KindPill extends StatelessWidget {
  const KindPill({super.key, required this.kind, required this.onKind});

  final EntryKind kind;

  /// Null while the entry is being sent.
  final ValueChanged<EntryKind>? onKind;

  static const _icons = {
    EntryKind.expense: Icons.arrow_upward,
    EntryKind.income: Icons.arrow_downward,
    EntryKind.transfer: Icons.swap_horiz,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    String name(EntryKind k) => switch (k) {
      EntryKind.expense => l10n.addExpense,
      EntryKind.income => l10n.addIncome,
      EntryKind.transfer => l10n.addTransfer,
    };
    return Semantics(
      identifier: SemanticsIds.addKindButton,
      child: PopupMenuButton<EntryKind>(
        enabled: onKind != null,
        tooltip: l10n.addKind,
        position: PopupMenuPosition.under,
        color: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        onSelected: (k) {
          if (k != kind) onKind?.call(k);
        },
        itemBuilder: (context) => [
          for (final k in EntryKind.values) ...[
            if (k == EntryKind.transfer) const PopupMenuDivider(),
            PopupMenuItem(
              value: k,
              child: Semantics(
                identifier: '${SemanticsIds.addKindItem}.${k.name}',
                selected: k == kind,
                child: Row(
                  spacing: 12,
                  children: [
                    Icon(_icons[k], size: 20, color: colors.onSurface),
                    Expanded(
                      child: Text(name(k), style: theme.textTheme.bodyLarge),
                    ),
                    if (k == kind)
                      Icon(Icons.check, size: 20, color: colors.onSurface),
                  ],
                ),
              ),
            ),
          ],
        ],
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color: colors.surface,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Icon(_icons[kind], size: 18, color: colors.onSurface),
              Flexible(
                child: Text(name(kind), style: theme.textTheme.titleMedium),
              ),
              Icon(Icons.unfold_more, size: 18, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows its current choice and opens or closes the choices in the sheet.
class PickPill extends StatelessWidget {
  const PickPill({
    super.key,
    required this.id,
    required this.label,
    required this.open,
    required this.onTap,
    this.leading,
  });

  final String id;
  final String label;
  final bool open;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      identifier: id,
      expanded: open,
      child: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: colors.surface,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: StadiumBorder(
            side: BorderSide(
              color: open ? colors.onSurface : colors.outlineVariant,
            ),
          ),
          textStyle: theme.textTheme.bodyMedium!.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        onPressed: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            if (leading != null) SizedBox(width: 32, child: leading),
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            AnimatedRotation(
              turns: open ? 0.5 : 0,
              duration: const Duration(milliseconds: 200),
              child: const Icon(Icons.expand_more, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}

/// The choices of one [PickPill], drawn where the keypad was.
class PickPanel<T> extends StatelessWidget {
  const PickPanel({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
    required this.onPick,
    required this.onClose,
  });

  final String title;
  final List<PickOption<T>> options;
  final bool Function(T) selected;
  final ValueChanged<T> onPick;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 4, 0),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: theme.textTheme.titleMedium),
                  ),
                ),
                Semantics(
                  identifier: SemanticsIds.addPickCloseButton,
                  child: IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    tooltip: AppLocalizations.of(context).pickClose,
                    onPressed: onClose,
                  ),
                ),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 280),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final o in options)
                    MergeSemantics(
                      child: Semantics(
                        identifier: o.id,
                        button: true,
                        selected: selected(o.result),
                        child: InkWell(
                          onTap: () => onPick(o.result),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 52),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: Row(
                                spacing: 12,
                                children: [
                                  ?o.leading,
                                  Expanded(
                                    child: Text(
                                      o.label,
                                      style: theme.textTheme.bodyLarge,
                                    ),
                                  ),
                                  if (o.value != null)
                                    Text(
                                      o.value!,
                                      style: theme.textTheme.bodyMedium!
                                          .copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                  if (selected(o.result))
                                    Icon(
                                      Icons.check,
                                      size: 20,
                                      color: colors.onSurface,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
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

/// Swaps the keypad and a [PickPanel] in place.
class PadSwitcher extends StatelessWidget {
  const PadSwitcher({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: const Duration(milliseconds: 220),
    curve: Curves.easeOutCubic,
    alignment: Alignment.topCenter,
    child: AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: child,
    ),
  );
}

/// One side of a move on its own card (ADR-0033): where, what is there and
/// how much. The source is pale, the target dark.
class MoveSide extends StatelessWidget {
  const MoveSide({
    super.key,
    required this.from,
    required this.label,
    required this.place,
    required this.held,
    required this.amount,
    required this.amountId,
    required this.typing,
    required this.onAmount,
    this.part,
  });

  final bool from;
  final String label;

  /// Picks the account or asset, and [part] what of it.
  final Widget place;
  final Widget? part;
  final String held;
  final String amount;
  final String amountId;

  /// The keypad types into this amount.
  final bool typing;
  final VoidCallback onAmount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = from ? Palet.tinta : Palet.putih;
    final soft = ink.withValues(alpha: 0.72);
    return NotchedCard(
      color: from ? Palet.amethyst100 : Palet.amethyst900,
      top: from ? 10 : 0,
      bottom: from ? 0 : 10,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.bodyMedium!.copyWith(color: soft),
                  ),
                ),
                ExcludeSemantics(
                  child: Icon(
                    from
                        ? Icons.file_upload_outlined
                        : Icons.file_download_outlined,
                    size: 20,
                    color: soft,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: CustomPaint(
                size: const Size.fromHeight(0),
                painter: DashedPainter(ink.withValues(alpha: 0.28), width: 1),
              ),
            ),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  flex: 5,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: place,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    held,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall!.copyWith(color: soft),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              spacing: 12,
              children: [
                if (part != null)
                  Expanded(
                    flex: 4,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: part,
                    ),
                  ),
                Expanded(
                  flex: 5,
                  child: Semantics(
                    container: true,
                    identifier: amountId,
                    button: true,
                    selected: typing,
                    liveRegion: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: onAmount,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        alignment: Alignment.centerRight,
                        // The amount the keypad types into.
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: typing ? ink : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            amount,
                            style: theme.textTheme.headlineMedium!.copyWith(
                              color: ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Both [sides] of a move, with the button that turns it around between them;
/// no [turnId], no button.
class MovePair extends StatelessWidget {
  const MovePair({
    super.key,
    required this.sides,
    required this.turnId,
    required this.onTurn,
  });

  final List<Widget> sides;
  final String? turnId;
  final VoidCallback? onTurn;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: sides,
        ),
        if (turnId != null)
          Semantics(
            container: true,
            identifier: turnId,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: colors.surface,
                foregroundColor: colors.onSurface,
                minimumSize: const Size(120, 44),
                shape: const StadiumBorder(),
              ),
              onPressed: onTurn,
              icon: const Icon(Icons.swap_vert, size: 20),
              label: Text(AppLocalizations.of(context).transferSwap),
            ),
          ),
      ],
    );
  }
}
