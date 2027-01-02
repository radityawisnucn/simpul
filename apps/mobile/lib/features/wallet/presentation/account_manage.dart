import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../setup/presentation/wallet_card.dart';
import '../../setup/domain/institutions.dart';
import '../../money_view/money_view.dart';
import '../../../core/design/ask_text_sheet.dart';
import '../../../core/design/confirm_sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money/data/money_repository.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../setup/domain/setup_draft.dart';
import '../../setup/presentation/amount_field.dart';

/// Names to start from for a Wallet or a Pocket.
List<String> accountNames(AppLocalizations l10n) => [
  l10n.pocketDefaultDaily,
  l10n.nameSalary,
  l10n.pocketDefaultSavings,
  l10n.nameBusiness,
];

/// Ids of the sheets of one account screen.
class AccountIds {
  const AccountIds({
    required this.name,
    required this.balance,
    required this.save,
    required this.archiveConfirm,
    required this.archiveCancel,
  });

  final String name;
  final String balance;
  final String save;
  final String archiveConfirm;
  final String archiveCancel;

  static const wallet = AccountIds(
    name: SemanticsIds.walletNameInput,
    balance: SemanticsIds.walletBalanceInput,
    save: SemanticsIds.walletDialogSaveButton,
    archiveConfirm: SemanticsIds.walletArchiveConfirmButton,
    archiveCancel: SemanticsIds.walletArchiveCancelButton,
  );

  static const pocket = AccountIds(
    name: SemanticsIds.pocketNameInput,
    balance: SemanticsIds.pocketBalanceInput,
    save: SemanticsIds.pocketDialogSaveButton,
    archiveConfirm: SemanticsIds.pocketArchiveConfirmButton,
    archiveCancel: SemanticsIds.pocketArchiveCancelButton,
  );
}

/// Rename, adjust and archive of one account; a Wallet and a Pocket take the
/// same calls, only the ids and the archive wording differ.
mixin AccountManage<T extends ConsumerStatefulWidget> on JournalAttempt<T> {
  AccountIds get ids;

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

  Future<void> rename(
    String id,
    String current,
    String title,
    WalletView wallet,
  ) async {
    final name = await askText(
      context,
      subject: _card(wallet, 120),
      ideas: accountNames(AppLocalizations.of(context)),
      title: title,
      inputId: ids.name,
      saveId: ids.save,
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
    final balance = await askMoney(
      context,
      title: AppLocalizations.of(context).walletAdjustTitle,
      inputId: ids.balance,
      saveId: ids.save,
      currency: currency,
      initialMinor: balanceMinor,
    );
    if (balance == null) return;
    await run(
      ('adjust', balance),
      (repo, key) => repo.adjustAccount(
        accountId: id,
        balanceMinor: balance,
        idempotencyKey: key,
      ),
    );
  }

  static Widget _card(WalletView w, double width) => WalletSwatch(
    institutionFor(w.institutionCode),
    design: w.design,
    color: w.color,
    width: width,
  );

  /// Asks first, then archives and goes to [leaveTo].
  Future<void> archive(
    String id, {
    required WalletView wallet,
    required String title,
    required String body,
    required String leaveTo,
  }) async {
    final sure = await confirmSheet(
      context,
      subject: _card(wallet, 168),
      title: title,
      body: body,
      confirmLabel: AppLocalizations.of(context).walletArchiveConfirm,
      confirmId: ids.archiveConfirm,
      cancelId: ids.archiveCancel,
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
