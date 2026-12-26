import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/locale_controller.dart' show localeStorageProvider;
import '../../../core/design/select_field.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';

/// How the Target tab lays the goals out.
enum GoalsView {
  ticket(Icons.confirmation_number_outlined),
  stack(Icons.view_agenda_outlined),
  wheel(Icons.format_list_numbered_rtl);

  const GoalsView(this.icon);

  final IconData icon;
}

/// A new name since the tickets came (ADR-0041): everyone starts on them once.
const _key = 'goals_layout';

/// The view picked on this device.
class GoalsViewController extends AsyncNotifier<GoalsView> {
  @override
  Future<GoalsView> build() async {
    String? name;
    try {
      name = await ref.read(localeStorageProvider).read(key: _key);
    } on Object {
      // Unreadable storage: the first view.
    }
    return GoalsView.values.asNameMap()[name] ?? GoalsView.ticket;
  }

  Future<void> pick(GoalsView view) async {
    state = AsyncData(view);
    try {
      await ref.read(localeStorageProvider).write(key: _key, value: view.name);
    } on Object {
      // The pick still holds for this session.
    }
  }
}

final goalsViewProvider = AsyncNotifierProvider<GoalsViewController, GoalsView>(
  GoalsViewController.new,
);

/// The pill that changes the view.
class GoalsViewPill extends StatelessWidget {
  const GoalsViewPill({super.key, required this.view, required this.onPick});

  final GoalsView view;
  final ValueChanged<GoalsView> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    String name(GoalsView v) => switch (v) {
      GoalsView.ticket => l10n.goalsViewTicket,
      GoalsView.stack => l10n.goalsViewStack,
      GoalsView.wheel => l10n.goalsViewWheel,
    };
    return Semantics(
      identifier: SemanticsIds.goalsViewButton,
      child: PopupMenuButton<GoalsView>(
        tooltip: l10n.goalsView,
        initialValue: view,
        position: PopupMenuPosition.under,
        color: colors.surface,
        shape: menuShape,
        borderRadius: BorderRadius.circular(22),
        onSelected: onPick,
        itemBuilder: (context) => [
          for (final v in GoalsView.values)
            PopupMenuItem(
              value: v,
              child: MenuRow(
                id: '${SemanticsIds.goalsViewItem}.${v.name}',
                label: name(v),
                leading: Icon(v.icon, size: 20, color: colors.onSurface),
                selected: v == view,
              ),
            ),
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
              Icon(view.icon, size: 18, color: colors.onSurface),
              Text(name(view), style: theme.textTheme.titleMedium),
              Icon(Icons.unfold_more, size: 18, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
