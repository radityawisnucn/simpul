import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design/states.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/budget_icons.dart';
import '../../../core/design/icon_pill.dart';
import '../../../core/design/keypad.dart';
import '../../../core/design/motion.dart';
import '../../../core/design/range_calendar.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../core/speech.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/calc.dart';
import '../../money_view/journal.dart';
import '../../money_view/money_view.dart' show BudgetView;
import '../../money_view/money_view_provider.dart';
import '../../setup/domain/money.dart';
import '../../wealth/domain/asset.dart';
import '../../money/data/money_repository.dart';
import '../domain/category_guess.dart';
import '../domain/quick_entry.dart';
import '../../wallet/presentation/add_sheet.dart';
import 'accounts.dart';
import 'categories.dart';
import 'entry_edit.dart';
import 'entry_form.dart';
import 'entry_parts.dart';
import 'journal_attempt.dart';
import '../../tour/presentation/tour_hint.dart';
import 'quick_line.dart';
import 'saved_message.dart';

/// S24 to S27 and S34: record spending or income.
class RecordScreen extends ConsumerStatefulWidget {
  const RecordScreen({
    super.key,
    required this.kind,
    required this.onKind,
    this.way = EntryWay.manual,
    this.line,
    this.edit,
  });

  /// Spending or income; a transfer has its own form.
  final EntryKind kind;
  final ValueChanged<EntryKind> onKind;

  /// What takes the place of the keypad at first.
  final EntryWay way;

  /// A line that fills the form to begin with, without showing itself.
  final String? line;

  /// Changes this journal instead of recording one; its kind stays.
  final EntryEdit? edit;

  @override
  ConsumerState<RecordScreen> createState() => _RecordScreenState();
}

enum _Open { account, budget, day }

/// What the form holds without the quick line: every letter of the line starts
/// from here, so a word taken out of it is out of the form too.
class _Before {
  _Before({
    required this.keys,
    required this.note,
    required this.picked,
    required this.category,
    required this.day,
    required this.budgetPicked,
    required this.kind,
  });

  final String keys;
  String note;
  Place? picked;
  ({String? id})? category;
  DateTime? day;
  bool budgetPicked;
  EntryKind kind;

  /// Changed by hand since: the line does not change these any more.
  final byHand = <_Field>{};
}

enum _Field { note, place, category, day }

class _RecordScreenState extends ConsumerState<RecordScreen>
    with JournalAttempt<RecordScreen>, JournalEditing<RecordScreen> {
  late final _note = TextEditingController(text: widget.edit?.journal.note);

  late final _line = QuickLineController()..text = widget.line ?? '';
  final _lineFocus = FocusNode();

  /// The quick line is in the place of the keypad (BR-47).
  late var _lining = widget.way != EntryWay.manual;
  _Before? _before;

  /// The line has to be read again, once the form shows the kind or knows the
  /// categories it names.
  late var _reread = widget.line != null;

  /// The user chose spending or income, so the line no longer does.
  var _kindPicked = false;

  /// Reads a line with the names on screen; set by every build.
  late QuickEntry Function(String line) _read;

  late final _speech = ref.read(speechProvider);
  var _listening = false;
  var _heard = false;
  var _failed = false;
  bool get _income => widget.kind == EntryKind.income;

  /// The choices shown in place of the keypad.
  _Open? _open;
  var _allCategories = false;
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

  @override
  void didUpdateWidget(RecordScreen old) {
    super.didUpdateWidget(old);
    if (old.kind != widget.kind) {
      _category = null;
      _open = null;
    }
  }

  @override
  void initState() {
    super.initState();
    _lineFocus.addListener(() {
      if (_lineFocus.hasFocus && _heard) setState(() => _heard = false);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.way == EntryWay.quick) _lineFocus.requestFocus();
      if (widget.way == EntryWay.voice) _listen();
    });
  }

  @override
  void dispose() {
    if (_listening) _speech.stop();
    _note.dispose();
    _line.dispose();
    _lineFocus.dispose();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/home');

  _Before _now() => _Before(
    keys: _keys,
    note: _note.text,
    picked: _picked,
    category: _category,
    day: _day,
    budgetPicked: _budgetPicked,
    kind: widget.kind,
  );

  /// The keypad and the line take each other's place.
  void _swap() {
    if (_listening) _speech.stop();
    setState(() {
      _open = null;
      _lining = !_lining;
      _failed = _heard = false;
      // What the line filled in stays, and the next one starts from it.
      _before = null;
      _line.clear();
    });
    _lining ? _lineFocus.requestFocus() : _lineFocus.unfocus();
  }

  /// [field] was changed by hand: that holds, whatever the line says.
  void _byHand(_Field field) {
    final before = _before;
    if (before == null) return;
    before.byHand.add(field);
    switch (field) {
      case _Field.note:
        before.note = _note.text;
      case _Field.place:
        before
          ..picked = _picked
          ..category = _category
          ..budgetPicked = _budgetPicked;
      case _Field.category:
        // It may have brought a Budget.
        before
          ..picked = _picked
          ..category = _category;
      case _Field.day:
        before.day = _day;
    }
  }

  void _typed(String _) => setState(() => _reread = true);

  Future<void> _listen() async {
    if (_listening) return _speech.finish();
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = AppLocalizations.of(context);
    final view = ref.read(moneyViewProvider);
    setState(() {
      _lining = true;
      _open = null;
      _listening = true;
      _heard = _failed = false;
    });
    // What was typed before stays, and what is said goes on from it.
    final typed = _line.text.trim();
    String on(String words) => [typed, words.trim()].join(' ').trim();
    var said = const <String>[];
    var failed = false;
    try {
      said = await _speech.listen(
        speechLanguages(l10n.localeName, currency: view.currency),
        names: {
          for (final w in view.wallets) ...[w.institutionName, w.name],
          for (final b in view.budgets) b.name,
          ...spokenNames,
        }.toList(),
        onHeard: (words) {
          if (!mounted || !_listening) return;
          _line.text = on(words);
          setState(() => _reread = true);
        },
      );
    } on SpeechFailed {
      failed = true;
    }
    if (!mounted) return;
    // The reading that says the most; the recogniser's own order otherwise.
    final readings = [
      for (final words in said)
        if (on(words) case final line when words.trim().isNotEmpty)
          (line, _read(line).fields),
    ];
    setState(() {
      _listening = false;
      _failed = failed;
      _heard = readings.isNotEmpty;
      if (readings.isNotEmpty) {
        _line.text = readings.reduce((a, b) => b.$2 > a.$2 ? b : a).$1;
      } else {
        _line.text = typed;
      }
      _reread = true;
    });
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
        children: [
          EmptyView(
            title: l10n.walletsNone,
            body: l10n.walletsNoneBody,
            actions: [
              // Only the server takes a Wallet after setup.
              if (server)
                (
                  id: SemanticsIds.addWalletButton,
                  label: l10n.walletsAdd,
                  onTap: () => addWallet(context),
                ),
            ],
          ),
        ],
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
    // The server takes a Budget the account holds nothing of yet (BR-03).
    List<BudgetView> offeredBy(Account a) =>
        server ? budgetsOn(view, a) : a.budgets;
    (Account, BudgetView?) placeOf(Place? wanted) {
      final account =
          accounts
              .where(
                (a) =>
                    a.walletId == wanted?.walletId &&
                    a.pocket == wanted?.pocket,
              )
              .firstOrNull ??
          accounts.first;
      return (
        account,
        _income || !account.budgeted
            ? null
            : offeredBy(
                account,
              ).where((b) => b.key == wanted?.budget).firstOrNull,
      );
    }

    final (account, budget) = placeOf(_picked ?? last);
    final budgets = offeredBy(account);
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
    // For a part without one of its own, that of the whole.
    String? budgetFor(Account a, String? category) {
      final code = options.where((c) => c.id == category).firstOrNull?.code;
      if (code == null) return null;
      final whole = options.where((c) => c.code == wholeOf(code)).firstOrNull;
      for (final id in [category, whole?.id]) {
        final all = a.budgets.where((b) => b.defaultCategoryId == id).toList()
          ..sort((x, y) => y.remainingMinor.compareTo(x.remainingMinor));
        if (all.isNotEmpty) return all.first.key;
      }
      return null;
    }

    // The names a line can use. The account on the form comes first: it is
    // the one meant among the Pockets of a Wallet.
    final inOrder = [
      account,
      for (final a in accounts)
        if (a != account) a,
    ];
    final english = lookupAppLocalizations(const Locale('en'));
    final indonesian = lookupAppLocalizations(const Locale('id'));
    _read = (line) => parseQuickEntry(
      line,
      accounts: [
        for (final a in inOrder)
          () {
            final w = view.wallets.firstWhere((w) => w.id == a.walletId);
            final p = w.pockets.where((p) => p.key == a.pocket).firstOrNull;
            return QuickCandidate(
              [
                w.institutionName,
                // "Bank Jago" is called Jago.
                w.institutionName.replaceFirst(RegExp(r'^Bank\s+'), ''),
                w.name,
                ?p?.name,
              ],
              exponent: exponentOf(a.currency),
              group: a.walletId,
            );
          }(),
      ],
      budgets: [
        for (final b in view.budgets) QuickCandidate([b.name]),
      ],
      // In either language, whatever the app speaks.
      categories: [
        for (final c in options)
          QuickCandidate([
            categoryName(indonesian, c.code),
            categoryName(english, c.code),
          ]),
      ],
      fallbackExponent: exponentOf(account.currency),
      dates: server,
    );

    // BR-47: fills the form from the line; what it does not name stays as it
    // was before the line.
    void fill() {
      final text = _line.text;
      final before = _before ??= _now();
      final kind = _kindPicked || !soundsLikeIncome(text)
          ? before.kind
          : EntryKind.income;
      if (kind != widget.kind) {
        _reread = true;
        widget.onKind(kind);
        return;
      }
      final r = _read(text);
      setState(() {
        _keys = before.keys;
        _picked = before.picked;
        _category = before.category;
        _day = before.day;
        _budgetPicked = before.budgetPicked;
        _note.text = before.note;

        final (from, held) = placeOf(_picked ?? last);
        final hand = before.byHand;
        final placed = hand.contains(_Field.place);
        final target = placed || r.account == null ? from : inOrder[r.account!];
        final key = r.budget == null ? null : view.budgets[r.budget!].key;
        if (!placed && (r.account != null || key != null)) {
          bool has(String? k) =>
              !_income && offeredBy(target).any((b) => b.key == k);
          // The Budget named, else the one chosen if the account offers it.
          final next = has(key)
              ? key
              : has(held?.key)
              ? held?.key
              : null;
          _picked = (
            walletId: target.walletId,
            pocket: target.pocket,
            budget: next,
          );
          if (next != held?.key) _category = null;
          if (next != null && next == key) _budgetPicked = true;
        }
        // Named, or known from the shop: "grab" is a ride. A guess gives way
        // to the category of a Budget that was picked.
        final guess = guessCategory(text);
        final id = hand.contains(_Field.category)
            ? null
            : r.category != null
            ? options[r.category!].id
            : guess == null || _budgetPicked || _category != null
            ? null
            : (options.where((c) => c.code == guess).firstOrNull ??
                      options
                          .where((c) => c.code == wholeOf(guess))
                          .firstOrNull)
                  ?.id;
        if (id != null) {
          final fits = budgetFor(target, id);
          if (!_income &&
              !placed &&
              !_budgetPicked &&
              (fits != null || r.category != null)) {
            _picked = (
              walletId: target.walletId,
              pocket: target.pocket,
              budget: fits,
            );
          }
          _category = (id: id);
        }
        if (r.amountMinor != null) _keys = r.sum ?? '${r.amountMinor}';
        if (r.note.isNotEmpty && !hand.contains(_Field.note)) {
          _note.text = r.note;
        }
        if (r.daysAgo case final ago? when !hand.contains(_Field.day)) {
          final now = DateTime.now();
          _day = ago == 0 ? null : DateTime(now.year, now.month, now.day - ago);
          // As far back as the server takes it (BR-05).
          if (_day?.isBefore(firstEntryDay(now)) ?? false) _day = before.day;
        }
        if (_lining) {
          _line.mark(r.marks);
        } else {
          _line.clear();
          _before = null;
        }
      });
    }

    // Once the categories are known or known to be missing, so the line can
    // name one.
    if (_reread && (catalog == null || !catalog.isLoading)) {
      _reread = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) fill();
      });
    }

    // Everything a line can hold, in names that are on this phone.
    final example = l10n.quickFull(
      () {
        final w = view.wallets.firstWhere((w) => w.id == account.walletId);
        final only =
            view.wallets
                .where((o) => o.institutionName == w.institutionName)
                .length ==
            1;
        // Its bank says which one, unless there are two of that bank.
        return only ? w.institutionName : '${w.institutionName} ${w.name}';
      }(),
      switch (offeredBy(account).where((b) => !b.target).firstOrNull) {
        final b? when !_income => l10n.quickFullBudget(b.name),
        _ => '',
      },
    );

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
      } else {
        ref.read(journalProvider.notifier).add(entry);
      }
      // Money is in Free Funds now: offer to split it (S36).
      final allocate =
          _income && account.budgeted && account.budgets.isNotEmpty;
      final accountKey = account.pocket ?? account.walletId;
      if (mounted) _close();
      final over = outcome?.overspent ?? false;
      final cell = budget?.name ?? l10n.freeFunds;
      // The title can be the Budget or the Wallet already.
      final where = [
        account.label,
        if (account.budgeted) cell,
      ].where((w) => w != title);
      message.show(
        over ? l10n.addSavedOverspent(cell) : title,
        body: over
            ? l10n.addSaved(title, typed)
            : _income
            ? l10n.savedInto('+$typed', account.label)
            : where.isEmpty
            ? typed
            : l10n.savedFrom(typed, where.join(', ')),
        icon: category != null
            ? budgetIcons[categoryIcon(category.code)]
            : budget != null
            ? budgetIcons[budgetIconKey(budget.icon, budget.name)]
            : null,
        color: _income ? Palet.dataLangit : null,
        over: over,
        journalId: outcome?.journalId,
        next: allocate
            ? (
                label: l10n.allocateAction,
                onTap: () => router.push('/allocate?account=$accountKey'),
              )
            : over && budget != null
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
      _byHand(_Field.place);
    });

    // A second tap takes the category off. Its Budget comes and goes with it
    // until the user picks one.
    void categorise(String id) => setState(() {
      // A journal's category can be changed, not removed.
      final off = id == category?.id && edit?.journal.categoryId == null;
      final next = off ? null : id;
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
      _byHand(_Field.category);
    });

    // Picked here it holds, whatever the line says.
    void kindPicked(EntryKind kind) {
      _kindPicked = true;
      if (kind != EntryKind.transfer) {
        _before
          ?..kind = kind
          ..category = null
          ..byHand.remove(_Field.category);
      }
      if (kind != EntryKind.transfer && _line.text.isNotEmpty) _reread = true;
      if (_listening) _speech.stop();
      widget.onKind(kind);
    }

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

    // The chosen category is always among the few on show.
    const few = 5;
    final wholes = [
      for (final c in options)
        if (!isPart(c.code)) c,
    ];
    final whole = category == null
        ? null
        : wholes.where((c) => c.code == wholeOf(category.code)).firstOrNull;
    final parts = [
      for (final c in options)
        if (isPart(c.code) && wholeOf(c.code) == whole?.code) c,
    ];
    final shownCategories = _allCategories || wholes.length <= few
        ? wholes
        : [
            ?whole,
            ...wholes.where((c) => c.id != whole?.id),
            // Its parts take the place of a row of others.
          ].take(parts.isEmpty ? few : 2).toList();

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
            : KindPill(kind: widget.kind, onKind: sending ? null : kindPicked),
        confirmId: SemanticsIds.addSaveButton,
        confirmLabel: sending ? l10n.reviewSaving : l10n.save,
        busy: sending,
        onConfirm: !can || sending ? null : (edit == null ? save : change),
      ),
      bottom: PadSwitcher(
        child: _open != null || _lining
            ? const SizedBox(width: double.infinity)
            : Keypad(
                itemId: SemanticsIds.addKeyItem,
                summing: Keypad.isSum(_keys),
                onKey: (k) => setState(() => _keys = pressKey(_keys, k)),
              ),
      ),
      foot: !_lining
          ? null
          : Padding(
              // Over the home indicator, while no keyboard covers it.
              padding: EdgeInsets.only(
                bottom: math.max(0, MediaQuery.paddingOf(context).bottom - 16),
              ),
              child: QuickLine(
                controller: _line,
                focus: _lineFocus,
                example: example,
                exampleMarks: _read(example).marks,
                voice: ref.watch(speechAvailableProvider).value ?? false,
                listening: _listening,
                heard: _heard,
                failed: _failed,
                enabled: !sending,
                onChanged: _typed,
                onMic: _listen,
              ),
            ),
      children: [
        // Under the tick: other ways to fill the form.
        Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 52),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    identifier: SemanticsIds.addAmountText,
                    liveRegion: true,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(typed, style: theme.textTheme.displayMedium),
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
                ],
              ),
            ),
            if (edit == null)
              PositionedDirectional(
                end: 0,
                top: 0,
                child: Column(
                  spacing: 4,
                  children: [
                    _LineButton(
                      id: SemanticsIds.addQuickButton,
                      icon: _lining ? Icons.dialpad : Icons.bolt,
                      label: _lining ? l10n.quickKeypad : l10n.addMenuQuick,
                      onTap: sending ? null : _swap,
                    ),
                    // The line has one of its own.
                    if (!_lining &&
                        (ref.watch(speechAvailableProvider).value ?? false))
                      _LineButton(
                        id: SemanticsIds.addVoiceButton,
                        icon: Icons.mic,
                        label: l10n.voiceStart,
                        onTap: sending ? null : _listen,
                      ),
                  ],
                ),
              ),
            // Room for the buttons, so the note below starts under them.
            SizedBox(height: _lining ? 56 : 100),
          ],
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
        if (request != null) ?failureText(request),
        NoteField(
          controller: _note,
          enabled: !sending,
          onChanged: (_) => setState(() => _byHand(_Field.note)),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            PickPill(
              id: SemanticsIds.addAccountButton,
              label: account.label,
              leading: accountSwatch(view, account),
              open: _open == _Open.account,
              onTap: () => toggle(_Open.account),
            ),
            if (!_income && account.budgeted)
              PickPill(
                id: SemanticsIds.addBudgetButton,
                label: budget?.name ?? l10n.freeFunds,
                open: _open == _Open.budget,
                onTap: () => toggle(_Open.budget),
              ),
            // The sample keeps no dates.
            if (server)
              PickPill(
                id: SemanticsIds.addDayButton,
                label: dayLabel,
                open: _open == _Open.day,
                onTap: () => toggle(_Open.day),
              ),
          ],
        ),
        // Under what opened it; the keypad below makes room (ADR-0059).
        PadSwitcher(
          child: switch (_open) {
            _Open.account => Padding(
              key: const ValueKey(_Open.account),
              padding: const EdgeInsets.only(top: 12),
              child: PickPanel(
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
            ),
            _Open.budget => Padding(
              key: const ValueKey(_Open.budget),
              padding: const EdgeInsets.only(top: 12),
              child: PickPanel(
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
            _Open.day => Padding(
              key: const ValueKey(_Open.day),
              padding: const EdgeInsets.only(top: 12),
              child: SimpulCard(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
                  child: DayCalendar(
                    idPrefix: SemanticsIds.addDayItem,
                    day: on,
                    // As far back as the server takes it (BR-05).
                    first: edit?.firstDay(now) ?? firstEntryDay(now),
                    last: today,
                    onPick: (d) => setState(() {
                      _day = d == own ? null : d;
                      _open = null;
                      _byHand(_Field.day);
                    }),
                  ),
                ),
              ),
            ),
            null => const SizedBox(width: double.infinity),
          },
        ),
        if (options.isNotEmpty) ...[
          const SizedBox(height: 8),
          SmoothSize(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              children: [
                for (final c in shownCategories)
                  IconPill(
                    id: '${SemanticsIds.addCategoryOption}.${c.code}',
                    icon: budgetIcons[categoryIcon(c.code)],
                    color: categoryColor(context, c.code),
                    label: categoryName(l10n, c.code),
                    selected: c.id == whole?.id,
                    // On a whole with a part picked it takes both off.
                    onTap: () =>
                        categorise(c.id == whole?.id ? category!.id : c.id),
                  ),
                if (wholes.length > few)
                  Semantics(
                    identifier: SemanticsIds.addCategoryButton,
                    expanded: _allCategories,
                    child: TextButton.icon(
                      iconAlignment: IconAlignment.end,
                      icon: Icon(
                        _allCategories ? Icons.expand_less : Icons.expand_more,
                        size: 18,
                      ),
                      style: TextButton.styleFrom(
                        textStyle: theme.textTheme.labelMedium,
                      ),
                      onPressed: () =>
                          setState(() => _allCategories = !_allCategories),
                      label: Text(l10n.addCategoryAll),
                    ),
                  ),
              ],
            ),
          ),
          SmoothSize(
            child: Center(
              child: CategoryParts(
                centered: true,
                idPrefix: SemanticsIds.addCategoryOption,
                selected: category?.code,
                codes: [for (final c in parts) c.code],
                onSelected: (code) {
                  final id = options.firstWhere((c) => c.code == code).id;
                  // Not a second tap: the whole takes the place of the part.
                  if (id != category?.id) categorise(id);
                },
              ),
            ),
          ),
        ],
        const SizedBox(height: 4),
        const TourHint(),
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
          backgroundColor: colors.surface,
          foregroundColor: colors.onSurface,
        ),
        onPressed: onTap,
      ),
    );
  }
}
