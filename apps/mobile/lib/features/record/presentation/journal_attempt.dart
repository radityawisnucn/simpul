import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_error.dart';
import '../../../core/idempotency_key.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/money_view_provider.dart';

/// Sends one journal to the server per attempt. The `Idempotency-Key` and
/// the `occurredAt` the server hashes with it live until a success or until
/// the request changes, so a retry after a timeout replays instead of
/// recording twice.
mixin JournalAttempt<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  var sending = false;
  Object? _failure;
  Object? _request;
  String? _key;
  DateTime? _at;

  /// The place in the request is gone or wrong: reload, and keep saying why
  /// even when the reload changes what is picked.
  static const _stale = {'ARCHIVED', 'NOT_FOUND', 'ACCOUNT_HAS_POCKETS'};

  /// Failures after which the screen's figures are out of date.
  static const _reload = {..._stale, 'INSUFFICIENT_FUNDS'};

  /// Posts in server mode, not when signed out, in setup or on the sample.
  /// Read it in build.
  bool get serverMode => ref.watch(serverUserProvider) != null;

  /// [request] is a value-equal description of what [send] posts; [record]
  /// joins the session activity once the server accepts it (a move with no
  /// activity row passes null). Null on a failure, and when the user changed
  /// while it was sending.
  Future<JournalOutcome?> post(
    Object request,
    ActivityRecord Function(DateTime occurredAt)? record,
    Future<JournalOutcome> Function(
      MoneyRepository repo,
      String key,
      DateTime occurredAt,
    )
    send,
  ) async {
    if (sending) return null;
    // Outlives this screen if the user leaves while it is sending.
    final container = ProviderScope.containerOf(context, listen: false);
    final user = container.read(serverUserProvider);
    if (request != _request || _key == null) {
      _request = request;
      _key = newIdempotencyKey();
      _at = DateTime.now();
    }
    final (key, at) = (_key!, _at!);
    setState(() {
      sending = true;
      _failure = null;
    });
    try {
      final outcome = await send(
        container.read(moneyRepositoryProvider),
        key,
        at,
      );
      _key = null;
      // Signed out or someone else since: not theirs to see.
      if (container.read(serverUserProvider) != user) return null;
      container.invalidate(serverMoneyProvider);
      if (record != null) {
        container.read(sessionActivityProvider.notifier).add(record(at));
      }
      return outcome;
    } catch (e) {
      // Whatever failed, the button must come back; nothing is logged.
      _failure = e;
      if (_reload.contains(problemCode(e))) {
        container.invalidate(serverMoneyProvider);
      }
      return null;
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  /// The message for the last failure, while [request] is unchanged (or
  /// until the next attempt for a stale place). [fundsText] replaces the
  /// Wallet balance message of 409 `INSUFFICIENT_FUNDS`; [pocket] words
  /// three messages for a Pocket.
  Widget? failureText(
    Object request, {
    String? fundsText,
    bool pocket = false,
  }) {
    final e = _failure;
    if (e == null) return null;
    final code = problemCode(e);
    if (request != _request && !_stale.contains(code)) return null;
    final l10n = AppLocalizations.of(context);
    final text = moneyFailure(l10n, e, fundsText: fundsText, pocket: pocket);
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

/// What a failed change to money, a Wallet or a Budget says.
String moneyFailure(
  AppLocalizations l10n,
  Object e, {
  String? fundsText,
  bool pocket = false,
}) => switch (problemCode(e)) {
  'INSUFFICIENT_FUNDS' => fundsText ?? l10n.journalErrorFunds,
  'ARCHIVED' => pocket ? l10n.pocketErrorArchived : l10n.journalErrorArchived,
  'ACCOUNT_HAS_POCKETS' => l10n.journalErrorHasPockets,
  'SAME_SOURCE_AND_TARGET' => l10n.transferSame,
  'CURRENCY_MISMATCH' => l10n.transferCurrency,
  'NOT_FOUND' => pocket ? l10n.pocketErrorNotFound : l10n.journalErrorNotFound,
  'VALIDATION_FAILED' => l10n.journalErrorInvalid,
  'NOT_ALLOWED' => l10n.journalErrorNotAllowed,
  'ALREADY_REVERSED' || 'NOT_REVERSIBLE' => l10n.journalErrorReversed,
  'ACCOUNT_NOT_EMPTY' =>
    pocket ? l10n.pocketErrorNotEmpty : l10n.walletErrorNotEmpty,
  'ENVELOPE_NOT_EMPTY' => l10n.budgetErrorNotEmpty,
  'SYSTEM_ENVELOPE' => l10n.budgetErrorSystem,
  'LIMIT_REACHED' => l10n.walletErrorLimit,
  'VERSION_CONFLICT' => l10n.errorVersion,
  'NAME_TAKEN' => l10n.budgetNameTaken,
  _ => rateLimitMessage(l10n, e) ?? l10n.errorGeneric,
};
