import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/session_controller.dart';
import '../../auth/presentation/set_password_controller.dart';
import 'delete_account_dialog.dart';
import 'password_form.dart';

/// Placeholder until onboarding (TKT-07).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(sessionControllerProvider).value;
    final saved = ref.watch(setPasswordControllerProvider).value;
    // Demo users cannot change a password or delete (BR-42, 403).
    final ownsAccount = me != null && !me.isDemo;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (me != null)
                  Semantics(
                    identifier: SemanticsIds.homeGreetingText,
                    child: Text(l10n.homeGreeting(me.displayName)),
                  ),
                if (saved != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Semantics(
                      identifier: SemanticsIds.homePasswordSavedText,
                      child: Text(
                        saved == PasswordSaved.set
                            ? l10n.passwordSaved
                            : l10n.passwordChanged,
                      ),
                    ),
                  )
                else if (ownsAccount)
                  PasswordForm(hasPassword: me.hasPassword),
                const SizedBox(height: 24),
                Semantics(
                  identifier: SemanticsIds.homeLogoutButton,
                  child: OutlinedButton(
                    onPressed: () =>
                        ref.read(sessionControllerProvider.notifier).logout(),
                    child: Text(l10n.logout),
                  ),
                ),
                if (ownsAccount) ...[
                  const SizedBox(height: 24),
                  Semantics(
                    identifier: SemanticsIds.homeDeleteAccountButton,
                    child: TextButton(
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) =>
                            DeleteAccountDialog(hasPassword: me.hasPassword),
                      ),
                      child: Text(l10n.deleteAccount),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
