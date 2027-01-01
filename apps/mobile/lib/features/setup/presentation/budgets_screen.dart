import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/budget_icons.dart';
import '../../../core/design/choice_row.dart';
import '../../../core/design/fit_line.dart';
import '../../../core/design/motion.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../record/presentation/categories.dart';
import '../domain/money.dart';
import '../domain/setup_draft.dart';
import '../domain/setup_path.dart';
import 'amount_field.dart';
import 'figure_head.dart';
import 'list_steps.dart' show DayOfMonth;
import 'setup_controller.dart';
import 'setup_step.dart';
import 'wallet_sheets.dart';
import 'wallets_screen.dart';

typedef _Preset = ({
  String key,

  /// Code of the category (ADR-0073).
  String category,
  String name,
  int? dueDay,
  bool wants,
});

/// The four first ones keep the names they had; the rest are named after
/// their category.
List<_Preset> _presets(AppLocalizations l10n) => [
  for (final (key, category, name, dueDay, wants) in [
    ('food', 'food_drinks', l10n.budgetFood, null, false),
    ('transport', 'transport', l10n.budgetTransport, null, false),
    ('internet', 'internet', l10n.budgetInternet, 5, false),
    ('fun', 'entertainment', l10n.budgetFun, null, true),
    ('groceries', 'groceries', null, null, false),
    ('bills', 'bills_utilities', null, 5, false),
    ('housing', 'housing', null, 1, false),
    ('health', 'health', null, null, false),
    ('shopping', 'shopping', null, null, true),
    ('education', 'education', null, null, false),
    ('travel', 'travel', null, null, true),
    ('subscriptions', 'subscriptions', null, 1, true),
    ('kids', 'kids', null, null, false),
    ('family', 'family_gifts', null, null, false),
    ('social', 'social_life', null, null, true),
    ('care', 'personal_care', null, null, true),
    ('tech', 'technology', null, null, true),
    ('installments', 'installments', null, 1, false),
  ])
    (
      key: key,
      category: category,
      name: name ?? categoryName(l10n, category),
      dueDay: dueDay,
      wants: wants,
    ),
];

/// O05: what the money in each Pocket or Wallet is for (FR-ONB-07).
class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});

  static const path = '/setup/budgets';

  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  String? _leafId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final draft = ref.watch(setupControllerProvider);
    final leaves = draft.budgetLeaves;
    final leaf =
        leaves.where((l) => l.id == _leafId).firstOrNull ?? leaves.firstOrNull;
    // Bills have a step of their own when they were picked.
    final presets = [
      for (final p in _presets(l10n))
        if (p.dueDay == null ||
            !draft.picks.contains(SetupPick.bills) ||
            draft.activeBudgets.any((b) => b.name == p.name))
          p,
    ];
    final mine = [
      for (final b in draft.activeBudgets)
        if (b.leafId == leaf?.id) b,
    ];
    final next = Semantics(
      identifier: SemanticsIds.setupNextButton,
      child: FilledButton(
        onPressed: draft.budgetsFit
            ? () => context.go(stepAfter(BudgetsScreen.path, draft.picks))
            : null,
        child: Text(draft.activeBudgets.isEmpty ? l10n.setupSkip : l10n.next),
      ),
    );

    Widget page({
      required List<Widget> children,
      required List<Widget> actions,
    }) => SetupStep(
      step: stepCount(BudgetsScreen.path, draft.picks),
      title: l10n.budgetsTitle,
      backId: SemanticsIds.setupBackButton,
      onBack: () => context.go(stepBefore(BudgetsScreen.path, draft.picks)),
      actions: actions,
      children: children,
    );

    if (leaf == null) {
      return page(children: [Text(l10n.budgetsNone)], actions: [next]);
    }

    String money(int minor) =>
        exactMoney(minor, leaf.wallet.currency, l10n.localeName);

    Widget card(
      String id,
      String icon,
      String name, {
      _Preset? preset,
      SetupBudget? budget,
    }) => _BudgetCard(
      id: id,
      icon: budgetIcons[icon]!,
      color: categoryColor(context, budget?.category ?? preset?.category ?? ''),
      name: name,
      day: switch (budget?.dueDay) {
        final day? => l10n.budgetBillDay(day),
        null => null,
      },
      amount: budget == null ? null : money(budget.amountMinor),
      onTap: () => showSetupSheet<void>(
        context,
        _BudgetSheet(leaf: leaf, preset: preset, budget: budget),
      ),
    );

    final cards = [
      for (final p in presets)
        () {
          final budget = mine.where((b) => b.name == p.name).firstOrNull;
          return card(
            '${SemanticsIds.setupBudgetPresetItem}.${p.key}',
            budget?.icon ?? categoryIcon(p.category),
            p.name,
            preset: p,
            budget: budget,
          );
        }(),
      for (final b in mine)
        if (!presets.any((p) => p.name == b.name))
          card(
            '${SemanticsIds.setupBudgetCustomItem}.${b.id}',
            budgetIconKey(b.icon, b.name),
            b.name,
            budget: b,
          ),
    ];

    return page(
      actions: [
        Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.freeFundsIn(draft.labelOf(leaf)),
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Semantics(
                        identifier: SemanticsIds.setupFreeFundsText,
                        liveRegion: true,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            money(draft.freeFunds(leaf.id)),
                            style: theme.textTheme.titleLarge!.copyWith(
                              color: draft.freeFunds(leaf.id) < 0
                                  ? colors.error
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  next,
                ],
              ),
            ),
          ),
        ),
      ],
      children: [
        // With one place the money can be in there is nothing to choose.
        if (leaves.length > 1) ...[
          ChoiceRow(
            idPrefix: SemanticsIds.setupBudgetLeafItem,
            options: [for (final l in leaves) (l.id, l.id, draft.labelOf(l))],
            selected: leaf.id,
            onSelected: (id) => setState(() => _leafId = id),
          ),
          const SizedBox(height: 12),
        ],
        LayoutBuilder(
          builder: (context, box) {
            final wide = MediaQuery.textScalerOf(context).scale(100);
            final across = (box.maxWidth ~/ wide).clamp(1, 3);
            return Column(
              spacing: 10,
              children: [
                for (var i = 0; i < cards.length; i += across)
                  // As high as its neighbour, whose name may take two lines.
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 10,
                      children: [
                        for (var j = i; j < i + across; j++)
                          Expanded(
                            child: j < cards.length
                                ? cards[j]
                                : const SizedBox.shrink(),
                          ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        DashedButton(
          id: SemanticsIds.setupBudgetAddButton,
          label: l10n.budgetOther,
          height: 52,
          onPressed: () =>
              showSetupSheet<void>(context, _BudgetSheet(leaf: leaf)),
        ),
      ],
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({
    required this.id,
    required this.icon,
    required this.color,
    required this.name,
    required this.day,
    required this.amount,
    required this.onTap,
  });

  final String id;
  final IconData icon;
  final Color color;
  final String name;

  /// When it is paid, for a bill that exists.
  final String? day;

  /// Set once the budget exists.
  final String? amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selected = amount != null;
    final ink = selected ? colors.surface : colors.onSurface;
    final radius = BorderRadius.circular(18);
    return MergeSemantics(
      child: Semantics(
        identifier: id,
        button: true,
        selected: selected,
        child: PressScale(
          child: Material(
            color: selected ? colors.onSurface : colors.surface,
            borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 112),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: selected
                              ? colors.surface.withValues(alpha: 0.16)
                              : color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          icon,
                          size: 22,
                          color: selected ? ink : color,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelMedium!.copyWith(
                          color: ink,
                        ),
                      ),
                      if (amount case final amount?)
                        FitLine(
                          style: theme.textTheme.labelLarge!,
                          child: Text(
                            amount,
                            style: theme.textTheme.labelLarge!.copyWith(
                              color: ink,
                            ),
                          ),
                        ),
                      if (day case final day?)
                        Text(
                          day,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall!.copyWith(
                            color: ink.withValues(alpha: 0.75),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Amount of one budget; a bill also has a day, a custom budget a name.
class _BudgetSheet extends ConsumerStatefulWidget {
  const _BudgetSheet({required this.leaf, this.preset, this.budget});

  final SetupLeaf leaf;

  /// Null for a custom budget.
  final _Preset? preset;
  final SetupBudget? budget;

  @override
  ConsumerState<_BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends ConsumerState<_BudgetSheet> {
  late final _name = TextEditingController(text: widget.budget?.name);
  late var _day = widget.budget?.dueDay ?? widget.preset?.dueDay ?? 1;
  TextEditingController? _amount;
  late var _category = widget.budget?.category ?? widget.preset?.category;
  late var _icon =
      widget.budget?.icon ??
      (_category == null ? null : categoryIcon(_category!));
  String? _nameError;
  String? _amountError;

  String get _currency => widget.leaf.wallet.currency;
  bool get _bill =>
      widget.budget?.dueDay != null || widget.preset?.dueDay != null;

  /// A preset keeps its name unless a part of it was picked, which then is
  /// what the Budget is called.
  String _nameOf(AppLocalizations l10n) {
    final code = _category;
    if (widget.preset case final p?) {
      return code != null && isPart(code) ? categoryName(l10n, code) : p.name;
    }
    return _name.text.trim();
  }

  void _narrow(String code) {
    final l10n = AppLocalizations.of(context);
    setState(() {
      // A name the category gave goes along; one that was typed stays.
      if (_category case final old?
          when _name.text == categoryName(l10n, old)) {
        _name.text = categoryName(l10n, code);
      }
      _category = code;
      _icon = categoryIcon(code);
      _nameError = null;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final old = widget.budget;
    _amount ??= TextEditingController(
      text: old == null
          ? ''
          : amountText(
              old.amountMinor,
              _currency,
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

  void _save() {
    final l10n = AppLocalizations.of(context);
    final draft = ref.read(setupControllerProvider);
    final controller = ref.read(setupControllerProvider.notifier);
    final leaf = widget.leaf;
    final old = widget.budget;
    final name = _nameOf(l10n);
    final own = name == widget.preset?.name;
    final amount = parseMoney(_amount!.text, _currency);
    final day = _bill ? _day : null;
    String money(int minor) => exactMoney(minor, _currency, l10n.localeName);
    // Preset names are taken: the cards tell budgets apart by name. So is
    // Free Funds: the server's system Budget is called Dana Bebas.
    final taken =
        !own &&
        [
          for (final p in _presets(l10n))
            if (old?.name != p.name) p.name,
          l10n.freeFunds,
          freeFundsServerName,
          for (final b in draft.budgets)
            if (b.leafId == leaf.id && b.id != old?.id) b.name,
          for (final g in draft.goals) g.name,
        ].any((n) => n.toLowerCase() == name.toLowerCase());
    setState(() {
      _nameError = name.isEmpty
          ? l10n.fieldRequired
          : taken
          ? l10n.budgetNameTaken
          : null;
      _amountError = amount == null
          ? l10n.walletBalanceMax(money(maxAmountMinor))
          : amount == 0
          ? l10n.fieldRequired
          : draft.canBudget(leaf.id, amount, excluding: old?.id)
          ? null
          : l10n.budgetOverFree(
              money(draft.freeFunds(leaf.id) + (old?.amountMinor ?? 0)),
            );
    });
    if (_nameError != null || _amountError != null) return;
    final budget = SetupBudget(
      id: old?.id ?? controller.newId(),
      leafId: leaf.id,
      name: name,
      kind: _bill ? BudgetKind.bill : BudgetKind.limit,
      amountMinor: amount!,
      dueDay: day,
      wants: widget.preset?.wants ?? old?.wants ?? false,
      icon: _icon,
      category: _category,
    );
    controller.apply((d) => d.saveBudget(budget));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final old = widget.budget;
    final draft = ref.watch(setupControllerProvider);
    return SetupSheet(
      title: widget.preset != null
          ? _nameOf(l10n)
          : old?.name ?? l10n.budgetOther,
      leading: SheetButton(
        id: SemanticsIds.setupSheetCloseButton,
        icon: Icons.close,
        tooltip: l10n.close,
        onPressed: () => Navigator.pop(context),
      ),
      saveId: SemanticsIds.setupBudgetSaveButton,
      onSave: _save,
      children: [
        FigureHead(
          currency: _currency,
          amount: _amount!,
          amountId: SemanticsIds.setupBudgetAmountInput,
          amountLabel: l10n.budgetAmount,
          onAmount: (_) => setState(() => _amountError = null),
          name: widget.preset == null ? _name : null,
          nameId: SemanticsIds.setupBudgetNameInput,
          nameHint: l10n.budgetName,
          nameFixed: draft.labelOf(widget.leaf),
          maxName: maxNameLength,
          onName: (_) => setState(() => _nameError = null),
          error: _nameError ?? _amountError,
          autofocus: old == null,
        ),
        if (_bill)
          DayOfMonth(
            idPrefix: SemanticsIds.setupItemDayItem,
            label: l10n.setupBillDayPick,
            selected: _day,
            onSelected: (day) => setState(() => _day = day),
          ),
        if (_category case final code?
            when partsOfCategory(code).isNotEmpty) ...[
          Text(
            l10n.categoryNarrow,
            style: theme.textTheme.bodySmall!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          CategoryParts(
            idPrefix: SemanticsIds.setupBudgetPartItem,
            selected: code,
            codes: partsOfCategory(code),
            onSelected: _narrow,
          ),
          const SizedBox(height: 12),
        ],
        BudgetIconPicker(
          idPrefix: SemanticsIds.setupBudgetIconItem,
          selected: budgetIconKey(_icon, _name.text.trim()),
          onSelected: (icon) => setState(() => _icon = icon),
        ),
        if (old != null)
          Semantics(
            identifier: SemanticsIds.setupBudgetRemoveButton,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              onPressed: () {
                ref
                    .read(setupControllerProvider.notifier)
                    .apply((d) => d.removeBudget(old.id));
                Navigator.pop(context);
              },
              child: Text(l10n.budgetRemove),
            ),
          ),
      ],
    );
  }
}
