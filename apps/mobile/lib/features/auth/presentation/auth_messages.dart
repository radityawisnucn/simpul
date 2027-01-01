import '../../../core/api_error.dart';
import '../../../l10n/gen/app_localizations.dart';

/// Server minimum (auth/password.go), counted in runes like the server.
const minPasswordLength = 10;

/// Copy for one server field error (`FieldError.code`).
String fieldMessage(AppLocalizations l10n, String field, String code) =>
    switch ((field, code)) {
      ('password' || 'newPassword', 'TOO_SHORT') => l10n.passwordTooShort,
      ('password' || 'newPassword', 'TOO_COMMON') => l10n.passwordTooCommon,
      ('password' || 'newPassword', 'TOO_LONG') => l10n.passwordTooLong,
      ('email', _) => l10n.emailInvalid,
      ('displayName', 'REQUIRED') => l10n.nameRequired,
      ('displayName', 'TOO_LONG') => l10n.nameTooLong,
      (_, 'REQUIRED') => l10n.fieldRequired,
      _ => l10n.fieldInvalid,
    };

/// Server field errors for the [shown] fields, as copy.
Map<String, String> shownFieldErrors(
  AppLocalizations l10n,
  Object? error,
  Set<String> shown,
) => {
  if (error != null)
    for (final MapEntry(:key, :value) in fieldErrors(error).entries)
      if (shown.contains(key)) key: fieldMessage(l10n, key, value),
};

/// Copy for a 429 `RATE_LIMITED`: the wait when the server said it, else
/// a plain "later". Null for any other failure.
String? rateLimitMessage(AppLocalizations l10n, Object? error) {
  if (error == null || problemCode(error) != 'RATE_LIMITED') return null;
  final seconds = retryAfterSeconds(error);
  if (seconds == null) return l10n.errorRateLimited;
  return seconds < 60
      ? l10n.errorRateLimitedSeconds(seconds)
      : l10n.errorRateLimitedMinutes((seconds / 60).ceil());
}

/// Form-level copy: [known] maps problem codes; field errors shown under
/// their field need none; anything else (network included) is generic.
String? formMessage(
  AppLocalizations l10n,
  Object? error,
  Map<String, String> known,
  Map<String, String> shownFields,
) {
  if (error == null || shownFields.isNotEmpty) return null;
  return known[problemCode(error)] ??
      rateLimitMessage(l10n, error) ??
      l10n.errorGeneric;
}

/// Why a demo session did not start.
String demoMessage(AppLocalizations l10n, Object error) => formMessage(
  l10n,
  error,
  {
    // Without a wait time from the server, the demo wording.
    if (retryAfterSeconds(error) == null) 'RATE_LIMITED': l10n.demoRateLimited,
  },
  const {},
)!;
