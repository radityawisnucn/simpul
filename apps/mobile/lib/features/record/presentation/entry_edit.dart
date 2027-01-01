import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart'
    show JournalDetail, JournalDetailTypeEnum, JournalPosting;

import '../../../core/design/message.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/journal.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/money.dart';
import 'accounts.dart';
import 'journal_attempt.dart';

/// Where a journal starts when it is unlocked: the side it takes money from
/// (null for an income) and the side it puts it in (null for an expense).
typedef JournalEditSeed = ({Place? from, Place? to});

/// The seed of [j], or null when the form cannot correct it: another type,
/// or a Wallet or Budget that the view no longer lists.
JournalEditSeed? journalEditSeed(JournalDetail j, MoneyView view) {
  final out = j.postings.where((p) => p.amountMinor < 0).firstOrNull;
  final into = j.postings.where((p) => p.amountMinor > 0).firstOrNull;
  final accounts = accountsOf(view);

  // Null: the posting is missing, or points at a place the view lacks.
  Place? place(JournalPosting? p) {
    if (p == null) return null;
    final a = accounts
        .where((a) => (a.pocket ?? a.walletId) == p.accountId)
        .firstOrNull;
    if (a == null) return null;
    final budget = p.envelopeId == view.freeFundsId || !a.budgeted
        ? null
        : p.envelopeId;
    if (budget != null && !budgetsOn(view, a).any((b) => b.key == budget)) {
      return null;
    }
    return (walletId: a.walletId, pocket: a.pocket, budget: budget);
  }

  final (from, to) = (place(out), place(into));
  final ok = switch (j.type) {
    JournalDetailTypeEnum.INCOME => to != null,
    JournalDetailTypeEnum.EXPENSE => from != null,
    JournalDetailTypeEnum.ENVELOPE_TRANSFER ||
    JournalDetailTypeEnum.ACCOUNT_TRANSFER => from != null && to != null,
    _ => false,
  };
  return ok ? (from: from, to: to) : null;
}

/// What a journal is, as the title of its sheet.
String journalTypeName(AppLocalizations l10n, JournalDetailTypeEnum type) =>
    switch (type) {
      JournalDetailTypeEnum.INCOME => l10n.journalTypeIncome,
      JournalDetailTypeEnum.EXPENSE => l10n.journalTypeExpense,
      JournalDetailTypeEnum.ENVELOPE_TRANSFER => l10n.journalTypeBudgets,
      JournalDetailTypeEnum.ACCOUNT_TRANSFER => l10n.journalTypeAccounts,
      JournalDetailTypeEnum.ASSET_SALE => l10n.journalTypeSale,
      _ => l10n.journalTypeOther,
    };

/// The journal an entry form changes instead of recording a new one.
class EntryEdit {
  EntryEdit(this.journal, this.seed, {required this.onDone});

  final JournalDetail journal;
  final JournalEditSeed seed;

  /// Nothing to correct is left: the same journal is on screen again.
  final Future<void> Function({required bool saved}) onDone;

  int get amountMinor => journal.postings.first.amountMinor.abs();
  String get currency => journal.postings.first.currency.name;
  DateTime get at => journal.occurredAt.toLocal();

  /// Only Wallets in the journal's currency can take or give the money.
  MoneyView narrowed(MoneyView view) => view.copyWith(
    wallets: [
      for (final w in view.wallets)
        if (w.currency == currency) w,
    ],
  );

  /// The first day it can move to; its own day stays pickable even when it is
  /// older than the server takes.
  DateTime firstDay(DateTime now) {
    final own = DateUtils.dateOnly(at);
    final floor = DateTime(now.year - 5, now.month, now.day + 1);
    return own.isBefore(floor) ? own : floor;
  }
}

/// [day] at the time of day of [at]; today cannot be later than now.
DateTime onDay(DateTime day, DateTime at) {
  final next = DateTime(
    day.year,
    day.month,
    day.day,
    at.hour,
    at.minute,
    at.second,
  );
  final now = DateTime.now();
  return next.isAfter(now) ? now : next;
}

/// Saves what an entry form changed about a journal.
mixin JournalEditing<T extends ConsumerStatefulWidget> on JournalAttempt<T> {
  /// What the last attempt sent, to show its failure.
  Object? editRequest;

  /// The note and the category change in place (BR-09); anything else is a
  /// correction in full, which carries both. [category] is null when it stays.
  /// True once a correction took the journal's place.
  Future<bool> saveEdit(
    EntryEdit edit, {
    required MoneyView view,
    required Place? from,
    required Place? to,
    required int amount,
    required DateTime at,
    required String note,
    required String? category,
    required String cell,
  }) async {
    final j = edit.journal;
    if (amount == edit.amountMinor &&
        at == edit.at &&
        from == edit.seed.from &&
        to == edit.seed.to) {
      if (note == (j.note ?? '') && category == null) {
        await edit.onDone(saved: false);
        return false;
      }
      editRequest = (note, category);
      final outcome = await post(editRequest!, null, (repo, _, _) async {
        await repo.updateJournal(j.id, note: note, categoryId: category);
        return const JournalOutcome(overspent: false);
      });
      if (outcome != null && mounted) await edit.onDone(saved: true);
      return false;
    }

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final accounts = accountsOf(view);
    Account of(Place p) => accounts.firstWhere(
      (a) => a.walletId == p.walletId && a.pocket == p.pocket,
    );
    String id(Place p) => p.pocket ?? p.walletId;
    final transfer = from != null && to != null;
    final budgets = j.type == JournalDetailTypeEnum.ENVELOPE_TRANSFER;
    final free = view.freeFundsId;
    editRequest = (from, to, amount, at, note, category);
    final outcome = await post(
      editRequest!,
      null,
      (repo, key, _) => repo.amendJournal(
        id: j.id,
        amountMinor: amount,
        occurredAt: at,
        note: note.isEmpty ? null : note,
        categoryId: category,
        idempotencyKey: key,
        // The ids the type takes; Dana Bebas by its id between Budgets, and
        // as the target of a budgeted Wallet so the server picks no Budget
        // (BR-14).
        accountId: switch (j.type) {
          JournalDetailTypeEnum.INCOME => id(to!),
          JournalDetailTypeEnum.EXPENSE ||
          JournalDetailTypeEnum.ENVELOPE_TRANSFER => id(from!),
          _ => null,
        },
        budgetId: j.type == JournalDetailTypeEnum.EXPENSE ? from!.budget : null,
        fromAccountId: transfer && !budgets ? id(from) : null,
        toAccountId: transfer && !budgets ? id(to) : null,
        fromBudgetId: !transfer
            ? null
            : budgets
            ? from.budget ?? free
            : from.budget,
        toBudgetId: !transfer
            ? null
            : budgets
            ? to.budget ?? free
            : to.budget ?? (of(to).budgeted ? free : null),
      ),
    );
    if (outcome == null) return false;
    if (outcome.overspent) {
      showMessage(
        messenger,
        l10n.addSavedOverspent(cell),
        body: l10n.addSaved(
          l10n.journalTitle,
          exactMoney(amount, edit.currency, l10n.localeName),
        ),
        tone: MessageTone.over,
      );
    }
    return mounted;
  }
}
