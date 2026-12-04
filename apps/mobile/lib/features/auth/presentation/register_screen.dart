import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'auth_messages.dart';
import 'login_screen.dart' show minPasswordLength;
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

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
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
    String? errorFor(String field) =>
        _clientErrors[field] ?? serverFields[field];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.register),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AutofillGroup(
              child: Column(
                children: [
                  Semantics(
                    identifier: SemanticsIds.registerNameField,
                    child: TextField(
                      controller: _name,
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
                    identifier: SemanticsIds.registerEmailField,
                    child: TextField(
                      controller: _email,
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
                    identifier: SemanticsIds.registerPasswordField,
                    child: TextField(
                      controller: _password,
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
            if (formError != null) ...[
              const SizedBox(height: 16),
              Semantics(
                identifier: SemanticsIds.registerErrorText,
                child: Text(formError),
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
