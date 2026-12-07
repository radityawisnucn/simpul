import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'auth_messages.dart';
import 'forgot_password_controller.dart';

/// SCR-M04: email, then the emailed code and a new password.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  var _step = ForgotStep.email;
  Map<String, String> _clientErrors = const {};

  /// Fields edited since the last submit; their errors are stale.
  Set<String> _edited = {};

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  void _markEdited(String field) {
    if (!_edited.contains(field)) setState(() => _edited.add(field));
  }

  bool _validate(Map<String, String> errors) {
    setState(() {
      _clientErrors = errors;
      _edited = {};
    });
    return errors.isEmpty;
  }

  void _send(AppLocalizations l10n) {
    final email = _email.text.trim();
    if (!_validate({if (email.isEmpty) 'email': l10n.fieldRequired})) return;
    ref.read(forgotPasswordControllerProvider.notifier).requestReset(email);
  }

  void _reset(AppLocalizations l10n) {
    final code = _code.text.trim();
    final password = _password.text;
    final valid = _validate({
      if (code.isEmpty) 'code': l10n.fieldRequired,
      if (password.runes.length < minPasswordLength)
        'newPassword': l10n.passwordTooShort,
    });
    if (!valid) return;
    ref
        .read(forgotPasswordControllerProvider.notifier)
        .resetPassword(
          email: _email.text.trim(),
          code: code,
          newPassword: password,
        );
  }

  Widget _input({
    required String id,
    required String field,
    required TextEditingController controller,
    required String label,
    required String? error,
    TextInputType? keyboardType,
    List<String>? autofillHints,
    bool obscure = false,
    ValueChanged<String>? onSubmitted,
  }) => Semantics(
    identifier: id,
    child: TextField(
      controller: controller,
      onChanged: (_) => _markEdited(field),
      keyboardType: keyboardType,
      autofillHints: autofillHints,
      obscureText: obscure,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: label,
        errorText: _edited.contains(field) ? null : error,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(forgotPasswordControllerProvider, (_, next) {
      final step = next.value;
      if (next.isLoading || step == null || step == _step) return;
      if (step == ForgotStep.done) {
        context.go('/login?reset=done');
      } else {
        setState(() => _step = step);
      }
    });
    final state = ref.watch(forgotPasswordControllerProvider);
    final serverFields = shownFieldErrors(l10n, state.error, const {
      'email',
      'code',
      'newPassword',
    });
    final formError = formMessage(l10n, state.error, {
      'OTP_INVALID': l10n.otpInvalid,
    }, serverFields);
    String? errorFor(String field) =>
        _clientErrors[field] ?? serverFields[field];
    final onCodeStep = _step != ForgotStep.email;

    return Scaffold(
      appBar: AppBar(
        leading: Semantics(
          identifier: SemanticsIds.forgotPasswordBackButton,
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: l10n.back,
            onPressed: () => context.go('/login'),
          ),
        ),
        title: Text(l10n.forgotPasswordTitle),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (!onCodeStep) ...[
              Text(l10n.forgotPasswordHint),
              const SizedBox(height: 16),
              _input(
                id: SemanticsIds.forgotPasswordEmailInput,
                field: 'email',
                controller: _email,
                label: l10n.fieldEmail,
                error: errorFor('email'),
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                onSubmitted: (_) => _send(l10n),
              ),
            ] else ...[
              Text(l10n.resetCodeSent),
              const SizedBox(height: 16),
              _input(
                id: SemanticsIds.forgotPasswordCodeInput,
                field: 'code',
                controller: _code,
                label: l10n.fieldCode,
                error: errorFor('code'),
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
              ),
              const SizedBox(height: 16),
              _input(
                id: SemanticsIds.forgotPasswordNewPasswordInput,
                field: 'newPassword',
                controller: _password,
                label: l10n.fieldNewPassword,
                error: errorFor('newPassword'),
                autofillHints: const [AutofillHints.newPassword],
                obscure: true,
                onSubmitted: (_) => _reset(l10n),
              ),
            ],
            if (formError != null) ...[
              const SizedBox(height: 16),
              Semantics(
                identifier: SemanticsIds.forgotPasswordErrorText,
                child: Text(formError),
              ),
            ],
            const SizedBox(height: 24),
            Semantics(
              identifier: onCodeStep
                  ? SemanticsIds.forgotPasswordResetButton
                  : SemanticsIds.forgotPasswordSendButton,
              child: FilledButton(
                onPressed: state.isLoading
                    ? null
                    : () => onCodeStep ? _reset(l10n) : _send(l10n),
                child: Text(onCodeStep ? l10n.resetPassword : l10n.sendCode),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
