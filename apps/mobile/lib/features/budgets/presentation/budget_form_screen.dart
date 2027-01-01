import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/message.dart';
import '../../../core/api_error.dart';
import '../../../core/design/budget_icons.dart';
import '../../../core/design/choice_row.dart';
import '../../../core/design/motion.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/envelopes.dart';
import '../../money_view/money_view_provider.dart';
import '../../record/presentation/categories.dart';
import '../../record/presentation/journal_attempt.dart' show moneyFailure;
import '../../setup/domain/money.dart';
import '../../setup/presentation/amount_field.dart';
import '../../setup/presentation/figure_head.dart';
import '../../setup/domain/setup_draft.dart' show maxNameLength;

/// A spending Budget with its limit (FR-ENV-02, ADR-0039), new or, with [edit],
/// one there is: the same sheet (ADR-0072). Money goes into a new one later,
/// through Alokasikan, which the message offers.
class BudgetFormScreen extends ConsumerStatefulWidget {
  const BudgetFormScreen({super.key, this.edit, this.onArchive});

  final Envelope? edit;

  /// At the foot of an edit.
  final VoidCallback? onArchive;

  @override
  ConsumerState<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends ConsumerState<BudgetFormScreen> {
  late final _name = TextEditingController(text: widget.edit?.name);
  TextEditingController? _amount;
  TextEditingController get _limit => _amount!;
  late final _kindWas = widget.edit?.kind ?? 'NEEDS';
  late final _periodWas = widget.edit?.period ?? 'MONTHLY';
  late var _kind = _kindWas;
  late var _period = _periodWas;
  late var _icon = widget.edit?.icon;

  /// Id of the category its spending takes unless told otherwise (BR-10).
  late var _category = widget.edit?.defaultCategoryId;

  /// The categories are open in the sheet.
  var _picking = false;
  String? _error;
  var _sending = false;

  /// A request that got no answer, so the server may have made the Budget.
  Object? _unsure;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final limit = widget.edit?.limitMinor ?? 0;
    _amount ??= TextEditingController(
      text: limit <= 0
          ? ''
          : amountText(
              limit,
              ref.read(moneyViewProvider).currency,
              AppLocalizations.of(context).localeName,
            ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _amount?.dispose();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/budgets');

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final name = _name.text.trim();
    final edit = widget.edit;
    final limit = parseMoney(_limit.text, ref.read(moneyViewProvider).currency);
    // One without a limit may stay so.
    final none = edit != null && edit.limitMinor <= 0 && limit == 0;
    final invalid = name.isEmpty || name.runes.length > maxNameLength
        ? l10n.budgetFormErrorName
        : !none && (limit == null || limit <= 0 || limit > maxAmountMinor)
        ? l10n.budgetFormErrorLimit
        : null;
    if (invalid != null) {
      setState(() => _error = invalid);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    if (edit != null) return _change(edit, name, none ? null : limit);
    final request = (name, _kind, _period, limit, _icon, _category);
    void done() {
      if (mounted) _close();
      showMessage(
        messenger,
        l10n.budgetCreated(name),
        icon: budgetIcons[budgetIconKey(_icon, name)],
        actions: [
          (
            id: SemanticsIds.messageNextButton,
            label: l10n.budgetFill,
            onTap: () => router.push('/allocate'),
          ),
        ],
      );
    }

    try {
      await container
          .read(moneyRepositoryProvider)
          .createBudget(
            name: name,
            kind: _kind,
            period: _period,
            limitMinor: limit,
            icon: _icon,
            categoryId: _category,
          );
      done();
    } catch (e) {
      final code = problemCode(e);
      // The call has no Idempotency-Key: a name taken after an unanswered
      // try of this same request is the Budget it asked for.
      if (code == 'NAME_TAKEN' && request == _unsure) return done();
      if (e is DioException && e.response == null) _unsure = request;
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = switch (code) {
          'NAME_TAKEN' => l10n.budgetNameTaken,
          'LIMIT_REACHED' => l10n.budgetFormErrorFull,
          _ => rateLimitMessage(l10n, e) ?? l10n.errorGeneric,
        };
      });
    } finally {
      // Also after a failure, which may have committed.
      container.invalidate(serverMoneyProvider);
    }
  }

  /// Sends only what was changed, in one go.
  Future<void> _change(Envelope e, String name, int? limit) async {
    final l10n = AppLocalizations.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final moved = (
      name: name == e.name ? null : name,
      icon: _icon == e.icon ? null : _icon,
      category: _category == e.defaultCategoryId ? null : _category,
      kind: _kind == _kindWas ? null : _kind,
      limit: limit == e.limitMinor ? null : limit,
      // Without a limit there is no period to count it in; the first limit of
      // a Budget makes it monthly by itself.
      period: limit == null || _period == _periodWas ? null : _period,
    );
    if (moved ==
        (
          name: null,
          icon: null,
          category: null,
          kind: null,
          limit: null,
          period: null,
        )) {
      return _close();
    }
    try {
      await container
          .read(moneyRepositoryProvider)
          .updateBudget(
            e.key,
            name: moved.name,
            icon: moved.icon,
            categoryId: moved.category,
            kind: moved.kind,
            limitMinor: moved.limit,
            period: moved.period,
          );
      if (mounted) _close();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = moneyFailure(l10n, error);
      });
    } finally {
      container.invalidate(serverMoneyProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    void edited() => setState(() => _error = null);

    final editing = widget.edit != null;
    // Unknown while the catalog did not load: then there is nothing to pick.
    final user = ref.watch(serverUserProvider);
    final all = [
      if (user != null)
        for (final c
            in ref.watch(categoriesProvider(user)).value ??
                const <JournalCategory>[])
          if (!c.income) c,
    ];
    final picked = all.where((c) => c.id == _category).firstOrNull;
    // The name and icon the category gives go along until others are chosen.
    void categorise(String code) => setState(() {
      final before = picked?.code;
      final named = _name.text.trim();
      if (named.isEmpty ||
          before != null && named == categoryName(l10n, before)) {
        _name.text = categoryName(l10n, code);
      }
      if (_icon == null || before != null && _icon == categoryIcon(before)) {
        _icon = categoryIcon(code);
      }
      _category = all.firstWhere((c) => c.code == code).id;
      _picking = false;
      _error = null;
    });
    Widget label(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Text(
        text,
        style: theme.textTheme.bodySmall!.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );

    return SimpulPage(
      title: editing ? l10n.budgetsEdit : l10n.budgetsNew,
      backId: SemanticsIds.budgetFormBackButton,
      onBack: _close,
      trailing: ConfirmButton(
        id: SemanticsIds.budgetFormSaveButton,
        label: _sending ? l10n.reviewSaving : l10n.budgetFormSave,
        busy: _sending,
        onPressed: _sending ? null : _save,
      ),
      actions: [
        if (widget.onArchive case final archive?)
          Semantics(
            identifier: SemanticsIds.budgetFormArchiveButton,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              onPressed: _sending
                  ? null
                  : () {
                      _close();
                      archive();
                    },
              child: Text(l10n.budgetArchive),
            ),
          ),
      ],
      children: [
        FigureHead(
          currency: ref.watch(moneyViewProvider.select((v) => v.currency)),
          amount: _limit,
          amountId: SemanticsIds.budgetFormLimitInput,
          amountLabel: l10n.budgetLimit,
          onAmount: (_) => edited(),
          name: _name,
          nameId: SemanticsIds.budgetFormNameInput,
          nameHint: l10n.budgetName,
          maxName: maxNameLength,
          onName: (_) => edited(),
          error: _error,
          errorId: SemanticsIds.budgetFormErrorText,
          autofocus: !editing,
        ),
        ChoiceRow<String>(
          idPrefix: SemanticsIds.budgetFormPeriodItem,
          selected: _period,
          onSelected: (period) => setState(() {
            _period = period;
            _error = null;
          }),
          options: [
            ('DAILY', 'DAILY', l10n.freqDaily),
            ('WEEKLY', 'WEEKLY', l10n.freqWeekly),
            ('MONTHLY', 'MONTHLY', l10n.freqMonthly),
          ],
        ),
        if (all.isNotEmpty) ...[
          const SizedBox(height: 8),
          RowCard(
            children: [
              NavRow(
                id: SemanticsIds.budgetFormCategoryButton,
                label: l10n.cardsCategory,
                value: picked == null
                    ? l10n.billsNoChoice
                    : categoryName(l10n, picked.code),
                onTap: () {
                  FocusScope.of(context).unfocus();
                  setState(() => _picking = !_picking);
                },
              ),
            ],
          ),
          SmoothSize(
            child: _picking
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: CategoryGrid(
                      idPrefix: SemanticsIds.budgetFormCategoryItem,
                      selected: picked == null ? null : wholeOf(picked.code),
                      onSelected: categorise,
                      codes: [
                        for (final c in all)
                          if (!isPart(c.code)) c.code,
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          SmoothSize(
            child: CategoryParts(
              idPrefix: SemanticsIds.budgetFormCategoryItem,
              selected: picked?.code,
              codes: [
                if (picked != null)
                  for (final c in all)
                    if (isPart(c.code) &&
                        wholeOf(c.code) == wholeOf(picked.code))
                      c.code,
              ],
              onSelected: categorise,
            ),
          ),
        ],
        label(l10n.budgetKindTitle),
        ChoiceRow<String>(
          idPrefix: SemanticsIds.budgetFormKindItem,
          selected: _kind,
          onSelected: (kind) => setState(() => _kind = kind),
          options: [
            ('NEEDS', 'NEEDS', l10n.reportRatioNeeds),
            ('WANTS', 'WANTS', l10n.reportRatioWants),
            // A goal starts on Goals; a Budget can still become savings.
            if (editing) ('SAVINGS', 'SAVINGS', l10n.reportRatioSavings),
          ],
        ),
        const SizedBox(height: 8),
        BudgetIconPicker(
          idPrefix: SemanticsIds.budgetFormIconItem,
          selected: budgetIconKey(_icon, _name.text.trim()),
          onSelected: (icon) => setState(() => _icon = icon),
        ),
      ],
    );
  }
}
