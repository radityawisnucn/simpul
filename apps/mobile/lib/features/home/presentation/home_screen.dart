import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../auth/presentation/session_controller.dart';
import '../../auth/presentation/set_password_controller.dart';

/// Placeholder until onboarding (TKT-07).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(sessionControllerProvider).value;
    final saved = ref.watch(setPasswordControllerProvider).value ?? false;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (me != null)
                Semantics(
                  identifier: SemanticsIds.homeGreetingText,
                  child: Text(l10n.homeGreeting(me.displayName)),
                ),
              if (saved)
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Semantics(
                    identifier: SemanticsIds.homePasswordSavedText,
                    child: Text(l10n.passwordSaved),
                  ),
                )
              // Demo users cannot set a password (403 DEMO_RESTRICTED).
              else if (me != null && !me.hasPassword && !me.isDemo)
                const _SetPasswordForm(),
              const SizedBox(height: 24),
              Semantics(
                identifier: SemanticsIds.homeLogoutButton,
                child: OutlinedButton(
                  onPressed: () =>
                      ref.read(sessionControllerProvider.notifier).logout(),
                  child: Text(l10n.logout),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// First password for a Google-only user. Changing it is TKT-05.
class _SetPasswordForm extends ConsumerStatefulWidget {
  const _SetPasswordForm();

  @override
  ConsumerState<_SetPasswordForm> createState() => _SetPasswordFormState();
}

class _SetPasswordFormState extends ConsumerState<_SetPasswordForm> {
  final _password = TextEditingController();
  String? _clientError;

  /// Edited since the last submit; the error shown is stale.
  bool _edited = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit(AppLocalizations l10n) {
    final password = _password.text;
    setState(() {
      _clientError = password.runes.length < minPasswordLength
          ? l10n.passwordTooShort
          : null;
      _edited = false;
    });
    if (_clientError != null) return;
    ref.read(setPasswordControllerProvider.notifier).submit(password);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(setPasswordControllerProvider);
    final serverField = shownFieldErrors(l10n, state.error, const {
      'newPassword',
    })['newPassword'];
    final formError = formMessage(l10n, state.error, const {}, {
      'newPassword': ?serverField,
    });

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.setPasswordHint),
            const SizedBox(height: 8),
            Semantics(
              identifier: SemanticsIds.homeNewPasswordInput,
              child: TextField(
                controller: _password,
                onChanged: (_) {
                  if (!_edited) setState(() => _edited = true);
                },
                obscureText: true,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: (_) => _submit(l10n),
                decoration: InputDecoration(
                  labelText: l10n.fieldNewPassword,
                  errorText: _edited
                      ? null
                      : _clientError ?? serverField ?? formError,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              identifier: SemanticsIds.homeSetPasswordButton,
              child: FilledButton(
                onPressed: state.isLoading ? null : () => _submit(l10n),
                child: Text(l10n.setPassword),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
