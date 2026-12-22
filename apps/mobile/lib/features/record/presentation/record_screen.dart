import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/choice_row.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/calc.dart';
import '../../money_view/journal.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../../money/data/money_repository.dart';
import 'accounts.dart';
import 'categories.dart';
import 'journal_attempt.dart';
import '../../tour/presentation/tour_hint.dart';
import 'keypad.dart';

/// S24 to S27 and S34: record spending or income.
class RecordScreen extends ConsumerStatefulWidget {
  const RecordScreen({super.key});

  @override
  ConsumerState<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends ConsumerState<RecordScreen>
    with JournalAttempt<RecordScreen> {
  final _note = TextEditingController();
  var _income = false;
  var _keys = '';

  /// Null until picked: the last used account, else the first.
  Place? _picked;

  /// The category picked: null follows the Budget's default, a null id is
  /// "none". Starts over with the Wallet, the Budget and income or expense.
  ({String? id})? _category;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/home');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final server = serverMode;
    final accounts = accountsOf(view);
    if (accounts.isEmpty) {
      return SimpulPage(
        compact: true,
        title: l10n.navAdd,
        backId: SemanticsIds.addBackButton,
        onBack: _close,
        children: [Text(l10n.walletsNone)],
      );
    }

    final Place? last;
    if (server) {
      final r = ref.watch(sessionActivityProvider).lastOrNull;
      last = (r?.from ?? r?.to)?.place;
    } else {
      final e = ref.watch(journalProvider).lastOrNull;
      last = e?.from ?? e?.to;
    }
    final wanted = _picked ?? last;
    final account =
        accounts
            .where(
              (a) =>
                  a.walletId == wanted?.walletId && a.pocket == wanted?.pocket,
            )
            .firstOrNull ??
        accounts.first;
    // The server takes a Budget the account holds nothing of yet (BR-03).
    final budgets = server ? budgetsOn(view, account) : account.budgets;
    final budget = _income || !account.budgeted
        ? null
        : budgets.where((b) => b.key == wanted?.budget).firstOrNull;
    final place = (
      walletId: account.walletId,
      pocket: account.pocket,
      budget: budget?.key,
    );

    String money(int minor) =>
        formatMoney(minor, account.currency, l10n.localeName);
    final amount = evaluate(_keys);
    final value = amount ?? 0;

    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    final title =
        note ??
        budget?.name ??
        (_income
            ? l10n.addIncome
            : account.budgeted
            ? l10n.freeFunds
            : account.label);
    // Unknown categories (sample, or the catalog did not load): no chip.
    final user = ref.watch(serverUserProvider);
    final options = [
      for (final c
          in (user == null
                  ? null
                  : ref.watch(categoriesProvider(user)).value) ??
              const <JournalCategory>[])
        if (c.income == _income) c,
    ];
    final defaultId = _category != null
        ? _category!.id
        : (_income ? null : budget?.defaultCategoryId);
    final category = options.where((c) => c.id == defaultId).firstOrNull;
    final request = (_income, place, value, note, category?.id);
    // checkEntry only knows the cells an account holds; a new cell is no
    // reason to refuse, and the balance check is the same without it.
    final held = account.budgets.any((b) => b.key == budget?.key);
    final at = held || budget == null
        ? place
        : (walletId: place.walletId, pocket: place.pocket, budget: null);
    final entry = Entry(
      from: _income ? null : at,
      to: _income ? at : null,
      amountMinor: value,
      title: title,
      detail: account.budgeted
          ? '${account.label} · ${budget?.name ?? l10n.freeFunds}'
          : account.label,
    );
    final error = checkEntry(view, entry);

    final hint = _income
        ? (account.budgeted
              ? l10n.addIntoFree(account.label)
              : l10n.addInto(account.label))
        : budget != null
        ? l10n.addBudgetLeft(
            budget.name,
            account.label,
            money(budget.remainingMinor),
          )
        : account.budgeted
        ? l10n.addFreeAt(account.label, money(account.freeFundsMinor))
        : l10n.addBalanceAt(account.label, money(account.balanceMinor));

    final String? warning;
    if (amount == null) {
      warning = l10n.addBadAmount;
    } else if (error == EntryError.insufficient) {
      warning = l10n.addShort(
        account.label,
        money(value - account.balanceMinor),
      );
    } else if (!_income &&
        budget != null &&
        value > budget.remainingMinor &&
        value > 0) {
      warning = l10n.addOverBudget(
        budget.name,
        money(value - budget.remainingMinor),
      );
    } else if (!_income &&
        budget == null &&
        account.budgeted &&
        value > account.freeFundsMinor &&
        value > 0) {
      warning = l10n.addOverFree(money(value - account.freeFundsMinor));
    } else {
      warning = null;
    }

    Widget pick(String id, String label, VoidCallback onTap) => Semantics(
      identifier: id,
      child: OutlinedButton.icon(
        onPressed: onTap,
        iconAlignment: IconAlignment.end,
        icon: const Icon(Icons.expand_more, size: 18),
        label: Text(label),
      ),
    );

    return SimpulPage(
      compact: true,
      title: l10n.navAdd,
      backId: SemanticsIds.addBackButton,
      onBack: _close,
      actions: [
        Semantics(
          identifier: SemanticsIds.addSaveButton,
          child: FilledButton(
            onPressed: amount == null || error != null || sending
                ? null
                : () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final router = GoRouter.of(context);
                    var saved = l10n.addSaved(title, money(value));
                    if (server) {
                      final side = (
                        place: place,
                        account: account.label,
                        budget: budget?.name,
                        budgeted: account.budgeted,
                      );
                      final accountId = account.pocket ?? account.walletId;
                      final outcome = await post(
                        request,
                        (at) => ActivityRecord(
                          kind: _income
                              ? ActivityKind.income
                              : ActivityKind.expense,
                          from: _income ? null : side,
                          to: _income ? side : null,
                          amountMinor: value,
                          currency: account.currency,
                          occurredAt: at,
                          note: note,
                        ),
                        (repo, key, at) => _income
                            ? repo.income(
                                accountId: accountId,
                                amountMinor: value,
                                idempotencyKey: key,
                                occurredAt: at,
                                note: note,
                                categoryId: category?.id,
                              )
                            : repo.expense(
                                accountId: accountId,
                                budgetId: budget?.key,
                                amountMinor: value,
                                idempotencyKey: key,
                                occurredAt: at,
                                note: note,
                                categoryId: category?.id,
                              ),
                      );
                      if (outcome == null) return;
                      if (outcome.overspent) {
                        saved = l10n.addSavedOverspent(
                          title,
                          money(value),
                          budget?.name ?? l10n.freeFunds,
                        );
                      }
                    } else {
                      ref.read(journalProvider.notifier).add(entry);
                    }
                    // Money is in Free Funds now: offer to split it (S36).
                    final allocate =
                        _income &&
                        account.budgeted &&
                        account.budgets.isNotEmpty;
                    final accountKey = account.pocket ?? account.walletId;
                    if (mounted) _close();
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(saved),
                        action: allocate
                            ? SnackBarAction(
                                label: l10n.allocateAction,
                                onPressed: () => router.push(
                                  '/allocate?account=$accountKey',
                                ),
                              )
                            : null,
                      ),
                    );
                  },
            child: saveLabel(l10n.save),
          ),
        ),
      ],
      children: [
        Center(
          child: ChoiceRow(
            idPrefix: SemanticsIds.addKindItem,
            selected: _income ? 'income' : 'expense',
            onSelected: (kind) {
              if (kind == 'transfer') {
                context.pushReplacement('/transfer');
                return;
              }
              setState(() {
                _income = kind == 'income';
                _category = null;
              });
            },
            options: [
              ('expense', 'expense', l10n.addExpense),
              ('income', 'income', l10n.addIncome),
              ('transfer', 'transfer', l10n.addTransfer),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          identifier: SemanticsIds.addAmountText,
          liveRegion: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(money(value), style: theme.textTheme.displaySmall),
          ),
        ),
        // The sum being typed, once there is one.
        if (RegExp('[+−×÷]').hasMatch(_keys))
          Text(
            _keys,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        Semantics(
          identifier: SemanticsIds.addHintText,
          child: Text(
            hint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (warning != null) ...[
          const SizedBox(height: 8),
          Semantics(
            identifier: SemanticsIds.addWarningText,
            liveRegion: true,
            child: Text(
              warning,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        ?failureText(request),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            pick(SemanticsIds.addAccountButton, account.label, () async {
              final next = await pickAccount(context, view, l10n.navWallet);
              if (next == null || !mounted) return;
              setState(() {
                _picked = (
                  walletId: next.walletId,
                  pocket: next.pocket,
                  budget: null,
                );
                _category = null;
              });
            }),
            if (!_income && account.budgeted)
              pick(
                SemanticsIds.addBudgetButton,
                budget?.name ?? l10n.freeFunds,
                () async {
                  final next = await pickBudget(
                    context,
                    account,
                    budgets: budgets,
                  );
                  if (next == null || !mounted) return;
                  setState(() {
                    _picked = (
                      walletId: account.walletId,
                      pocket: account.pocket,
                      budget: next.budget,
                    );
                    _category = null;
                  });
                },
              ),
            if (options.isNotEmpty)
              pick(
                SemanticsIds.addCategoryButton,
                category == null
                    ? l10n.addCategory
                    : categoryName(l10n, category.code),
                () async {
                  final next = await pickCategory(context, options);
                  if (next != null && mounted) setState(() => _category = next);
                },
              ),
          ],
        ),
        const SizedBox(height: 8),
        Semantics(
          identifier: SemanticsIds.addNoteInput,
          child: TextField(
            controller: _note,
            maxLength: 140,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.addNote,
              counterText: '',
            ),
          ),
        ),
        const SizedBox(height: 8),
        const TourHint(),
        Keypad(onKey: (k) => setState(() => _keys = pressKey(_keys, k))),
      ],
    );
  }
}
