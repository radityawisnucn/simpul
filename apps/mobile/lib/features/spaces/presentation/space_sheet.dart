import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:simpul_api/simpul_api.dart' show Space;

import '../../../core/api_error.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/session_controller.dart';

/// Asked again each time the sheet opens.
final spacesProvider = FutureProvider.autoDispose<List<Space>>((ref) {
  ref.watch(sessionControllerProvider.select((s) => s.value?.id));
  return ref.watch(authRepositoryProvider).spaces();
}, retry: (_, _) => null);

/// As many as the server allows, the main one included.
const maxSpaces = 5;

/// Switch, add, and the way to More (ADR-0030). [more] is left out during
/// setup, where More cannot be reached.
Future<void> showSpaceSheet(BuildContext context, {bool more = true}) =>
    showSimpulSheet<void>(context, (_) => _SpaceSheet(more: more));

class _SpaceSheet extends ConsumerStatefulWidget {
  const _SpaceSheet({required this.more});

  final bool more;

  @override
  ConsumerState<_SpaceSheet> createState() => _SpaceSheetState();
}

class _SpaceSheetState extends ConsumerState<_SpaceSheet> {
  final _name = TextEditingController();
  var _adding = false;
  String? _error;

  /// The Space being switched to, or '' while one is being created.
  String? _busy;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _switch(String id) => _run(id, () async {
    await ref.read(sessionControllerProvider.notifier).switchSpace(id);
  });

  Future<void> _create() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = AppLocalizations.of(context).spaceNameRequired);
      return;
    }
    // Read now: the sheet can be closed while the Space is being made.
    final session = ref.read(sessionControllerProvider.notifier);
    await _run('', () async {
      final made = await ref.read(authRepositoryProvider).createSpace(name);
      // Made even when the switch below fails: the list must show it.
      if (mounted) {
        ref.invalidate(spacesProvider);
        _adding = false;
      }
      await session.switchSpace(made.id);
    });
  }

  Future<void> _run(String busy, Future<void> Function() call) async {
    if (_busy != null) return;
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final router = GoRouter.of(context);
    setState(() {
      _busy = busy;
      _error = null;
    });
    try {
      await call();
      if (!mounted) return;
      navigator.pop();
      // The router sends a Space without setup on to setup.
      router.go('/home');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = null;
        _error = problemCode(e) == 'LIMIT_REACHED'
            ? l10n.spaceLimit
            : l10n.spaceSwitchFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
    final me = ref.watch(sessionControllerProvider).value;
    final spaces = ref.watch(spacesProvider);
    final list = spaces.value;

    Widget row({
      required String id,
      required Widget leading,
      required String title,
      String? detail,
      Widget? trailing,
      bool selected = false,
      VoidCallback? onTap,
    }) => MergeSemantics(
      child: Semantics(
        identifier: id,
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              spacing: 12,
              children: [
                leading,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      if (detail != null) Text(detail, style: muted),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );

    Widget badge(Widget child, {bool filled = false}) => Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? colors.primary : colors.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );

    const spinner = SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(strokeWidth: 2),
    );

    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.spaceCloseButton,
        onClose: () => Navigator.pop(context),
        middle: Text(l10n.spacesTitle, style: theme.textTheme.titleMedium),
      ),
      children: [
        if (list == null && spaces.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (list == null) ...[
          Text(l10n.spaceLoadFailed, textAlign: TextAlign.center),
          Semantics(
            identifier: SemanticsIds.spaceRetryButton,
            child: TextButton(
              onPressed: () => ref.invalidate(spacesProvider),
              child: Text(l10n.moneyRetry),
            ),
          ),
        ] else
          RowCard(
            children: [
              for (final s in list)
                row(
                  id: '${SemanticsIds.spaceItem}.${s.id}',
                  leading: badge(
                    Text(
                      (s.name ?? me?.displayName ?? l10n.spaceMain).characters
                          .take(1)
                          .toString()
                          .toUpperCase(),
                      textScaler: TextScaler.noScaling,
                      style: theme.textTheme.titleMedium!.copyWith(
                        color: s.id == me?.id
                            ? colors.onPrimary
                            : colors.onSurface,
                      ),
                    ),
                    filled: s.id == me?.id,
                  ),
                  title: s.name ?? l10n.spaceMain,
                  detail: s.isOnboarded ? null : l10n.spaceSetup,
                  selected: s.id == me?.id,
                  trailing: _busy == s.id
                      ? spinner
                      : s.id == me?.id
                      ? const Icon(Icons.check, size: 20)
                      : null,
                  onTap: _busy != null
                      ? null
                      : s.id == me?.id
                      ? () => Navigator.pop(context)
                      : () => _switch(s.id),
                ),
              if (!_adding && list.length < maxSpaces && !(me?.isDemo ?? true))
                row(
                  id: SemanticsIds.spaceNewButton,
                  leading: badge(const Icon(Icons.add, size: 20)),
                  title: l10n.spaceNew,
                  detail: l10n.spaceHint,
                  onTap: () => setState(() => _adding = true),
                ),
            ],
          ),
        if (_adding) ...[
          const SizedBox(height: 12),
          Semantics(
            identifier: SemanticsIds.spaceNameInput,
            child: TextField(
              controller: _name,
              autofocus: true,
              maxLength: 40,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _create(),
              decoration: InputDecoration(
                labelText: l10n.spaceName,
                hintText: l10n.spaceNameHint,
                counterText: '',
              ),
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            identifier: SemanticsIds.spaceCreateButton,
            child: FilledButton(
              onPressed: _busy != null ? null : _create,
              child: _busy == '' ? spinner : Text(l10n.spaceCreate),
            ),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 8),
          Semantics(
            identifier: SemanticsIds.spaceErrorText,
            liveRegion: true,
            child: Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.error),
            ),
          ),
        ],
        if (widget.more) ...[
          const SizedBox(height: 12),
          RowCard(
            children: [
              row(
                id: SemanticsIds.spaceMoreButton,
                leading: badge(const Icon(Icons.more_horiz, size: 20)),
                title: l10n.spaceMore,
                detail: l10n.spaceMoreHint,
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () {
                  final router = GoRouter.of(context);
                  Navigator.pop(context);
                  router.push('/more');
                },
              ),
            ],
          ),
        ],
      ],
    );
  }
}
