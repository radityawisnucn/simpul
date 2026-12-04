import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'auth_messages.dart';
import 'login_controller.dart';

/// Server minimum; anything shorter cannot match an account.
const minPasswordLength = 10;

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  Map<String, String> _clientErrors = const {};
  String? _clientFormError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit(AppLocalizations l10n) {
    final email = _email.text.trim();
    final password = _password.text;
    setState(() {
      _clientErrors = {
        if (email.isEmpty) 'email': l10n.fieldRequired,
        if (password.isEmpty) 'password': l10n.fieldRequired,
      };
      _clientFormError =
          _clientErrors.isEmpty && password.runes.length < minPasswordLength
          ? l10n.loginInvalid
          : null;
    });
    if (_clientErrors.isNotEmpty || _clientFormError != null) return;
    ref
        .read(loginControllerProvider.notifier)
        .submit(email: email, password: password);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(loginControllerProvider);
    final serverFields = shownFieldErrors(l10n, state.error, const {
      'email',
      'password',
    });
    final formError =
        _clientFormError ??
        formMessage(l10n, state.error, {
          'INVALID_CREDENTIALS': l10n.loginInvalid,
        }, serverFields);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.login), automaticallyImplyLeading: false),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AutofillGroup(
              child: Column(
                children: [
                  Semantics(
                    identifier: SemanticsIds.loginEmailField,
                    child: TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: InputDecoration(
                        labelText: l10n.fieldEmail,
                        errorText:
                            _clientErrors['email'] ?? serverFields['email'],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    identifier: SemanticsIds.loginPasswordField,
                    child: TextField(
                      controller: _password,
                      obscureText: true,
                      autofillHints: const [AutofillHints.password],
                      onSubmitted: (_) => _submit(l10n),
                      decoration: InputDecoration(
                        labelText: l10n.fieldPassword,
                        errorText:
                            _clientErrors['password'] ??
                            serverFields['password'],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (formError != null) ...[
              const SizedBox(height: 16),
              Semantics(
                identifier: SemanticsIds.loginErrorText,
                child: Text(formError),
              ),
            ],
            const SizedBox(height: 24),
            Semantics(
              identifier: SemanticsIds.loginSubmitButton,
              child: FilledButton(
                onPressed: state.isLoading ? null : () => _submit(l10n),
                child: Text(l10n.login),
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              identifier: SemanticsIds.loginToRegisterButton,
              child: TextButton(
                onPressed: () => context.go('/register'),
                child: Text(l10n.loginToRegister),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
