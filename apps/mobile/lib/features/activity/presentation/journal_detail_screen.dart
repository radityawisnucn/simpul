import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:simpul_api/simpul_api.dart';

import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../home/presentation/home_blocks.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../setup/domain/money.dart';

/// One journal with its correction links; loads again after a change.
final journalDetailProvider = FutureProvider.autoDispose
    .family<JournalDetail, String>(
      (ref, id) => ref.watch(moneyRepositoryProvider).journal(id),
      retry: (_, _) => null,
    );

/// A journal and what can still be done to it: edit its note, give an
/// income or expense a new amount, void it (FR-TXN-05 to 08).
class JournalDetailScreen extends ConsumerStatefulWidget {
  const JournalDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<JournalDetailScreen> createState() =>
      _JournalDetailScreenState();
}

class _JournalDetailScreenState extends ConsumerState<JournalDetailScreen>
    with JournalAttempt<JournalDetailScreen> {
  static const _changeable = {
    JournalDetailTypeEnum.INCOME,
    JournalDetailTypeEnum.EXPENSE,
    JournalDetailTypeEnum.ENVELOPE_TRANSFER,
    JournalDetailTypeEnum.ACCOUNT_TRANSFER,
  };

  Object? _noteFailure;

  /// What the last attempt sent, to show its failure.
  Object? _request;

  /// The text typed in a dialog, or null when it was cancelled. [valid]
  /// keeps the dialog open until it accepts the text.
  Future<String?> _ask({
    required String title,
    required String inputId,
    required String initial,
    required bool Function(String) valid,
    bool numeric = false,
  }) {
    final l10n = AppLocalizations.of(context);
    final field = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Semantics(
          identifier: inputId,
          child: TextField(
            controller: field,
            autofocus: true,
            keyboardType: numeric ? TextInputType.number : null,
            maxLength: numeric ? null : 140,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          Semantics(
            container: true,
            identifier: SemanticsIds.journalDialogSaveButton,
            child: TextButton(
              onPressed: () {
                if (valid(field.text)) Navigator.pop(context, field.text);
              },
              child: Text(l10n.save),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _void(JournalDetail j) async {
    final l10n = AppLocalizations.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.journalVoidTitle),
        content: Text(l10n.journalVoidBody),
        actions: [
          Semantics(
            container: true,
            identifier: SemanticsIds.journalVoidCancelButton,
            child: TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
          ),
          Semantics(
            container: true,
            identifier: SemanticsIds.journalVoidConfirmButton,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.journalVoidConfirm),
            ),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    _request = ('void', j.id);
    final outcome = await post(
      _request!,
      null,
      (repo, key, _) => repo.reverse(j.id, idempotencyKey: key),
    );
    if (!mounted) return;
    outcome == null ? ref.invalidate(journalDetailProvider(j.id)) : _leave();
  }

  Future<void> _amount(JournalDetail j) async {
    final income = j.type == JournalDetailTypeEnum.INCOME;
    final posting = j.postings.firstWhere(
      (p) => income ? p.amountMinor > 0 : p.amountMinor < 0,
    );
    final currency = posting.currency.name;
    final text = await _ask(
      title: AppLocalizations.of(context).journalNewAmount,
      inputId: SemanticsIds.journalAmountInput,
      initial: plainMoney(posting.amountMinor.abs(), currency),
      numeric: true,
      valid: (t) => (parseMoney(t, currency) ?? 0) > 0,
    );
    if (text == null || !mounted) return;
    final minor = parseMoney(text, currency)!;
    // Dana Bebas is the default Budget; the server wants none sent for it.
    final budget = posting.envelopeId == ref.read(moneyViewProvider).freeFundsId
        ? null
        : posting.envelopeId;
    _request = ('amend', j.id, minor);
    final outcome = await post(
      _request!,
      null,
      (repo, key, _) => repo.amendAmount(
        id: j.id,
        income: income,
        accountId: posting.accountId,
        budgetId: budget,
        amountMinor: minor,
        occurredAt: j.occurredAt,
        note: j.note,
        idempotencyKey: key,
      ),
    );
    if (!mounted) return;
    outcome == null ? ref.invalidate(journalDetailProvider(j.id)) : _leave();
  }

  Future<void> _note(JournalDetail j) async {
    final text = await _ask(
      title: AppLocalizations.of(context).journalEditNote,
      inputId: SemanticsIds.journalNoteInput,
      initial: j.note ?? '',
      valid: (_) => true,
    );
    if (text == null || !mounted) return;
    setState(() => _noteFailure = null);
    try {
      await ref.read(moneyRepositoryProvider).updateNote(j.id, text.trim());
      ref.invalidate(journalDetailProvider(j.id));
    } catch (e) {
      if (mounted) setState(() => _noteFailure = e);
    }
  }

  void _leave() {
    if (context.canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final detail = ref.watch(journalDetailProvider(widget.id));

    String? account(String id) {
      for (final w in view.wallets) {
        if (w.id == id) return '${w.institutionName} · ${w.name}';
        for (final p in w.pockets) {
          if (p.id == id) return '${w.institutionName} · ${p.name}';
        }
      }
      return null;
    }

    String? budget(String? id) {
      if (id == null) return null;
      if (id == view.freeFundsId) return l10n.freeFunds;
      return view.budgets.where((b) => b.key == id).firstOrNull?.name;
    }

    Widget body(JournalDetail j) {
      final open = j.reversedAt == null && _changeable.contains(j.type);
      final amountEditable =
          j.type == JournalDetailTypeEnum.INCOME ||
          j.type == JournalDetailTypeEnum.EXPENSE;
      final title = switch (j.type) {
        JournalDetailTypeEnum.INCOME => l10n.journalTypeIncome,
        JournalDetailTypeEnum.EXPENSE => l10n.journalTypeExpense,
        JournalDetailTypeEnum.ENVELOPE_TRANSFER => l10n.journalTypeBudgets,
        JournalDetailTypeEnum.ACCOUNT_TRANSFER => l10n.journalTypeAccounts,
        _ => l10n.journalTypeOther,
      };
      final when = DateFormat.yMMMMd(
        l10n.localeName,
      ).add_Hm().format(j.occurredAt.toLocal());
      Widget action(String id, String label, VoidCallback onTap) => Semantics(
        container: true,
        identifier: id,
        child: OutlinedButton(
          onPressed: sending ? null : onTap,
          child: Text(label),
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (j.reversedAt != null)
            Text(
              j.amendedBy != null ? l10n.journalAmended : l10n.journalVoided,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          SimpulCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  Text(when, style: theme.textTheme.bodySmall),
                  Text(j.note ?? l10n.journalNoNote),
                ],
              ),
            ),
          ),
          SimpulCard(
            child: Column(
              children: [
                for (final p in j.postings)
                  ListTile(
                    title: Text(account(p.accountId) ?? ''),
                    subtitle: budget(p.envelopeId) == null
                        ? null
                        : Text(budget(p.envelopeId)!),
                    trailing: Text(
                      signedMoney(
                        p.amountMinor,
                        p.currency.name,
                        l10n.localeName,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (open) ...[
            if (amountEditable)
              action(
                SemanticsIds.journalAmountButton,
                l10n.journalEditAmount,
                () => _amount(j),
              ),
            action(
              SemanticsIds.journalNoteButton,
              l10n.journalEditNote,
              () => _note(j),
            ),
            action(
              SemanticsIds.journalVoidButton,
              l10n.journalVoid,
              () => _void(j),
            ),
          ],
          if (_request case final r?) ?failureText(r),
          if (_noteFailure != null)
            Text(
              l10n.errorGeneric,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.error),
            ),
        ],
      );
    }

    return SimpulPage(
      compact: true,
      title: l10n.journalTitle,
      backId: SemanticsIds.journalBackButton,
      onBack: _leave,
      children: [
        if (detail.isLoading && !detail.hasValue)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (detail.hasError && !detail.hasValue) ...[
          Text(l10n.errorGeneric, textAlign: TextAlign.center),
          Semantics(
            identifier: SemanticsIds.journalRetryButton,
            child: TextButton(
              onPressed: () => ref.invalidate(journalDetailProvider(widget.id)),
              child: Text(l10n.moneyRetry),
            ),
          ),
        ] else if (detail.value case final j?)
          body(j),
      ],
    );
  }
}
