import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api_error.dart';
import '../../../core/design/simpul_field.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../auth/presentation/session_controller.dart';
import '../../auth/presentation/set_password_controller.dart';

/// S117: changes the password, asking for the current one when the user has
/// one; a Google-only user sets a first password instead.
class PasswordScreen extends ConsumerStatefulWidget {
  const PasswordScreen({super.key});

  @override
  ConsumerState<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends ConsumerState<PasswordScreen> {
  final _current = TextEditingController();
  final _password = TextEditingController();
  Map<String, String> _clientErrors = const {};

  /// Fields edited since the last submit; their errors are stale.
  Set<String> _edited = {};

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    super.dispose();
  }

  void _markEdited(String field) {
    if (!_edited.contains(field)) setState(() => _edited.add(field));
  }

  void _submit(AppLocalizations l10n, bool hasPassword) {
    final current = _current.text;
    final password = _password.text;
    setState(() {
      _clientErrors = {
        if (hasPassword && current.isEmpty)
          'currentPassword': l10n.fieldRequired,
        if (password.runes.length < minPasswordLength)
          'newPassword': l10n.passwordTooShort,
      };
      _edited = {};
    });
    if (_clientErrors.isNotEmpty) return;
    ref
        .read(setPasswordControllerProvider.notifier)
        .submit(password, current: hasPassword ? current : null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasPassword =
        ref.watch(sessionControllerProvider).value?.hasPassword ?? false;
    final state = ref.watch(setPasswordControllerProvider);
    final saved = state.value;
    final error = state.error;
    final serverFields = {
      ...shownFieldErrors(l10n, error, const {
        'currentPassword',
        'newPassword',
      }),
      if (error != null && problemCode(error) == 'INVALID_CREDENTIALS')
        'currentPassword': l10n.passwordWrong,
    };
    final formError = formMessage(l10n, error, const {}, serverFields);

    String? errorFor(String field) => _edited.contains(field)
        ? null
        : _clientErrors[field] ?? serverFields[field];

    return SimpulPage(
      title: l10n.changePassword,
      subtitle: l10n.setPasswordHint,
      backId: SemanticsIds.settingsPasswordBackButton,
      onBack: () => context.pop(),
      actions: [
        if (saved == null)
          Semantics(
            identifier: SemanticsIds.homeSetPasswordButton,
            child: FilledButton(
              onPressed: state.isLoading
                  ? null
                  : () => _submit(l10n, hasPassword),
              child: Text(l10n.setPassword),
            ),
          ),
      ],
      children: [
        if (saved != null)
          Semantics(
            identifier: SemanticsIds.homePasswordSavedText,
            child: Text(
              saved == PasswordSaved.set
                  ? l10n.passwordSaved
                  : l10n.passwordChanged,
            ),
          )
        else ...[
          if (hasPassword) ...[
            Semantics(
              identifier: SemanticsIds.homeCurrentPasswordInput,
              child: SimpulField(
                label: l10n.fieldCurrentPassword,
                controller: _current,
                password: true,
                toggleId: SemanticsIds.settingsPasswordCurrentToggle,
                autofillHints: const [AutofillHints.password],
                onChanged: (_) => _markEdited('currentPassword'),
                error: errorFor('currentPassword'),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Semantics(
            identifier: SemanticsIds.homeNewPasswordInput,
            child: SimpulField(
              label: l10n.fieldNewPasswordShort,
              controller: _password,
              password: true,
              toggleId: SemanticsIds.settingsPasswordNewToggle,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: (_) => _markEdited('newPassword'),
              onSubmitted: (_) => _submit(l10n, hasPassword),
              error:
                  errorFor('newPassword') ??
                  (_edited.contains('newPassword') ? null : formError),
            ),
          ),
        ],
      ],
    );
  }
}
