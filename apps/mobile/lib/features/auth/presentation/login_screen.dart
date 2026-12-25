import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/simpul_field.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/design/simpul_theme.dart';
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

    return SimpulPage(
      title: l10n.login,
      subtitle: l10n.loginSubtitle,
      backId: SemanticsIds.loginBackButton,
      backIcon: Icons.close,
      onBack: () => context.canPop() ? context.pop() : context.go('/welcome'),
      actions: [
        Semantics(
          identifier: SemanticsIds.loginSubmitButton,
          child: FilledButton(
            style: introTheme(Theme.of(context)).filledButtonTheme.style,
            onPressed: state.isLoading ? null : () => _submit(l10n),
            child: Text(l10n.login),
          ),
        ),
        const GoogleButton(semanticsId: SemanticsIds.loginGoogleButton),
        Semantics(
          identifier: SemanticsIds.loginToRegisterButton,
          child: TextButton(
            onPressed: () => context.pushReplacement('/register'),
            child: Text(l10n.loginToRegister),
          ),
        ),
      ],
      children: [
        if (widget.passwordReset) ...[
          Text(l10n.passwordResetDone),
          const SizedBox(height: 16),
        ],
        AutofillGroup(
          child: Column(
            spacing: 10,
            children: [
              Semantics(
                identifier: SemanticsIds.loginEmailInput,
                child: SimpulField(
                  label: l10n.fieldEmail,
                  controller: _email,
                  hint: l10n.hintEmail,
                  error: errorFor('email'),
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  onChanged: (_) => _markEdited('email'),
                ),
              ),
              Semantics(
                identifier: SemanticsIds.loginPasswordInput,
                child: SimpulField(
                  label: l10n.fieldPassword,
                  controller: _password,
                  error: errorFor('password'),
                  password: true,
                  toggleId: SemanticsIds.loginPasswordToggle,
                  autofillHints: const [AutofillHints.password],
                  onChanged: (_) => _markEdited('password'),
                  onSubmitted: (_) => _submit(l10n),
                ),
              ),
            ],
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 16),
          Semantics(
            identifier: SemanticsIds.loginErrorText,
            child: Text(
              errorText,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Semantics(
            identifier: SemanticsIds.loginForgotPasswordButton,
            child: TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                foregroundColor: Theme.of(context).colorScheme.onSurface,
              ),
              onPressed: () => context.go('/forgot-password'),
              child: Text(l10n.forgotPassword),
            ),
          ),
        ),
      ],
    );
  }
}
