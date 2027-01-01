import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'target_saver.dart';
import '../../../core/design/message.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/choice_row.dart';
import '../../../core/design/icon_pill.dart';
import '../../../core/design/motion.dart';
import '../../../core/design/sheet.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../allocate/domain/allocation.dart';
import '../../money/data/money_repository.dart' show JournalOutcome;
import '../../money_view/envelopes.dart';
import '../../money_view/journal.dart';
import '../../money_view/money_view.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/accounts.dart';
import '../../record/presentation/entry_parts.dart' show WalletField;
import '../../record/presentation/journal_attempt.dart';
import '../../setup/domain/money.dart';
import '../../setup/domain/setup_draft.dart'
    show SetupGoal, freeFundsServerName, maxNameLength;
import '../../setup/presentation/amount_field.dart';
import '../../setup/presentation/figure_head.dart';
import '../domain/goal_parts.dart';
import '../domain/quick_target.dart';
import '../domain/target_form.dart';
import 'parts_editor.dart';
import 'quick_target_field.dart';
import 'target_date_picker.dart';

String _keyOf(Account a) => a.pocket ?? a.walletId;

/// "Target baru", in a sheet: a savings Budget with its target and date, by
/// hand or from one line typed or said (ADR-0041). A
/// first amount from the Free Funds of one Wallet is optional (ADR-0018,
/// FR-ENV-02).
///
/// Setup uses the same form (ADR-0073): with [onGoal] what was filled in goes
/// there, to become a Budget with the rest. There is no Wallet to save from yet.
class TargetFormScreen extends ConsumerStatefulWidget {
  const TargetFormScreen({
    super.key,
    this.goal,
    this.currency,
    this.taken = const {},
    this.onGoal,
    this.onRemove,
  });

  /// What it starts with.
  final SetupGoal? goal;
  final String? currency;

  /// Names of the draft's other Budgets.
  final Set<String> taken;
  final ValueChanged<SetupGoal>? onGoal;
  final VoidCallback? onRemove;

  @override
  ConsumerState<TargetFormScreen> createState() => _TargetFormScreenState();
}

class _TargetFormScreenState extends ConsumerState<TargetFormScreen>
    with JournalAttempt<TargetFormScreen> {
  final _name = TextEditingController();
  final _target = TextEditingController();
  final _first = TextEditingController();
  DateTime? _date;
  final _parts = <PartDraft>[];

  /// The target follows the parts until the user types one.
  var _follows = true;

  /// One sentence can be typed or said to fill in the rest.
  var _quick = false;

  /// The calendar is open in the sheet.
  var _picking = false;
  String? _account;
  var _errors = <TargetError>{};

  @override
  void initState() {
    super.initState();
    if (widget.goal case final goal?) {
      _name.text = goal.name;
      _date = goal.date;
      _follows = goal.targetMinor == partsTotal(goal.parts);
    }
  }

  var _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final goal = widget.goal;
    if (_filled || goal == null) return;
    _filled = true;
    final locale = AppLocalizations.of(context).localeName;
    final currency = widget.currency!;
    if (goal.targetMinor > 0) {
      _target.text = amountText(goal.targetMinor, currency, locale);
    }
    _parts.addAll([
      for (final p in goal.parts) PartDraft.of(p, currency, locale),
    ]);
  }

  /// The Budget a failed attempt already made: a retry funds it instead of
  /// making a second one, whatever the first amount became.
  ({Object budget, String id})? _created;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _first.dispose();
    for (final r in _parts) {
      r.dispose();
    }
    super.dispose();
  }

  /// Fills in what [line] settled and leaves the rest as it is.
  void _fill(String line, String currency, DateTime today) {
    final l10n = AppLocalizations.of(context);
    final read = parseQuickTarget(
      line,
      today: today,
      exponent: currency == 'USD' ? 2 : 0,
    );
    final old = [..._parts];
    setState(() {
      _errors = {};
      if (read.name.isNotEmpty) _name.text = read.name;
      if (read.targetMinor case final minor?) {
        _target.text = amountText(minor, currency, l10n.localeName);
        _follows = minor == partsTotal(read.parts);
        _parts
          ..clear()
          ..addAll([
            for (final p in read.parts)
              PartDraft.of(p, currency, l10n.localeName),
          ]);
      }
      if (read.date case final date?) {
        _date = date;
        _picking = false;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final r in old) {
        if (!_parts.contains(r)) r.dispose();
      }
    });
  }

  void _partsChanged(String currency) => setState(() {
    _errors = {};
    if (!_follows) return;
    final sum = partsTotal(partsOf(_parts, currency));
    _target.text = sum == 0
        ? ''
        : amountText(sum, currency, AppLocalizations.of(context).localeName);
  });

  void _close() => context.canPop() ? context.pop() : context.go('/goals');

  Future<void> _save(
    Account? account,
    String currency,
    DateTime today,
    Set<String> taken, {
    required bool server,
  }) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final form = TargetForm(
      name: _name.text,
      targetMinor: parseMoney(_target.text, currency),
      targetDate: _date,
      accountKey: account == null ? null : _keyOf(account),
      amountMinor: parseMoney(_first.text, currency),
      parts: partsOf(_parts, currency),
    );
    final errors = form.validate(
      today: today,
      freeFundsMinor: account?.freeFundsMinor ?? 0,
      takenNames: taken,
    );
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return;
    }
    final name = form.name.trim();
    final (target, date, amount) = (
      form.targetMinor!,
      form.targetDate!,
      form.amountMinor!,
    );
    if (widget.onGoal case final give?) {
      give(
        SetupGoal(
          id: widget.goal!.id,
          name: name,
          targetMinor: target,
          date: date,
          parts: form.parts,
        ),
      );
      return _close();
    }
    if (server) {
      final outcome = await post(form.request, null, (repo, key, at) async {
        final made = _created;
        final id = made != null && made.budget == form.budget
            ? made.id
            : await repo.createTarget(
                name: name,
                targetMinor: target,
                targetDate: date,
                parts: form.parts,
              );
        _created = (budget: form.budget, id: id);
        if (amount == 0) return const JournalOutcome(overspent: false);
        return repo.allocate(
          accountId: _keyOf(account!),
          lines: [BudgetShare(budgetId: id, amountMinor: amount)],
          idempotencyKey: key,
          occurredAt: at,
        );
      });
      if (outcome == null) return;
      _created = null;
    } else {
      final from = account!;
      // The sample and a draft keep their money in memory.
      ref
          .read(journalProvider.notifier)
          .add(
            Entry(
              from: (
                walletId: from.walletId,
                pocket: from.pocket,
                budget: null,
              ),
              to: (walletId: from.walletId, pocket: from.pocket, budget: name),
              amountMinor: amount,
              title: l10n.transferTitle(l10n.freeFunds, name),
              detail: l10n.transferNotSpent,
              opens: BudgetView(
                name: name,
                remainingMinor: 0,
                limitMinor: target,
                target: true,
                targetDate: date,
                parts: form.parts,
              ),
            ),
          );
    }
    if (mounted) _close();
    showMessage(messenger, l10n.targetSaved(name), icon: targetIcon(name));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final view = ref.watch(moneyViewProvider);
    final setup = widget.onGoal != null;
    final server = serverMode;
    final today = DateUtils.dateOnly(DateTime.now());
    final accounts = [
      if (!setup)
        for (final a in accountsOf(view))
          if (a.budgeted && a.currency == view.currency) a,
    ];

    Widget page(
      List<Widget> children, {
      List<Widget> actions = const [],
      Widget? trailing,
    }) => SimpulPage(
      trailing: trailing,
      title: l10n.targetFormTitle,
      backId: SemanticsIds.targetBackButton,
      onBack: _close,
      actions: actions,
      children: children,
    );

    // Money in memory hangs on a Wallet; the server takes a goal without one.
    if (accounts.isEmpty && !server && !setup) {
      return page([
        Semantics(
          identifier: SemanticsIds.targetEmptyText,
          child: Text(l10n.targetNoAccount),
        ),
      ]);
    }

    final account =
        accounts.where((a) => _keyOf(a) == _account).firstOrNull ??
        ([...accounts]
              ..sort((a, b) => b.freeFundsMinor.compareTo(a.freeFundsMinor)))
            .firstOrNull;
    final currency = widget.currency ?? view.currency;
    String money(int minor) => formatMoney(minor, currency, l10n.localeName);
    final taken = {
      if (!setup) ...[for (final e in envelopesOf(view)) e.name],
      ...widget.taken,
      l10n.freeFunds,
      freeFundsServerName,
    };
    final form = TargetForm(
      name: _name.text,
      targetMinor: parseMoney(_target.text, currency),
      targetDate: _date,
      accountKey: account == null ? null : _keyOf(account),
      amountMinor: parseMoney(_first.text, currency),
      parts: partsOf(_parts, currency),
    );
    final message = _errors.isEmpty
        ? null
        : switch (_errors.first) {
            TargetError.name => l10n.targetErrorName,
            TargetError.nameTaken => l10n.budgetNameTaken,
            TargetError.target => l10n.targetErrorTarget(
              exactMoney(maxAmountMinor, currency, l10n.localeName),
            ),
            TargetError.parts => l10n.goalPartsIncomplete,
            TargetError.partsOver => l10n.goalPartsOver,
            TargetError.date => l10n.targetErrorDate,
            TargetError.account => l10n.targetNoAccount,
            TargetError.amount => l10n.targetErrorAmount,
            TargetError.over => l10n.budgetOverFree(
              money(account?.freeFundsMinor ?? 0),
            ),
          };
    void edited() => setState(() => _errors = {});

    return page(
      [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            FigureHead(
              currency: currency,
              amount: _target,
              amountId: SemanticsIds.targetAmountInput,
              amountLabel: l10n.targetAmount,
              onAmount: (text) {
                _follows = text.isEmpty;
                edited();
              },
              name: _name,
              nameId: SemanticsIds.targetNameInput,
              nameHint: l10n.targetNameHint,
              maxName: maxNameLength,
              onName: (_) => edited(),
              error: message,
              errorId: SemanticsIds.targetErrorText,
            ),
            // Another way to fill it: out of the way until it is asked for.
            SmoothSize(
              child: _quick
                  ? QuickTargetField(
                      onLine: (line) => _fill(line, currency, today),
                    )
                  : PillWrap(
                      children: [
                        DashedPill(
                          id: SemanticsIds.targetQuickButton,
                          label: l10n.targetQuickAdd,
                          onPressed: () => setState(() => _quick = true),
                        ),
                      ],
                    ),
            ),
            RowCard(
              children: [
                NavRow(
                  id: SemanticsIds.targetDateButton,
                  label: l10n.targetDate,
                  value: _date == null
                      ? l10n.targetDatePick
                      : DateFormat.yMMMMd(l10n.localeName).format(_date!),
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    setState(() => _picking = !_picking);
                  },
                ),
              ],
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: _picking
                  ? TargetCalendar(
                      today: today,
                      initial: _date,
                      onChanged: (d) => setState(() {
                        _date = d;
                        _picking = false;
                        _errors = {};
                      }),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            PillWrap(
              children: [
                for (final (i, months) in const [3, 6, 12, 24].indexed)
                  () {
                    final day = DateTime(
                      today.year,
                      today.month + months + 1,
                      0,
                    );
                    return IconPill(
                      id: '${SemanticsIds.targetDateItem}.$i',
                      label: DateFormat.yMMM(l10n.localeName).format(day),
                      selected: _date == day,
                      onTap: () => setState(() {
                        _date = day;
                        _picking = false;
                        _errors = {};
                      }),
                    );
                  }(),
              ],
            ),
            _Label(l10n.goalPartsTitle),
            PartsEditor(
              rows: _parts,
              currency: currency,
              onChanged: () => _partsChanged(currency),
            ),
            if (account != null) ...[
              _Label(l10n.targetSetAside),
              Semantics(
                identifier: SemanticsIds.targetFirstInput,
                child: MoneyField(
                  label: l10n.targetFirst,
                  controller: _first,
                  currency: currency,
                  onChanged: (_) => edited(),
                ),
              ),
              WalletField(
                id: SemanticsIds.targetAccountButton,
                label: l10n.targetWallet,
                view: view,
                selected: account,
                options: [
                  for (final o in accountOptions(
                    l10n,
                    view,
                    idOf: (a) =>
                        '${SemanticsIds.targetAccountItem}.${_keyOf(a)}',
                  ))
                    if (accounts.any((a) => _keyOf(a) == _keyOf(o.result))) o,
                ],
                onSelected: (a) => setState(() {
                  _account = _keyOf(a);
                  _errors = {};
                }),
              ),
              Text(
                '${l10n.freeFundsIn(account.label)}: '
                '${money(account.freeFundsMinor)}',
                style: theme.textTheme.bodySmall!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ],
      trailing: ConfirmButton(
        id: SemanticsIds.targetSaveButton,
        label: sending ? l10n.reviewSaving : l10n.targetSave,
        busy: sending,
        onPressed: sending
            ? null
            : () => _save(account, currency, today, taken, server: server),
      ),
      actions: [
        ?failureText(form.request),
        if (widget.onRemove case final remove?)
          Semantics(
            identifier: SemanticsIds.targetRemoveButton,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              onPressed: () {
                _close();
                remove();
              },
              child: Text(l10n.setupItemRemove(widget.goal!.name)),
            ),
          ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall!.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}
