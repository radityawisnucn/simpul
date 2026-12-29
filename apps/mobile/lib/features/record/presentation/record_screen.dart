import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/range_calendar.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../core/speech.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/calc.dart';
import '../../money_view/journal.dart';
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../../wealth/domain/asset.dart';
import '../../money/data/money_repository.dart';
import '../domain/quick_entry.dart';
import 'accounts.dart';
import 'categories.dart';
import 'entry_edit.dart';
import 'entry_form.dart';
import 'entry_parts.dart';
import 'journal_attempt.dart';
import '../../tour/presentation/tour_controller.dart';
import '../../tour/presentation/tour_hint.dart';
import 'quick_sheet.dart';
import 'saved_message.dart';
import 'voice_sheet.dart';

/// S24 to S27 and S34: record spending or income.
class RecordScreen extends ConsumerStatefulWidget {
  const RecordScreen({
    super.key,
    required this.kind,
    required this.onKind,
    this.line,
    this.edit,
  });

  /// Spending or income; a transfer has its own form.
  final EntryKind kind;
  final ValueChanged<EntryKind> onKind;

  /// A quick line (BR-47) to start from.
  final String? line;

  /// Changes this journal instead of recording one; its kind stays.
  final EntryEdit? edit;

  @override
  ConsumerState<RecordScreen> createState() => _RecordScreenState();
}

enum _Open { account, budget, category, day }

class _RecordScreenState extends ConsumerState<RecordScreen>
    with JournalAttempt<RecordScreen>, JournalEditing<RecordScreen> {
  late final _note = TextEditingController(text: widget.edit?.journal.note);

  /// A quick line that still has to fill the form.
  late String? _line = widget.line;
  bool get _income => widget.kind == EntryKind.income;

  /// The row whose choices are shown.
  _Open? _open;
  late var _keys = widget.edit?.amountMinor.toString() ?? '';

  /// Null until picked: the last used account, else the first.
  late Place? _picked = widget.edit?.seed.from ?? widget.edit?.seed.to;

  /// The category picked: null follows the Budget's default, a null id is
  /// "none". Starts over with the Wallet, the Budget and income or expense.
  late ({String? id})? _category = widget.edit == null
      ? null
      : (id: widget.edit!.journal.categoryId);

  /// The day it happened; null is today, or the journal's own. Server mode
  /// only.
  DateTime? _day;

  /// The user chose the Budget, so a category no longer does. A journal's was
  /// chosen when it was recorded.
  late var _budgetPicked = widget.edit != null;

  /// The Budget came with a category, and goes with it.
  var _budgetBrought = false;

  Animation<double>? _arriving;

  /// Opens the calculator on the Wallet of the last build.
  VoidCallback? _calculate;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A new entry starts with its amount: the calculator comes up once the
    // sheet is there. The tour explains the sheet first.
    if (_arriving != null || widget.line != null || widget.edit != null) return;
    _arriving = ModalRoute.of(context)?.animation;
    if (_arriving?.isCompleted ?? true) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _arrived());
    } else {
      _arriving!.addStatusListener(_onArriving);
    }
  }

  void _onArriving(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _arriving!.removeStatusListener(_onArriving);
    _arrived();
  }

  void _arrived() {
    if (!mounted ||
        _calculate == null ||
        _keys.isNotEmpty ||
        !(ModalRoute.of(context)?.isCurrent ?? false) ||
        (ref.read(tourProvider)?.recording ?? false)) {
      return;
    }
    _calculate!();
  }

  @override
  void didUpdateWidget(RecordScreen old) {
    super.didUpdateWidget(old);
    if (old.kind != widget.kind) {
      _category = null;
      _open = null;
    }
  }

  @override
  void dispose() {
    _arriving?.removeStatusListener(_onArriving);
    _note.dispose();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/home');

  Future<void> _ask(Future<String?> Function(BuildContext) sheet) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final line = await sheet(context);
    if (line != null && mounted) setState(() => _line = line);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final edit = widget.edit;
    final all = ref.watch(moneyViewProvider);
    final view = edit?.narrowed(all) ?? all;
    final server = serverMode;
    final accounts = accountsOf(view);
    if (accounts.isEmpty) {
      return SheetBody(
        header: SheetHeader(
          closeId: SemanticsIds.addBackButton,
          onClose: _close,
          // Without a Wallet a bill or an asset can still be added.
          middle: KindPill(kind: widget.kind, onKind: widget.onKind),
        ),
        children: [Text(l10n.walletsNone, textAlign: TextAlign.center)],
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
    // Readable while amounts are hidden (ADR-0047).
    final typed = exactMoney(value, account.currency, l10n.localeName);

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
    final catalog = user == null ? null : ref.watch(categoriesProvider(user));
    final options = [
      for (final c in catalog?.value ?? const <JournalCategory>[])
        if (c.income == _income) c,
    ];
    final defaultId = _category != null
        ? _category!.id
        : (_income ? null : budget?.defaultCategoryId);
    final category = options.where((c) => c.id == defaultId).firstOrNull;
    final request = edit != null
        ? editRequest
        : (_income, place, value, note, category?.id, _day);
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

    // A day back keeps the time of day, so a retry sends the same instant.
    DateTime day(DateTime at) => switch (_day) {
      null => at,
      final d => DateTime(
        d.year,
        d.month,
        d.day,
        at.hour,
        at.minute,
        at.second,
      ),
    };

    // The Budget kept in [a] for a category, the fullest when there are more.
    String? budgetFor(Account a, String? category) => category == null
        ? null
        : (a.budgets.where((b) => b.defaultCategoryId == category).toList()
                ..sort((x, y) => y.remainingMinor.compareTo(x.remainingMinor)))
              .firstOrNull
              ?.key;

    // BR-47: fills the form from one line; fields it does not name stay.
    void fill(String text) {
      final names = [
        for (final a in accounts)
          () {
            final w = view.wallets.firstWhere((w) => w.id == a.walletId);
            final p = w.pockets.where((p) => p.key == a.pocket).firstOrNull;
            return QuickCandidate([
              w.institutionName,
              w.name,
              ?p?.name,
            ], exponent: exponentOf(a.currency));
          }(),
      ];
      final r = parseQuickEntry(
        text,
        accounts: names,
        budgets: [
          for (final b in view.budgets) QuickCandidate([b.name]),
        ],
        categories: [
          for (final c in options) QuickCandidate([categoryName(l10n, c.code)]),
        ],
        fallbackExponent: exponentOf(account.currency),
        dates: server,
      );
      final target = r.account == null ? account : accounts[r.account!];
      final key = r.budget == null ? null : view.budgets[r.budget!].key;
      final offered = server ? budgetsOn(view, target) : target.budgets;
      setState(() {
        if (r.account != null || key != null) {
          bool has(String? k) => !_income && offered.any((b) => b.key == k);
          // The Budget named, else the one chosen if the account offers it.
          final next = has(key)
              ? key
              : has(budget?.key)
              ? budget?.key
              : null;
          _picked = (
            walletId: target.walletId,
            pocket: target.pocket,
            budget: next,
          );
          if (next != budget?.key) _category = null;
          if (next != null && next == key) _budgetPicked = true;
        }
        if (r.category != null) {
          final id = options[r.category!].id;
          if (!_income && !_budgetPicked) {
            _picked = (
              walletId: target.walletId,
              pocket: target.pocket,
              budget: budgetFor(target, id),
            );
          }
          _category = (id: id);
        }
        if (r.amountMinor != null) _keys = '${r.amountMinor}';
        if (r.note.isNotEmpty) _note.text = r.note;
        if (r.daysAgo != null) {
          final now = DateTime.now();
          _day = r.daysAgo == 0
              ? null
              : DateTime(now.year, now.month, now.day - r.daysAgo!);
        }
      });
    }

    // Once the categories are known or known to be missing, so the line can
    // name one.
    if (_line case final line? when catalog == null || !catalog.isLoading) {
      _line = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) fill(line);
      });
    }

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
    } else if (edit != null) {
      // The balances already hold this journal: only the server can tell.
      warning = null;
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

    Future<void> change() async {
      final corrected = await saveEdit(
        edit!,
        view: view,
        from: _income ? null : place,
        to: _income ? place : null,
        amount: value,
        at: _day == null ? edit.at : onDay(_day!, edit.at),
        note: note ?? '',
        category: category?.id == edit.journal.categoryId ? null : category?.id,
        cell: _income
            ? ''
            : account.budgeted
            ? budget?.name ?? l10n.freeFunds
            : account.label,
      );
      // The journal in this sheet is history now; its correction is another.
      if (corrected && mounted) _close();
    }

    Future<void> save() async {
      final message = SavedMessage.of(context);
      final router = GoRouter.of(context);
      var saved = l10n.addSaved(title, typed);
      JournalOutcome? outcome;
      if (server) {
        final side = (
          place: place,
          account: account.label,
          budget: budget?.name,
          budgeted: account.budgeted,
        );
        final accountId = account.pocket ?? account.walletId;
        outcome = await post(
          request!,
          (at) => ActivityRecord(
            kind: _income ? ActivityKind.income : ActivityKind.expense,
            from: _income ? null : side,
            to: _income ? side : null,
            amountMinor: value,
            currency: account.currency,
            occurredAt: day(at),
            note: note,
          ),
          (repo, key, at) => _income
              ? repo.income(
                  accountId: accountId,
                  amountMinor: value,
                  idempotencyKey: key,
                  occurredAt: day(at),
                  note: note,
                  categoryId: category?.id,
                )
              : repo.expense(
                  accountId: accountId,
                  budgetId: budget?.key,
                  amountMinor: value,
                  idempotencyKey: key,
                  occurredAt: day(at),
                  note: note,
                  categoryId: category?.id,
                ),
        );
        if (outcome == null) return;
        if (outcome.overspent) {
          saved = l10n.addSavedOverspent(
            title,
            typed,
            budget?.name ?? l10n.freeFunds,
          );
        }
      } else {
        ref.read(journalProvider.notifier).add(entry);
      }
      // Money is in Free Funds now: offer to split it (S36).
      final allocate =
          _income && account.budgeted && account.budgets.isNotEmpty;
      final accountKey = account.pocket ?? account.walletId;
      if (mounted) _close();
      message.show(
        saved,
        journalId: outcome?.journalId,
        next: allocate
            ? (
                label: l10n.allocateAction,
                onTap: () => router.push('/allocate?account=$accountKey'),
              )
            : (outcome?.overspent ?? false) && budget != null
            ? (
                label: l10n.budgetCoverOpen,
                onTap: () =>
                    router.go('/budgets/${Uri.encodeComponent(budget.key)}'),
              )
            : null,
      );
    }

    void toggle(_Open which) {
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() => _open = _open == which ? null : which);
    }

    void picked(Place next) => setState(() {
      _picked = next;
      // The journal's own category outlives a correction of its Budget.
      if (edit == null) _category = null;
      _open = null;
    });

    // A second tap takes the category off. Its Budget comes and goes with it
    // until the user picks one.
    void categorise(String? id) => setState(() {
      _open = null;
      final next = id == category?.id && edit == null ? null : id;
      if (!_income &&
          account.budgeted &&
          !_budgetPicked &&
          (next != null || _budgetBrought)) {
        _budgetBrought = next != null;
        _picked = (
          walletId: account.walletId,
          pocket: account.pocket,
          budget: budgetFor(account, next),
        );
      }
      _category = (id: next);
    });

    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    final own = edit == null ? today : DateUtils.dateOnly(edit.at);
    final on = _day ?? own;
    final dayLabel = switch (today.difference(on).inHours) {
      < 12 => l10n.activityToday,
      < 36 => l10n.activityYesterday,
      _ => DateFormat(
        on.year == today.year ? 'd MMM' : 'd MMM y',
        l10n.localeName,
      ).format(on),
    };

    _calculate = () {
      setState(() => _open = null);
      showCalculator(
        context,
        title: l10n.calcTitle,
        keys: _keys,
        format: (minor) => exactMoney(minor, account.currency, l10n.localeName),
        onChanged: (keys) {
          if (mounted) setState(() => _keys = keys);
        },
      );
    };

    Widget row(
      _Open which,
      String id,
      String label,
      String value,
      Widget Function() panel, [
      Widget? leading,
    ]) => EntryRow(
      id: id,
      label: label,
      value: value,
      leading: leading,
      onTap: sending ? null : () => toggle(which),
      panel: _open == which ? panel() : null,
    );

    final can = edit == null
        ? amount != null && error == null
        : amount != null && amount > 0;
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.addBackButton,
        onClose: _close,
        middle: edit != null
            ? Text(
                journalTypeName(l10n, edit.journal.type),
                style: theme.textTheme.titleMedium,
              )
            : KindPill(
                kind: widget.kind,
                onKind: sending ? null : widget.onKind,
              ),
        confirmId: SemanticsIds.addSaveButton,
        confirmLabel: sending ? l10n.reviewSaving : l10n.save,
        busy: sending,
        onConfirm: !can || sending ? null : (edit == null ? save : change),
      ),
      // As high as a transfer (ADR-0062), and never lower than it has been.
      bottom: const SizedBox.shrink(),
      children: [
        const TourHint(),
        EntryForm(
          amount: typed,
          hint: hint,
          warning: warning,
          onAmount: sending ? null : _calculate,
          rows: [
            NoteRow(
              controller: _note,
              enabled: !sending,
              onChanged: (_) => setState(() {}),
              buttons: [
                if (edit == null) ...[
                  _LineButton(
                    id: SemanticsIds.addQuickButton,
                    icon: Icons.bolt,
                    label: l10n.addMenuQuick,
                    onTap: sending ? null : () => _ask(showQuickSheet),
                  ),
                  if (ref.watch(speechAvailableProvider).value ?? false)
                    _LineButton(
                      id: SemanticsIds.addVoiceButton,
                      icon: Icons.mic_none,
                      label: l10n.voiceStart,
                      onTap: sending ? null : () => _ask(showVoiceSheet),
                    ),
                ],
              ],
            ),
            row(
              _Open.account,
              SemanticsIds.addAccountButton,
              l10n.navWallet,
              account.label,
              () => PickPanel(
                options: accountOptions(l10n, view),
                selected: (a) =>
                    a.walletId == account.walletId &&
                    a.pocket == account.pocket,
                onPick: (a) {
                  _budgetPicked = edit != null;
                  final keeps =
                      edit != null &&
                      budgetsOn(view, a).any((b) => b.key == budget?.key);
                  picked((
                    walletId: a.walletId,
                    pocket: a.pocket,
                    budget: keeps ? budget?.key : null,
                  ));
                },
              ),
              accountSwatch(view, account),
            ),
            if (!_income && account.budgeted)
              row(
                _Open.budget,
                SemanticsIds.addBudgetButton,
                l10n.billsBudget,
                budget?.name ?? l10n.freeFunds,
                () => PickPanel(
                  options: budgetOptions(l10n, account, budgets: budgets),
                  selected: (b) => b.budget == budget?.key,
                  onPick: (b) {
                    _budgetPicked = true;
                    picked((
                      walletId: account.walletId,
                      pocket: account.pocket,
                      budget: b.budget,
                    ));
                  },
                ),
              ),
            if (options.isNotEmpty)
              row(
                _Open.category,
                SemanticsIds.addCategoryButton,
                l10n.cardsCategory,
                category == null
                    ? l10n.billsNoChoice
                    : categoryName(l10n, category.code),
                () => PickPanel<({String? id})>(
                  options: categoryOptions(
                    l10n,
                    options,
                    // A journal's category can be changed, not removed.
                    none: edit?.journal.categoryId == null,
                  ),
                  selected: (c) => c.id == category?.id,
                  onPick: (c) => categorise(c.id),
                ),
              ),
            // The sample keeps no dates.
            if (server)
              row(
                _Open.day,
                SemanticsIds.addDayButton,
                l10n.billsDate,
                dayLabel,
                () => Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                  child: DayCalendar(
                    idPrefix: SemanticsIds.addDayItem,
                    day: on,
                    // As far back as the server takes it (BR-05).
                    first: edit?.firstDay(now) ?? firstEntryDay(now),
                    last: today,
                    onPick: (d) => setState(() {
                      _day = d == own ? null : d;
                      _open = null;
                    }),
                  ),
                ),
              ),
          ],
        ),
        if (request != null) ?failureText(request),
      ],
    );
  }
}

/// Beside the note: another way to fill the form.
class _LineButton extends StatelessWidget {
  const _LineButton({
    required this.id,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String id;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      identifier: id,
      child: IconButton.filled(
        icon: Icon(icon, size: 20),
        tooltip: label,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(44),
          backgroundColor: colors.secondaryContainer,
          foregroundColor: colors.onSurface,
        ),
        onPressed: onTap,
      ),
    );
  }
}
