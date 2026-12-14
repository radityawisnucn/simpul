import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import 'delete_account_dialog.dart';

/// S63: only the rows that do something.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final me = ref.watch(sessionControllerProvider).value;
    // Demo users cannot change a password or delete (BR-42, 403).
    final ownsAccount = me != null && !me.isDemo;

    Widget section(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.titleMedium),
      ),
    );

    return SimpulPage(
      compact: true,
      title: l10n.settings,
      backId: SemanticsIds.settingsBackButton,
      onBack: context.canPop() ? () => context.pop() : null,
      children: [
        section(l10n.settingsYou),
        RowCard(
          children: [
            NavRow(label: l10n.settingsProfile, value: me?.displayName ?? ''),
          ],
        ),
        section(l10n.settingsData),
        RowCard(
          children: [
            if (ownsAccount)
              NavRow(
                id: SemanticsIds.settingsPasswordButton,
                label: l10n.changePassword,
                onTap: () => context.push('/settings/password'),
              ),
            NavRow(
              id: SemanticsIds.homeLogoutButton,
              label: l10n.logout,
              onTap: () =>
                  ref.read(sessionControllerProvider.notifier).logout(),
            ),
            if (ownsAccount)
              NavRow(
                id: SemanticsIds.homeDeleteAccountButton,
                label: l10n.deleteAccount,
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) =>
                      DeleteAccountDialog(hasPassword: me.hasPassword),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        // FR-SEC-02 wording.
        Text(
          l10n.welcomeNotice,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
