import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:simpul_api/simpul_api.dart'
    show JournalDetail, JournalDetailTypeEnum, JournalPosting;

import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/calc.dart';
import '../../money_view/journal.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../../record/presentation/journal_attempt.dart';
import '../../record/presentation/keypad.dart';
import '../../setup/domain/money.dart';
import 'journal_detail_screen.dart';

/// Where a journal starts in the edit form: the side it takes money from
/// (null for an income) and the side it puts it in (null for an expense).
typedef JournalEditSeed = ({Place? from, Place? to});

/// The seed of [j], or null when the form cannot take it: another type, or
/// a Wallet or Budget that the view no longer lists.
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
    if (budget != null && !a.budgets.any((b) => b.key == budget)) return null;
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

/// The corrected journal at `/journal/:id/edit`: amount, date, Wallet or
/// Pocket and Budget of an income, expense or same-currency transfer. Pops
/// with true once the server has taken it.
class JournalEditScreen extends ConsumerWidget {
  const JournalEditScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(journalDetailProvider(id));
    // Read once: a reload of the money must not swap the form for the
    // message while it is being filled.
    final seed = detail.value == null
        ? null
        : journalEditSeed(detail.value!, ref.read(moneyViewProvider));
    if (detail.value case final j? when seed != null) {
      return _JournalEditForm(journal: j, seed: seed);
    }
    return SimpulPage(
      compact: true,
      title: l10n.journalEdit,
      backId: SemanticsIds.journalEditBackButton,
      backIcon: Icons.close,
      onBack: () => context.pop(),
      children: [
        if (detail.isLoading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          Text(
            detail.hasError ? l10n.errorGeneric : l10n.journalErrorNotFound,
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}

class _JournalEditForm extends ConsumerStatefulWidget {
  const _JournalEditForm({required this.journal, required this.seed});

  final JournalDetail journal;
  final JournalEditSeed seed;

  @override
  ConsumerState<_JournalEditForm> createState() => _JournalEditFormState();
}

class _JournalEditFormState extends ConsumerState<_JournalEditForm>
    with JournalAttempt<_JournalEditForm> {
  late final _type = widget.journal.type;
  late final _currency = widget.journal.postings.first.currency.name;
  late var _keys = widget.journal.postings.first.amountMinor.abs().toString();
  late var _at = widget.journal.occurredAt.toLocal();
  late Place? _from;
  late Place? _to;

  @override
  void initState() {
    super.initState();
    _from = widget.seed.from;
    _to = widget.seed.to;
  }

  bool get _budgetTransfer => _type == JournalDetailTypeEnum.ENVELOPE_TRANSFER;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    // The server takes five years back, and nothing ahead; the journal's own
    // day stays pickable even when it is older.
    final floor = DateTime(now.year - 5, now.month, now.day + 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: _at,
      firstDate: _at.isBefore(floor)
          ? DateTime(_at.year, _at.month, _at.day)
          : floor,
      lastDate: now,
    );
    if (picked == null) return;
    // Only the day changes; a day that is today cannot be later than now.
    final next = DateTime(
      picked.year,
      picked.month,
      picked.day,
      _at.hour,
      _at.minute,
      _at.second,
    );
    setState(() => _at = next.isAfter(now) ? now : next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final accounts = accountsOf(view);
    Account accountOf(Place p) =>
        accounts
            .where((a) => a.walletId == p.walletId && a.pocket == p.pocket)
            .firstOrNull ??
        accounts.first;
    Place placeOf(Account a, String? budget) => (
      walletId: a.walletId,
      pocket: a.pocket,
      budget: a.budgeted && a.budgets.any((b) => b.key == budget)
          ? budget
          : null,
    );
    String id(Account a) => a.pocket ?? a.walletId;

    final (from, to) = (_from, _to);
    final amount = evaluate(_keys);
    final value = amount ?? 0;
    final transfer = from != null && to != null;
    final same =
        from != null &&
        to != null &&
        from.walletId == to.walletId &&
        from.pocket == to.pocket &&
        from.budget == to.budget;
    final valid = amount != null && amount > 0 && !same;
    final free = view.freeFundsId;
    String money(int minor) => formatMoney(minor, _currency, l10n.localeName);

    String budgetName(Account a, Place p) => p.budget == null
        ? l10n.freeFunds
        : a.budgets.firstWhere((b) => b.key == p.budget).name;

    Future<void> save() async {
      final messenger = ScaffoldMessenger.of(context);
      final router = GoRouter.of(context);
      final src = from == null ? null : accountOf(from);
      final dst = to == null ? null : accountOf(to);
      final outcome = await post(
        (from, to, amount, _at),
        null,
        (repo, key, _) => repo.amendJournal(
          id: widget.journal.id,
          amountMinor: value,
          occurredAt: _at,
          note: widget.journal.note,
          idempotencyKey: key,
          // The ids the type takes; Dana Bebas by its id between Budgets, and
          // as the target of a budgeted Wallet so the server picks no Budget
          // (BR-14).
          accountId: switch (_type) {
            JournalDetailTypeEnum.INCOME => id(dst!),
            JournalDetailTypeEnum.EXPENSE ||
            JournalDetailTypeEnum.ENVELOPE_TRANSFER => id(src!),
            _ => null,
          },
          budgetId: _type == JournalDetailTypeEnum.EXPENSE
              ? from!.budget
              : null,
          fromAccountId: transfer && !_budgetTransfer ? id(src!) : null,
          toAccountId: transfer && !_budgetTransfer ? id(dst!) : null,
          fromBudgetId: !transfer
              ? null
              : _budgetTransfer
              ? from.budget ?? free
              : from.budget,
          toBudgetId: !transfer
              ? null
              : _budgetTransfer
              ? to.budget ?? free
              : to.budget ?? (dst!.budgeted ? free : null),
        ),
      );
      if (outcome == null || !mounted) return;
      router.pop(true);
      if (outcome.overspent) {
        final cell = from == null
            ? ''
            : src!.budgeted
            ? budgetName(src, from)
            : src.label;
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              l10n.addSavedOverspent(l10n.journalTitle, money(value), cell),
            ),
          ),
        );
      }
    }

    // Only Wallets in the journal's currency can take or give the money.
    final sameCurrency = view.copyWith(
      wallets: [
        for (final w in view.wallets)
          if (w.currency == _currency) w,
      ],
    );
    Widget pick(String sid, String label, VoidCallback onTap) => Semantics(
      identifier: sid,
      child: OutlinedButton.icon(
        onPressed: onTap,
        iconAlignment: IconAlignment.end,
        icon: const Icon(Icons.expand_more, size: 18),
        label: Text(label),
      ),
    );

    /// [onPlace] gets the place after a pick; [account] is off for the
    /// target of a Budget transfer, which shares the source's Wallet.
    Widget side(
      String? label,
      Place p,
      String accountId,
      String budgetId,
      ValueChanged<Place> onPlace, {
      bool account = true,
      bool budget = true,
    }) {
      final a = accountOf(p);
      return SimpulCard(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              if (label != null)
                Text(
                  label,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (account)
                    pick(accountId, a.label, () async {
                      final next = await pickAccount(
                        context,
                        sameCurrency,
                        l10n.navWallet,
                        budgetedOnly: _budgetTransfer,
                      );
                      if (next == null || !mounted) return;
                      setState(() => onPlace(placeOf(next, p.budget)));
                    }),
                  if (budget && a.budgeted)
                    pick(budgetId, budgetName(a, p), () async {
                      final next = await pickBudget(context, a);
                      if (next == null || !mounted) return;
                      setState(() => onPlace(placeOf(a, next.budget)));
                    }),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return SimpulPage(
      compact: true,
      title: l10n.journalEdit,
      backId: SemanticsIds.journalEditBackButton,
      backIcon: Icons.close,
      onBack: () => context.pop(),
      actions: [
        Semantics(
          identifier: SemanticsIds.journalEditSaveButton,
          child: FilledButton(
            onPressed: valid && !sending ? save : null,
            child: saveLabel(l10n.save),
          ),
        ),
      ],
      children: [
        Semantics(
          identifier: SemanticsIds.journalEditAmountText,
          liveRegion: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(money(value), style: theme.textTheme.displaySmall),
          ),
        ),
        if (RegExp('[+−×÷]').hasMatch(_keys))
          Text(_keys, textAlign: TextAlign.center),
        if (amount == null || same)
          Semantics(
            identifier: SemanticsIds.addWarningText,
            liveRegion: true,
            child: Text(
              amount == null ? l10n.addBadAmount : l10n.transferSame,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium!.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ?failureText((from, to, amount, _at)),
        const SizedBox(height: 4),
        Center(
          child: pick(
            SemanticsIds.journalEditDateButton,
            DateFormat.yMMMMd(l10n.localeName).format(_at),
            _pickDate,
          ),
        ),
        if (from != null)
          side(
            transfer ? l10n.transferFrom : null,
            from,
            SemanticsIds.journalEditFromAccountButton,
            SemanticsIds.journalEditFromBudgetButton,
            (p) {
              _from = p;
              // A Budget transfer stays in one Wallet.
              if (_budgetTransfer) _to = placeOf(accountOf(p), to!.budget);
            },
          ),
        if (to != null)
          side(
            transfer ? l10n.transferTo : null,
            to,
            SemanticsIds.journalEditToAccountButton,
            SemanticsIds.journalEditToBudgetButton,
            (p) => _to = p,
            account: !_budgetTransfer,
            budget: transfer,
          ),
        const SizedBox(height: 4),
        Keypad(onKey: (k) => setState(() => _keys = pressKey(_keys, k))),
      ],
    );
  }
}
