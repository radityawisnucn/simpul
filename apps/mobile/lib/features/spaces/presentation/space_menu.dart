import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:simpul_api/simpul_api.dart' show Space;

import '../../../core/api_error.dart';
import '../../../core/design/confirm_sheet.dart';
import '../../../core/design/loading.dart';
import '../../../core/idempotency_key.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/session_controller.dart';

/// Asked again each time the menu opens.
final spacesProvider = FutureProvider.autoDispose<List<Space>>((ref) {
  ref.watch(sessionControllerProvider.select((s) => s.value?.id));
  return ref.watch(authRepositoryProvider).spaces();
}, retry: (_, _) => null);

/// As many as the server allows, the main one included and the sample not.
const maxSpaces = 5;

/// Drops down from the button of [context]: who is signed in and in which
/// Space, the others, a new one, and the pages without a tab (ADR-0065).
/// [more] is off during setup, where those pages cannot be reached.
Future<void> showSpaceMenu(BuildContext context, {bool more = true}) {
  final box = context.findRenderObject()! as RenderBox;
  final from = box.localToGlobal(Offset.zero) & box.size;
  // A button low on the screen has its menu above it.
  final up = from.center.dy > MediaQuery.sizeOf(context).height / 2;
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black26,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, animation, _) => CustomSingleChildLayout(
      delegate: _Under(
        from,
        up: up,
        bottom:
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom,
      ),
      child: FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          alignment: up ? Alignment.bottomLeft : Alignment.topLeft,
          scale: animation.drive(
            Tween(
              begin: 0.85,
              end: 1.0,
            ).chain(CurveTween(curve: Curves.easeOutCubic)),
          ),
          child: Material(
            color: Theme.of(context).colorScheme.surface,
            elevation: 12,
            shadowColor: Colors.black38,
            borderRadius: BorderRadius.circular(24),
            clipBehavior: Clip.antiAlias,
            child: _SpaceMenu(more: more),
          ),
        ),
      ),
    ),
  );
}

/// Places the menu against the button and keeps it on the screen.
class _Under extends SingleChildLayoutDelegate {
  const _Under(this.from, {required this.up, required this.bottom});

  final Rect from;
  final bool up;

  /// Taken by the keyboard or the system.
  final double bottom;

  static const _gap = 8.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints box) => BoxConstraints(
    maxWidth: box.maxWidth - 32 < 290 ? box.maxWidth - 32 : 290,
    maxHeight:
        (up ? from.top : box.maxHeight - bottom - from.bottom) - 2 * _gap,
  );

  @override
  Offset getPositionForChild(Size size, Size child) => Offset(
    from.left.clamp(16, size.width - child.width - 16),
    up ? from.top - _gap - child.height : from.bottom + _gap,
  );

  @override
  bool shouldRelayout(_Under old) =>
      old.from != from || old.up != up || old.bottom != bottom;
}

class _SpaceMenu extends ConsumerStatefulWidget {
  const _SpaceMenu({required this.more});

  final bool more;

  @override
  ConsumerState<_SpaceMenu> createState() => _SpaceMenuState();
}

class _SpaceMenuState extends ConsumerState<_SpaceMenu> {
  final _name = TextEditingController();
  var _adding = false;
  String? _error;

  /// The Space being switched to or removed, '' while one is being created
  /// and [_sampling] while the sample is.
  String? _busy;
  static const _sampling = 'sample';

  // One key serves every retry: a lost answer must not write twice.
  final _sampleKey = newIdempotencyKey();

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
    // Read now: the menu can be closed while the Space is being made.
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

  Future<void> _openSample() {
    final session = ref.read(sessionControllerProvider.notifier);
    final l10n = AppLocalizations.of(context);
    var made = false;
    return _run(_sampling, () async {
      final sample = await ref
          .read(authRepositoryProvider)
          .createSampleSpace(idempotencyKey: _sampleKey);
      made = true;
      if (mounted) ref.invalidate(spacesProvider);
      await session.switchSpace(sample.id);
    }, failed: () => made ? l10n.spaceSwitchFailed : l10n.spaceSampleFailed);
  }

  Future<void> _remove(Space space, String mainId) async {
    final id = space.id;
    final l10n = AppLocalizations.of(context);
    if (_busy != null) return;
    final sure = await confirmSheet(
      context,
      subject: const SubjectIcon(Icons.workspaces_outline),
      title: space.isSample
          ? l10n.spaceSampleRemoveTitle
          : l10n.spaceRemoveTitle(space.name ?? ''),
      body: space.isSample ? l10n.spaceSampleRemoveBody : l10n.spaceRemoveBody,
      confirmLabel: l10n.spaceSampleRemoveConfirm,
      confirmId: SemanticsIds.spaceSampleConfirmButton,
      cancelId: SemanticsIds.spaceSampleCancelButton,
    );
    if (!sure || !mounted) return;
    final session = ref.read(sessionControllerProvider.notifier);
    final repo = ref.read(authRepositoryProvider);
    final inside = ref.read(sessionControllerProvider).value?.id == id;
    await _run(
      id,
      () async {
        // The server does not remove the Space a session is in.
        if (inside) await session.switchSpace(mainId);
        await repo.deleteSpace(id);
        if (mounted) ref.invalidate(spacesProvider);
      },
      failed: () => l10n.spaceRemoveFailed,
      leave: inside,
    );
  }

  Future<void> _run(
    String busy,
    Future<void> Function() call, {
    String Function()? failed,
    bool leave = true,
  }) async {
    if (_busy != null) return;
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final router = GoRouter.of(context);
    final menu = ModalRoute.of(context)!;
    setState(() {
      _busy = busy;
      _error = null;
    });
    try {
      await call();
      if (!mounted) return;
      if (!leave) {
        setState(() => _busy = null);
        return;
      }
      // Setup and Home are different pages: the router may have replaced the
      // one under the menu by now, menu included. A pop would then take the
      // new page, the last one, and leave the app blank.
      if (!menu.isActive) return;
      menu.isCurrent ? navigator.pop() : navigator.removeRoute(menu);
      // The router sends a Space without setup on to setup.
      router.go('/home');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = null;
        _error = problemCode(e) == 'LIMIT_REACHED'
            ? l10n.spaceLimit
            : failed?.call() ?? l10n.spaceSwitchFailed;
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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

    Widget letter(String of, {bool filled = false}) => badge(
      Text(
        of.characters.take(1).toString().toUpperCase(),
        textScaler: TextScaler.noScaling,
        style: theme.textTheme.titleMedium!.copyWith(
          color: filled ? colors.onPrimary : colors.onSurface,
        ),
      ),
      filled: filled,
    );

    final sample = list?.where((s) => s.isSample).firstOrNull;
    final own = list?.where((s) => !s.isSample).length ?? 0;

    /// The row of a Space ends in the button that removes it. The main one
    /// is the account itself.
    Widget removable(String? id, Widget child) {
      final space = list?.where((s) => s.id == id).firstOrNull;
      if (space == null || space.id == list!.first.id) return child;
      return Row(
        children: [
          Expanded(child: child),
          Semantics(
            identifier: '${SemanticsIds.spaceRemoveButton}.${space.id}',
            child: IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              tooltip: space.isSample
                  ? l10n.spaceSampleRemoveTitle
                  : l10n.spaceRemoveTitle(space.name ?? ''),
              onPressed: _busy != null
                  ? null
                  : () => _remove(space, list.first.id),
            ),
          ),
          const SizedBox(width: 4),
        ],
      );
    }

    final space = me?.spaceName ?? l10n.spaceMain;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          removable(
            me?.id,
            row(
              id: '${SemanticsIds.spaceItem}.${me?.id}',
              leading: letter(me?.displayName ?? space, filled: true),
              title: me?.displayName ?? space,
              detail: me?.displayName == null ? null : space,
              selected: true,
              trailing: const Icon(Icons.check, size: 20),
              onTap: () => Navigator.pop(context),
            ),
          ),
          if (list == null && spaces.isLoading)
            Loading(
              onRetry: () => ref.invalidate(spacesProvider),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  spacing: 12,
                  children: [
                    Bone(width: 40, height: 40, radius: 12),
                    Bone(width: 120),
                  ],
                ),
              ),
            )
          else if (list == null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(l10n.spaceLoadFailed, style: muted),
            ),
            Semantics(
              identifier: SemanticsIds.spaceRetryButton,
              child: TextButton(
                onPressed: () => ref.invalidate(spacesProvider),
                child: Text(l10n.moneyRetry),
              ),
            ),
          ] else ...[
            for (final s in list)
              if (s.id != me?.id)
                removable(
                  s.id,
                  row(
                    id: '${SemanticsIds.spaceItem}.${s.id}',
                    leading: letter(s.name ?? l10n.spaceMain),
                    title: s.name ?? l10n.spaceMain,
                    detail: s.isOnboarded ? null : l10n.spaceSetup,
                    trailing: _busy == s.id ? spinner : null,
                    onTap: _busy != null ? null : () => _switch(s.id),
                  ),
                ),
            if (list.length > 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Text(l10n.spaceMainNote, style: muted),
              ),
            if (own >= maxSpaces)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(l10n.spaceLimit, style: muted),
              )
            else if (!_adding)
              row(
                id: SemanticsIds.spaceNewButton,
                leading: badge(const Icon(Icons.add, size: 20)),
                title: l10n.spaceNew,
                onTap: _busy != null
                    ? null
                    : () => setState(() => _adding = true),
              ),
            if (sample == null && !_adding)
              row(
                id: SemanticsIds.spaceSampleButton,
                leading: badge(
                  const Icon(Icons.auto_stories_outlined, size: 20),
                ),
                title: l10n.spaceSample,
                detail: l10n.spaceSampleHint,
                trailing: _busy == _sampling ? spinner : null,
                onTap: _busy != null ? null : _openSample,
              ),
          ],
          if (_adding)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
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
                  Semantics(
                    identifier: SemanticsIds.spaceCreateButton,
                    child: FilledButton(
                      onPressed: _busy != null ? null : _create,
                      child: _busy == '' ? spinner : Text(l10n.spaceCreate),
                    ),
                  ),
                ],
              ),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Semantics(
                identifier: SemanticsIds.spaceErrorText,
                liveRegion: true,
                child: Text(_error!, style: TextStyle(color: colors.error)),
              ),
            ),
          if (widget.more) ...[
            const Divider(height: 17, indent: 16, endIndent: 16),
            for (final (id, icon, title, path) in [
              (
                SemanticsIds.spaceOverviewButton,
                Icons.dashboard_outlined,
                l10n.overviewTitle,
                '/overview',
              ),
              (
                SemanticsIds.spaceBillsButton,
                Icons.receipt_long_outlined,
                l10n.navBills,
                '/bills',
              ),
              (
                SemanticsIds.spaceCardsButton,
                Icons.card_membership,
                l10n.moreCards,
                '/cards',
              ),
              (
                SemanticsIds.spaceSettingsButton,
                Icons.settings_outlined,
                l10n.settings,
                '/settings',
              ),
            ])
              row(
                id: id,
                leading: badge(Icon(icon, size: 20)),
                title: title,
                onTap: () {
                  final router = GoRouter.of(context);
                  Navigator.pop(context);
                  router.push(path);
                },
              ),
          ],
        ],
      ),
    );
  }
}
