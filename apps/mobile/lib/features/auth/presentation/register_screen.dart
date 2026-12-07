import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/google_auth.dart';
import 'auth_messages.dart';
import 'google_button.dart';
import 'google_sign_in_controller.dart';
import 'register_controller.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  Map<String, String> _clientErrors = const {};

  /// Fields edited since the last submit; their errors are stale.
  Set<String> _edited = {};

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _markEdited(String field) {
    if (!_edited.contains(field)) setState(() => _edited.add(field));
  }

  void _submit(AppLocalizations l10n) {
    final name = _name.text.trim();
    final email = _email.text.trim();
    final password = _password.text;
    setState(() {
      _clientErrors = {
        if (name.isEmpty) 'displayName': l10n.nameRequired,
        if (email.isEmpty) 'email': l10n.fieldRequired,
        if (password.runes.length < minPasswordLength)
          'password': l10n.passwordTooShort,
      };
      _edited = {};
    });
    if (_clientErrors.isNotEmpty) return;
    ref
        .read(registerControllerProvider.notifier)
        .submit(displayName: name, email: email, password: password);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(registerControllerProvider);
    final serverFields = shownFieldErrors(l10n, state.error, const {
      'displayName',
      'email',
      'password',
    });
    final formError = formMessage(l10n, state.error, {
      // Shown generically so the form does not reveal which emails exist.
      'EMAIL_TAKEN': l10n.registerFailed,
    }, serverFields);
    final googleFailed =
        ref.watch(googleWebClientIdProvider).isNotEmpty &&
        ref.watch(googleSignInControllerProvider).hasError;
    final errorText = formError ?? (googleFailed ? l10n.googleFailed : null);
    String? errorFor(String field) => _edited.contains(field)
        ? null
        : _clientErrors[field] ?? serverFields[field];

    return Scaffold(
      appBar: AppBar(
        leading: Semantics(
          identifier: SemanticsIds.registerBackButton,
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: l10n.back,
            onPressed: () => context.go('/welcome'),
          ),
        ),
        title: Text(l10n.register),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AutofillGroup(
              child: Column(
                children: [
                  Semantics(
                    identifier: SemanticsIds.registerNameInput,
                    child: TextField(
                      controller: _name,
                      onChanged: (_) => _markEdited('displayName'),
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.name],
                      decoration: InputDecoration(
                        labelText: l10n.fieldName,
                        errorText: errorFor('displayName'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    identifier: SemanticsIds.registerEmailInput,
                    child: TextField(
                      controller: _email,
                      onChanged: (_) => _markEdited('email'),
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: InputDecoration(
                        labelText: l10n.fieldEmail,
                        errorText: errorFor('email'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    identifier: SemanticsIds.registerPasswordInput,
                    child: TextField(
                      controller: _password,
                      onChanged: (_) => _markEdited('password'),
                      obscureText: true,
                      autofillHints: const [AutofillHints.newPassword],
                      onSubmitted: (_) => _submit(l10n),
                      decoration: InputDecoration(
                        labelText: l10n.fieldPassword,
                        errorText: errorFor('password'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (errorText != null) ...[
              const SizedBox(height: 16),
              Semantics(
                identifier: SemanticsIds.registerErrorText,
                child: Text(errorText),
              ),
            ],
            const SizedBox(height: 24),
            Semantics(
              identifier: SemanticsIds.registerSubmitButton,
              child: FilledButton(
                onPressed: state.isLoading ? null : () => _submit(l10n),
                child: Text(l10n.register),
              ),
            ),
            const SizedBox(height: 8),
            const GoogleButton(semanticsId: SemanticsIds.registerGoogleButton),
            Semantics(
              identifier: SemanticsIds.registerToLoginButton,
              child: TextButton(
                onPressed: () => context.go('/login'),
                child: Text(l10n.registerToLogin),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
