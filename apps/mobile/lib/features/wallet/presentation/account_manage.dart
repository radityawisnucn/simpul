import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/ask_text_dialog.dart';
import '../../../core/design/confirm_dialog.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money/data/money_repository.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../setup/domain/money.dart';
import '../../setup/domain/setup_draft.dart';

/// Rename, adjust and archive of one account; a Wallet and a Pocket take the
/// same calls, only the ids and the archive wording differ.
mixin AccountManage<T extends ConsumerStatefulWidget> on JournalAttempt<T> {
  /// What the last action sent, for [failureText].
  Object? request;

  Future<void> run(
    Object req,
    Future<JournalOutcome> Function(MoneyRepository repo, String key) send, {
    String? leaveTo,
  }) async {
    request = req;
    final outcome = await post(req, null, (repo, key, _) => send(repo, key));
    if (outcome != null && leaveTo != null && mounted) context.go(leaveTo);
  }

  Future<void> rename(String id, String current, String title) async {
    final name = await askText(
      context,
      title: title,
      inputId: SemanticsIds.walletNameInput,
      saveId: SemanticsIds.walletDialogSaveButton,
      initial: current,
      maxLength: maxNameLength,
      valid: (t) => t.trim().isNotEmpty,
    );
    if (name == null) return;
    await run(('rename', name.trim()), (repo, _) {
      return repo.renameAccount(id, name.trim());
    });
  }

  Future<void> adjust(String id, int balanceMinor, String currency) async {
    final text = await askText(
      context,
      title: AppLocalizations.of(context).walletAdjustTitle,
      inputId: SemanticsIds.walletBalanceInput,
      saveId: SemanticsIds.walletDialogSaveButton,
      initial: plainMoney(balanceMinor, currency),
      numeric: true,
      valid: (t) => parseMoney(t, currency) != null,
    );
    if (text == null) return;
    final balance = parseMoney(text, currency)!;
    await run(
      ('adjust', balance),
      (repo, key) => repo.adjustAccount(
        accountId: id,
        balanceMinor: balance,
        idempotencyKey: key,
      ),
    );
  }

  /// Asks first, then archives and goes to [leaveTo].
  Future<void> archive(
    String id, {
    required String title,
    required String body,
    required String leaveTo,
  }) async {
    final sure = await confirmDialog(
      context,
      title: title,
      body: body,
      confirmLabel: AppLocalizations.of(context).walletArchiveConfirm,
      confirmId: SemanticsIds.walletArchiveConfirmButton,
      cancelId: SemanticsIds.walletArchiveCancelButton,
    );
    if (!sure) return;
    await run(
      ('archive', id),
      (repo, _) => repo.archiveAccount(id),
      leaveTo: leaveTo,
    );
  }

  /// One management button, off while a call is in flight.
  Widget action(String id, String label, VoidCallback onTap) => Semantics(
    container: true,
    identifier: id,
    child: OutlinedButton(
      onPressed: sending ? null : onTap,
      child: Text(label),
    ),
  );
}
