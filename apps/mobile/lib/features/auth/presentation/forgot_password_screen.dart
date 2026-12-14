import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/otp_field.dart';
import '../../../core/design/simpul_field.dart';
import '../../../core/design/simpul_page.dart';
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

  /// Seconds until the code can be sent again.
  var _resendIn = 0;
  Timer? _countdown;

  @override
  void dispose() {
    _countdown?.cancel();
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

  void _startCountdown() {
    _countdown?.cancel();
    _resendIn = 60;
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _resendIn--);
      if (_resendIn == 0) timer.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(forgotPasswordControllerProvider, (_, next) {
      final step = next.value;
      if (next.isLoading || step == null) return;
      if (step == ForgotStep.done) {
        context.go('/login?reset=done');
      } else if (step == ForgotStep.code) {
        // Every code step result is a sent code, first or resent.
        setState(() {
          _step = step;
          _startCountdown();
        });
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
    String? errorFor(String field) => _edited.contains(field)
        ? null
        : _clientErrors[field] ?? serverFields[field];
    final onCodeStep = _step != ForgotStep.email;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final time =
        '${_resendIn ~/ 60}:${(_resendIn % 60).toString().padLeft(2, '0')}';

    return SimpulPage(
      title: onCodeStep ? l10n.resetCodeTitle : l10n.forgotPasswordTitle,
      subtitle: onCodeStep ? l10n.resetCodeSubtitle : l10n.forgotPasswordHint,
      backId: SemanticsIds.forgotPasswordBackButton,
      onBack: () => context.go('/login'),
      actions: [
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
      children: [
        if (!onCodeStep)
          Semantics(
            identifier: SemanticsIds.forgotPasswordEmailInput,
            child: SimpulField(
              label: l10n.fieldEmail,
              controller: _email,
              hint: l10n.hintEmail,
              error: errorFor('email'),
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              onChanged: (_) => _markEdited('email'),
              onSubmitted: (_) => _send(l10n),
            ),
          )
        else ...[
          Text(l10n.resetCodeSent, textAlign: TextAlign.center, style: muted),
          const SizedBox(height: 16),
          Semantics(
            identifier: SemanticsIds.forgotPasswordCodeInput,
            child: OtpField(
              controller: _code,
              label: l10n.fieldCode,
              error: errorFor('code'),
              onChanged: (_) => _markEdited('code'),
            ),
          ),
          const SizedBox(height: 12),
          if (_resendIn > 0)
            Text(l10n.resendIn(time), textAlign: TextAlign.center, style: muted)
          else
            Center(
              child: Semantics(
                identifier: SemanticsIds.forgotPasswordResendButton,
                child: TextButton(
                  onPressed: state.isLoading
                      ? null
                      : () {
                          // Only the newest code works (auth/reset.go).
                          _code.clear();
                          _send(l10n);
                        },
                  child: Text(l10n.resendCode),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Semantics(
            identifier: SemanticsIds.forgotPasswordNewPasswordInput,
            child: SimpulField(
              label: l10n.fieldNewPasswordShort,
              controller: _password,
              error: errorFor('newPassword'),
              password: true,
              toggleId: SemanticsIds.forgotPasswordPasswordToggle,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: (_) => _markEdited('newPassword'),
              onSubmitted: (_) => _reset(l10n),
            ),
          ),
        ],
        if (formError != null) ...[
          const SizedBox(height: 16),
          Semantics(
            identifier: SemanticsIds.forgotPasswordErrorText,
            child: Text(
              formError,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        ],
      ],
    );
  }
}
