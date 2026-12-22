import 'package:dio/dio.dart';

import '../../../core/api_error.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';

/// What went wrong with a card call, and what to do next. A failure with no
/// answer from the server is a connection problem; anything unknown gets the
/// generic text. Never includes the card number.
String cardsFailureText(AppLocalizations l10n, Object error) =>
    switch (problemCode(error)) {
      'LIMIT_REACHED' => l10n.cardsErrLimit,
      'NOT_FOUND' => l10n.cardsErrGone,
      _ when error is DioException && error.response == null =>
        l10n.cardsErrOffline,
      _ => rateLimitMessage(l10n, error) ?? l10n.errorGeneric,
    };
