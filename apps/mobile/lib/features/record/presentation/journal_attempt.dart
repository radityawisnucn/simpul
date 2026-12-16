import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_error.dart';
import '../../../core/idempotency_key.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/money_view_provider.dart';

/// Sends one journal to the server per attempt. The `Idempotency-Key` lives
/// until a success or until the request changes, so a retry after a
/// timeout replays instead of recording twice.
mixin JournalAttempt<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  var sending = false;
  Object? _failure;
  Object? _request;
  String? _key;

  /// Posts in server mode; null when signed out, in setup or on the sample.
  bool get serverMode => ref.watch(serverUserProvider) != null;

  /// [request] is a value-equal description of what [send] posts; [record]
  /// joins the session activity once the server accepts it.
  Future<JournalOutcome?> post(
    Object request,
    ActivityRecord record,
    Future<JournalOutcome> Function(MoneyRepository repo, String key) send,
  ) async {
    if (sending) return null;
    // Outlives this screen if the user leaves while it is sending.
    final container = ProviderScope.containerOf(context, listen: false);
    if (request != _request || _key == null) {
      _request = request;
      _key = newIdempotencyKey();
    }
    setState(() {
      sending = true;
      _failure = null;
    });
    try {
      final outcome = await send(
        container.read(moneyRepositoryProvider),
        _key!,
      );
      _key = null;
      container
        ..invalidate(serverMoneyProvider)
        ..read(sessionActivityProvider.notifier).add(record);
      return outcome;
    } catch (e) {
      // Whatever failed, the button must come back; nothing is logged.
      _failure = e;
      return null;
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  /// The message for the last failure, while [request] is unchanged.
  Widget? failureText(Object request) {
    final e = _failure;
    if (e == null || request != _request) return null;
    final l10n = AppLocalizations.of(context);
    final text = switch (problemCode(e)) {
      'INSUFFICIENT_FUNDS' => l10n.journalErrorFunds,
      'ARCHIVED' => l10n.journalErrorArchived,
      'ACCOUNT_HAS_POCKETS' => l10n.journalErrorHasPockets,
      'SAME_SOURCE_AND_TARGET' => l10n.transferSame,
      'CURRENCY_MISMATCH' => l10n.transferCurrency,
      'NOT_FOUND' => l10n.journalErrorNotFound,
      'VALIDATION_FAILED' => l10n.journalErrorInvalid,
      _ => l10n.errorGeneric,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Semantics(
        identifier: SemanticsIds.addErrorText,
        liveRegion: true,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
    );
  }

  /// The Save label, or a spinner with "Saving..." while [sending].
  Widget saveLabel(String label) => sending
      ? Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            Text(AppLocalizations.of(context).reviewSaving),
          ],
        )
      : Text(label);
}
