import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/bullet_line.dart';
import '../../../core/design/simpul_field.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/design/simpul_theme.dart';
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

    return SimpulPage(
      title: l10n.registerTitle,
      backId: SemanticsIds.registerBackButton,
      backIcon: Icons.close,
      onBack: () => context.canPop() ? context.pop() : context.go('/welcome'),
      actions: [
        Semantics(
          identifier: SemanticsIds.registerSubmitButton,
          child: FilledButton(
            style: introTheme(Theme.of(context)).filledButtonTheme.style,
            onPressed: state.isLoading ? null : () => _submit(l10n),
            child: Text(l10n.register),
          ),
        ),
        const GoogleButton(semanticsId: SemanticsIds.registerGoogleButton),
        Semantics(
          identifier: SemanticsIds.registerToLoginButton,
          child: TextButton(
            onPressed: () => context.pushReplacement('/login'),
            child: Text(l10n.registerToLogin),
          ),
        ),
      ],
      children: [
        for (final line in [
          l10n.registerKept,
          l10n.registerDevices,
          l10n.registerNoBank,
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BulletLine(line),
          ),
        const SizedBox(height: 8),
        AutofillGroup(
          child: Column(
            spacing: 10,
            children: [
              Semantics(
                identifier: SemanticsIds.registerNameInput,
                child: SimpulField(
                  label: l10n.fieldName,
                  hint: l10n.hintName,
                  controller: _name,
                  error: errorFor('displayName'),
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  onChanged: (_) => _markEdited('displayName'),
                ),
              ),
              Semantics(
                identifier: SemanticsIds.registerEmailInput,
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
                identifier: SemanticsIds.registerPasswordInput,
                child: SimpulField(
                  label: l10n.fieldPassword,
                  controller: _password,
                  error: errorFor('password'),
                  password: true,
                  toggleId: SemanticsIds.registerPasswordToggle,
                  autofillHints: const [AutofillHints.newPassword],
                  onChanged: (_) => _markEdited('password'),
                  onSubmitted: (_) => _submit(l10n),
                ),
              ),
            ],
          ),
        ),
        // Not InputDecoration.helperText: it cross-fades a cleared error.
        if (errorFor('password') == null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              l10n.passwordHelper,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        if (errorText != null) ...[
          const SizedBox(height: 16),
          Semantics(
            identifier: SemanticsIds.registerErrorText,
            child: Text(
              errorText,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ],
    );
  }
}
