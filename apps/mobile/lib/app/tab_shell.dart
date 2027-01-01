import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/design/loading.dart';
import '../core/design/nav_bar.dart';
import '../core/design/simpul_page.dart';
import '../core/semantics_ids.dart';
import '../core/speech.dart';
import '../features/money_view/money_view_provider.dart';
import '../features/wallet/presentation/add_sheet.dart' show addWallet;
import '../features/wallet/presentation/wallet_screen.dart'
    show memberViewProvider;
import '../l10n/gen/app_localizations.dart';
import 'add_menu.dart';

/// The four tabs under the bead bar; Add opens above them. Until the
/// server's money has loaded once, the tabs wait or offer a retry.
class TabShell extends ConsumerStatefulWidget {
  const TabShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<TabShell> createState() => _TabShellState();
}

class _TabShellState extends ConsumerState<TabShell> {
  /// The card of Add is open: the bead is under Add as long.
  var _adding = false;

  Future<void> _add() async {
    setState(() => _adding = true);
    final l10n = AppLocalizations.of(context);
    final member = ref.read(memberViewProvider);
    final (AddHere, VoidCallback)? here = switch (widget.shell.currentIndex) {
      1 when member => (
        (icon: Icons.card_membership, label: l10n.addMenuCard),
        () => context.push('/cards/new'),
      ),
      1 => (
        (
          icon: Icons.account_balance_wallet_outlined,
          label: l10n.addMenuWallet,
        ),
        () => addWallet(context),
      ),
      3 => (
        (icon: Icons.flag_outlined, label: l10n.addMenuGoal),
        () => context.push('/targets/new'),
      ),
      _ => null,
    };
    final choice = await showAddMenu(
      context,
      voice: ref.read(speechAvailableProvider).value ?? false,
      here: here?.$1,
    );
    if (!mounted) return;
    setState(() => _adding = false);
    switch (choice) {
      case null:
        break;
      case AddChoice.here:
        here?.$2();
      case AddChoice.manual:
        context.push('/add');
      case AddChoice.asset:
        context.push('/wallet/assets/new');
      case AddChoice.bill:
        context.push('/bills/new');
      case AddChoice.quick:
        context.push('/add?way=quick');
      case AddChoice.voice:
        context.push('/add?way=voice');
    }
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    final l10n = AppLocalizations.of(context);
    final load = ref.watch(moneyLoadProvider);
    void retry() => ref.invalidate(serverMoneyProvider);
    // Known by the time Add is pressed, so its card opens at once.
    ref.watch(speechAvailableProvider);
    final items = <NavItem>[
      (
        id: SemanticsIds.navHomeTab,
        label: l10n.navHome,
        icon:
            'M0 6.7L8 0L16 6.7L16 14C16 14.8 15.3 15.5 14.5 15.5L1.5 15.5C0.7 '
            '15.5 0 14.8 0 14L0 6.7Z M5.5 15.5L5.5 10L10.5 10L10.5 15.5',
        at: const Offset(4, 4.25),
      ),
      (
        id: SemanticsIds.navWalletTab,
        label: l10n.navWallet,
        icon:
            'M1.5 0L14 0 M17 5L13 5C11.9 5 11 5.9 11 7L11 7.5C11 8.6 11.9 9.5 '
            '13 9.5L17 9.5 M0 2.5C0 1.1 1.1 0 2.5 0L14.5 0C15.9 0 17 1.1 17 '
            '2.5L17 11C17 12.4 15.9 13.5 14.5 13.5L2.5 13.5C1.1 13.5 0 12.4 0 '
            '11L0 2.5Z',
        at: const Offset(3.5, 5.25),
      ),
      (
        id: SemanticsIds.navAddButton,
        label: l10n.navAdd,
        icon: 'M6.5 0L6.5 13 M0 6.5L13 6.5',
        at: const Offset(5.5, 5.5),
      ),
      (
        id: SemanticsIds.navActivityTab,
        label: l10n.navActivity,
        icon:
            // A list, not two arrows: those mean a transfer.
            'M0 1.5L1 1.5 M5 1.5L16 1.5 M0 7.5L1 7.5 M5 7.5L16 7.5 '
            'M0 13.5L1 13.5 M5 13.5L12 13.5',
        at: const Offset(4, 5),
      ),
      (
        id: SemanticsIds.navGoalsTab,
        label: l10n.navGoals,
        icon:
            'M1 17L1 0 M1 1.5L12.5 1.5C13.3 1.5 13.8 2.4 13.3 3.1L11.5 6L13.3 '
            '8.9C13.8 9.6 13.3 10.5 12.5 10.5L1 10.5',
        at: const Offset(5, 3.5),
      ),
    ];
    // Add sits between the second and third branch.
    final selected = shell.currentIndex >= SimpulNavBar.addIndex
        ? shell.currentIndex + 1
        : shell.currentIndex;

    final stale = load.hasValue && load.hasError;
    final body = load.hasValue
        // One tree with or without the banner, so the tabs keep their state.
        ? Column(
            children: [
              if (stale)
                SafeArea(bottom: false, child: _StaleBanner(onRetry: retry)),
              Expanded(
                // Its own container: a route's BlockSemantics would
                // otherwise drop the banner painted before it.
                child: Semantics(
                  container: true,
                  // The context below the Scaffold: its bottom padding holds
                  // the height of the bar that floats over the tabs.
                  child: Builder(
                    builder: (context) => MediaQuery.removePadding(
                      context: context,
                      removeTop: stale,
                      child: _TabMotion(
                        index: shell.currentIndex,
                        child: shell,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          )
        : load.isLoading
        ? _FirstLoad(tab: shell.currentIndex, onRetry: retry)
        : _LoadFailed(onRetry: retry);

    return Scaffold(
      body: body,
      // Content scrolls behind the bar; screens keep clear of it by SafeArea.
      extendBody: true,
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(
          SimpulNavBar.margin,
          4,
          SimpulNavBar.margin,
          SimpulNavBar.lift(MediaQuery.paddingOf(context).bottom),
        ),
        child: SimpulNavBar(
          items: items,
          selected: _adding ? SimpulNavBar.addIndex : selected,
          onTap: (i) {
            if (i == SimpulNavBar.addIndex) {
              _add();
              return;
            }
            final branch = i > SimpulNavBar.addIndex ? i - 1 : i;
            shell.goBranch(
              branch,
              initialLocation: branch == shell.currentIndex,
            );
          },
        ),
      ),
    );
  }
}

/// The tab picked comes in from its side of the bar.
class _TabMotion extends StatefulWidget {
  const _TabMotion({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_TabMotion> createState() => _TabMotionState();
}

class _TabMotionState extends State<_TabMotion>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    value: 1,
  );
  late final _in = CurvedAnimation(parent: _clock, curve: Curves.easeOutCubic);
  var _side = 1.0;

  @override
  void didUpdateWidget(_TabMotion old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index || MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _side = widget.index > old.index ? 1 : -1;
    _clock.forward(from: 0);
  }

  @override
  void dispose() {
    _in.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    // Never fully gone: a screen reader would lose the page for a moment.
    opacity: _in.drive(Tween(begin: 0.2, end: 1)),
    child: AnimatedBuilder(
      animation: _in,
      builder: (context, child) => Transform.translate(
        offset: Offset(48 * _side * (1 - _in.value), 0),
        child: child,
      ),
      child: RepaintBoundary(child: widget.child),
    ),
  );
}

/// The shape of a tab before the money has loaded once.
class _FirstLoad extends StatelessWidget {
  const _FirstLoad({required this.tab, required this.onRetry});

  final int tab;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: SimpulPage.maxWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          child: Loading(
            // Another tab keeps the time: it waits for the same answer.
            onRetry: onRetry,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: tab == 0 ? _home : _list,
            ),
          ),
        ),
      ),
    ),
  );

  static const _home = <Widget>[
    Row(
      spacing: 12,
      children: [
        Bone.circle(44),
        Bone(width: 104),
        Spacer(),
        Bone(width: 88, height: 32, radius: 16),
      ],
    ),
    Center(child: Bone(width: 72, height: 10, radius: 5)),
    Center(child: Bone(width: 208, height: 36, radius: 12)),
    SkeletonRows(1),
    SkeletonCard(),
    Row(
      spacing: 10,
      children: [
        Expanded(child: SkeletonCard()),
        Expanded(child: SkeletonCard()),
      ],
    ),
    SkeletonRows(3),
  ];

  static const _list = <Widget>[
    Bone(width: 128, height: 28, radius: 10),
    SkeletonCard(),
    SkeletonRows(4),
  ];
}

/// The first load failed: nothing to show yet.
class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(l10n.moneyLoadFailed, textAlign: TextAlign.center),
            ),
            Semantics(
              identifier: SemanticsIds.tabsLoadRetryButton,
              child: FilledButton(
                onPressed: onRetry,
                child: Text(l10n.moneyRetry),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A reload failed: the last good numbers stay usable below.
class _StaleBanner extends StatelessWidget {
  const _StaleBanner({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 8, 4),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  l10n.moneyStale,
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: colors.onErrorContainer,
                  ),
                ),
              ),
            ),
            Semantics(
              identifier: SemanticsIds.tabsBannerRetryButton,
              child: TextButton(
                onPressed: onRetry,
                child: Text(l10n.moneyRetry),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
