import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/design/nav_bar.dart';
import '../core/semantics_ids.dart';
import '../l10n/gen/app_localizations.dart';

/// The four tabs under the bead bar; Add opens above them.
class TabShell extends StatelessWidget {
  const TabShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
            'M1.5 3.5L14 3.5 M10.5 0L14 3.5L10.5 7 M12.5 13.5L0 13.5 '
            'M3.5 10L0 13.5L3.5 17',
        at: const Offset(5, 3.5),
      ),
      (
        id: SemanticsIds.navWealthTab,
        label: l10n.navWealth,
        icon: 'M0 10L6 4L9.5 7.5L16 0 M11 0L16 0L16 5',
        at: const Offset(4, 7),
      ),
    ];
    // Add sits between the second and third branch.
    final selected = shell.currentIndex >= SimpulNavBar.addIndex
        ? shell.currentIndex + 1
        : shell.currentIndex;

    return Scaffold(
      body: shell,
      // Content scrolls behind the bar; screens keep clear of it by SafeArea.
      extendBody: true,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: SimpulNavBar(
            items: items,
            selected: selected,
            onTap: (i) {
              if (i == SimpulNavBar.addIndex) {
                context.push('/add');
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
      ),
    );
  }
}
