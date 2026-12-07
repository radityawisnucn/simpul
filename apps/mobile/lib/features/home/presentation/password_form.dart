import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_error.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../auth/presentation/set_password_controller.dart';

/// Changes the password, asking for the current one when the user has one;
/// a Google-only user sets a first password instead.
class PasswordForm extends ConsumerStatefulWidget {
  const PasswordForm({super.key, required this.hasPassword});

  final bool hasPassword;

  @override
  ConsumerState<PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends ConsumerState<PasswordForm> {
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

  void _submit(AppLocalizations l10n) {
    final current = _current.text;
    final password = _password.text;
    setState(() {
      _clientErrors = {
        if (widget.hasPassword && current.isEmpty)
          'currentPassword': l10n.fieldRequired,
        if (password.runes.length < minPasswordLength)
          'newPassword': l10n.passwordTooShort,
      };
      _edited = {};
    });
    if (_clientErrors.isNotEmpty) return;
    ref
        .read(setPasswordControllerProvider.notifier)
        .submit(password, current: widget.hasPassword ? current : null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(setPasswordControllerProvider);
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.hasPassword ? l10n.changePassword : l10n.setPasswordHint,
            ),
            if (widget.hasPassword) ...[
              const SizedBox(height: 8),
              Semantics(
                identifier: SemanticsIds.homeCurrentPasswordInput,
                child: TextField(
                  controller: _current,
                  onChanged: (_) => _markEdited('currentPassword'),
                  obscureText: true,
                  autofillHints: const [AutofillHints.password],
                  decoration: InputDecoration(
                    labelText: l10n.fieldCurrentPassword,
                    errorText: errorFor('currentPassword'),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Semantics(
              identifier: SemanticsIds.homeNewPasswordInput,
              child: TextField(
                controller: _password,
                onChanged: (_) => _markEdited('newPassword'),
                obscureText: true,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: (_) => _submit(l10n),
                decoration: InputDecoration(
                  labelText: l10n.fieldNewPassword,
                  errorText:
                      errorFor('newPassword') ??
                      (_edited.contains('newPassword') ? null : formError),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              identifier: SemanticsIds.homeSetPasswordButton,
              child: FilledButton(
                onPressed: state.isLoading ? null : () => _submit(l10n),
                child: Text(
                  widget.hasPassword ? l10n.changePassword : l10n.setPassword,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
