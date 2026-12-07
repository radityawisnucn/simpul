import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/google_auth.dart';
import 'auth_messages.dart';
import 'google_button.dart';
import 'google_sign_in_controller.dart';
import 'login_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.passwordReset = false});

  /// Arrived here from a successful password reset.
  final bool passwordReset;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  Map<String, String> _clientErrors = const {};

  /// Fields edited since the last submit; their errors are stale.
  Set<String> _edited = {};

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _markEdited(String field) {
    if (!_edited.contains(field)) setState(() => _edited.add(field));
  }

  void _submit(AppLocalizations l10n) {
    final email = _email.text.trim();
    final password = _password.text;
    setState(() {
      _clientErrors = {
        if (email.isEmpty) 'email': l10n.fieldRequired,
        if (password.isEmpty) 'password': l10n.fieldRequired,
      };
      _edited = {};
    });
    if (_clientErrors.isNotEmpty) return;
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
    final formError = formMessage(l10n, state.error, {
      'INVALID_CREDENTIALS': l10n.loginInvalid,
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
          identifier: SemanticsIds.loginBackButton,
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: l10n.back,
            onPressed: () => context.go('/welcome'),
          ),
        ),
        title: Text(l10n.login),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.passwordReset) ...[
              Text(l10n.passwordResetDone),
              const SizedBox(height: 16),
            ],
            AutofillGroup(
              child: Column(
                children: [
                  Semantics(
                    identifier: SemanticsIds.loginEmailInput,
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
                    identifier: SemanticsIds.loginPasswordInput,
                    child: TextField(
                      controller: _password,
                      onChanged: (_) => _markEdited('password'),
                      obscureText: true,
                      autofillHints: const [AutofillHints.password],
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
                identifier: SemanticsIds.loginErrorText,
                child: Text(errorText),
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
            Semantics(
              identifier: SemanticsIds.loginForgotPasswordButton,
              child: TextButton(
                onPressed: () => context.go('/forgot-password'),
                child: Text(l10n.forgotPassword),
              ),
            ),
            const SizedBox(height: 8),
            const GoogleButton(semanticsId: SemanticsIds.loginGoogleButton),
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
