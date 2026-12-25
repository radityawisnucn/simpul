import 'package:flutter/material.dart';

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
