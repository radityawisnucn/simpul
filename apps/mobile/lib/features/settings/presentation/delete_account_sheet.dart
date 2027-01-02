import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_error.dart';
import '../../../core/design/knot_loader.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../auth/presentation/delete_account_controller.dart';
import '../../auth/presentation/google_button.dart';

/// Confirms deletion with the password, or with a fresh Google sign-in for
/// a Google-only user. Success signs out, which closes this sheet.
class DeleteAccountSheet extends ConsumerStatefulWidget {
  const DeleteAccountSheet({super.key, required this.hasPassword});

  final bool hasPassword;

  @override
  ConsumerState<DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends ConsumerState<DeleteAccountSheet> {
  final _password = TextEditingController();
  String? _clientError;
  bool _edited = false;
  bool _googleFailed = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _confirm(AppLocalizations l10n) {
    final password = _password.text;
    setState(() {
      _clientError = password.isEmpty ? l10n.fieldRequired : null;
      _edited = false;
    });
    if (_clientError != null) return;
    ref
        .read(deleteAccountControllerProvider.notifier)
        .submit(password: password);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!widget.hasPassword) {
      ref.listen(googleIdTokensProvider, (_, next) {
        setState(() => _googleFailed = next.hasError);
        if (next case AsyncData(:final value)) {
          ref
              .read(deleteAccountControllerProvider.notifier)
              .submit(googleIdToken: value);
        }
      });
    }
    final state = ref.watch(deleteAccountControllerProvider);
    final error = state.error;
    final code = error == null ? null : problemCode(error);
    final serverError = code == 'INVALID_CREDENTIALS'
        ? l10n.passwordWrong
        : shownFieldErrors(l10n, error, const {'password'})['password'];
    final fieldError = _edited ? null : _clientError ?? serverError;
    final String? errorText;
    if (widget.hasPassword) {
      errorText = error != null && serverError == null
          ? rateLimitMessage(l10n, error) ?? l10n.errorGeneric
          : null;
    } else if (_googleFailed || code == 'INVALID_CREDENTIALS') {
      // The token's account or age did not match.
      errorText = l10n.googleFailed;
    } else {
      errorText = error == null
          ? null
          : rateLimitMessage(l10n, error) ?? l10n.errorGeneric;
    }

    final colors = Theme.of(context).colorScheme;
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.homeDeleteCancelButton,
        onClose: () => Navigator.of(context).pop(),
        middle: Text(
          l10n.deleteAccountTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      children: [
        Text(l10n.deleteAccountBody),
        const SizedBox(height: 16),
        if (widget.hasPassword) ...[
          Semantics(
            identifier: SemanticsIds.homeDeletePasswordInput,
            child: TextField(
              controller: _password,
              onChanged: (_) {
                if (!_edited) setState(() => _edited = true);
              },
              obscureText: true,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _confirm(l10n),
              decoration: InputDecoration(
                labelText: l10n.fieldPassword,
                errorText: fieldError,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
            identifier: SemanticsIds.homeDeleteConfirmButton,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: state.isLoading ? null : () => _confirm(l10n),
              child: state.isLoading
                  ? const KnotLoader()
                  : Text(l10n.deleteAccount),
            ),
          ),
        ] else ...[
          Text(l10n.deleteAccountGoogleHint),
          const SizedBox(height: 8),
          GoogleButton(
            semanticsId: SemanticsIds.homeDeleteConfirmButton,
            controller: deleteAccountControllerProvider,
          ),
        ],
        if (errorText != null) ...[
          const SizedBox(height: 16),
          Semantics(
            identifier: SemanticsIds.homeDeleteErrorText,
            liveRegion: true,
            child: Text(errorText, style: TextStyle(color: colors.error)),
          ),
        ],
      ],
    );
  }
}
