import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/budget_icons.dart';
import '../../../core/design/choice_row.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/money.dart';
import '../domain/setup_draft.dart';
import '../domain/setup_path.dart';
import 'amount_field.dart';
import 'setup_controller.dart';
import 'setup_step.dart';
import 'wallet_sheets.dart';
import 'wallets_screen.dart';

typedef _Preset = ({
  String key,
  String icon,
  String name,
  String detail,
  BudgetKind kind,
  int? dueDay,
  bool wants,
});

List<_Preset> _presets(AppLocalizations l10n) => [
  (
    key: 'food',
    icon: 'restaurant',
    name: l10n.budgetFood,
    detail: l10n.budgetUntilPayday,
    kind: BudgetKind.limit,
    dueDay: null,
    wants: false,
  ),
  (
    key: 'transport',
    icon: 'directions_car',
    name: l10n.budgetTransport,
    detail: l10n.budgetUntilPayday,
    kind: BudgetKind.limit,
    dueDay: null,
    wants: false,
  ),
  (
    key: 'internet',
    icon: 'wifi',
    name: l10n.budgetInternet,
    detail: l10n.budgetBillDay(5),
    kind: BudgetKind.bill,
    dueDay: 5,
    wants: false,
  ),
  (
    key: 'fun',
    icon: 'smart_display',
    name: l10n.budgetFun,
    detail: l10n.budgetMonthly,
    kind: BudgetKind.limit,
    dueDay: null,
    wants: true,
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
        if (p.kind != BudgetKind.bill ||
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
      String name,
      String detail,
      int? amount, {
      _Preset? preset,
      SetupBudget? budget,
    }) => _BudgetCard(
      id: id,
      icon: budgetIcons[icon]!,
      name: name,
      detail: detail,
      amount: amount == null ? null : money(amount),
      onTap: () => showSetupSheet<void>(
        context,
        _BudgetSheet(leaf: leaf, preset: preset, budget: budget),
      ),
    );

    final cards = [
      for (final p in presets)
        () {
          final budget = mine.where((b) => b.name == p.name).firstOrNull;
          final day = budget?.dueDay;
          return card(
            '${SemanticsIds.setupBudgetPresetItem}.${p.key}',
            budget?.icon ?? p.icon,
            p.name,
            day == null ? p.detail : l10n.budgetBillDay(day),
            budget?.amountMinor,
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
            l10n.budgetUntilPayday,
            b.amountMinor,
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
            final single =
                box.maxWidth < MediaQuery.textScalerOf(context).scale(280);
            return Wrap(
              spacing: 10,
              runSpacing: 16,
              children: [
                for (final c in cards)
                  SizedBox(
                    width: single ? box.maxWidth : (box.maxWidth - 10) / 2,
                    child: c,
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
    required this.name,
    required this.detail,
    required this.amount,
    required this.onTap,
  });

  final String id;
  final IconData icon;
  final String name;
  final String detail;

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
        child: Material(
          color: selected ? colors.onSurface : colors.surface,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: selected
                              ? colors.surface.withValues(alpha: 0.16)
                              : colors.secondaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, size: 20, color: ink),
                      ),
                      Icon(
                        selected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: selected ? colors.surface : colors.outline,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    name,
                    style: theme.textTheme.titleMedium!.copyWith(color: ink),
                  ),
                  Text(
                    detail,
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: selected
                          ? colors.surface.withValues(alpha: 0.75)
                          : colors.onSurfaceVariant,
                    ),
                  ),
                  if (amount != null)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        amount!,
                        style: theme.textTheme.titleMedium!.copyWith(
                          color: ink,
                        ),
                      ),
                    ),
                ],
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
  late final _day = TextEditingController(
    text: '${widget.budget?.dueDay ?? widget.preset?.dueDay ?? ''}',
  );
  TextEditingController? _amount;
  late var _icon = widget.budget?.icon ?? widget.preset?.icon;
  String? _nameError;
  String? _amountError;
  String? _dayError;

  String get _currency => widget.leaf.wallet.currency;
  bool get _bill => widget.preset?.kind == BudgetKind.bill;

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
    _day.dispose();
    _amount?.dispose();
    super.dispose();
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final draft = ref.read(setupControllerProvider);
    final controller = ref.read(setupControllerProvider.notifier);
    final leaf = widget.leaf;
    final old = widget.budget;
    final name = widget.preset?.name ?? _name.text.trim();
    final amount = parseMoney(_amount!.text, _currency);
    final day = _bill ? int.tryParse(_day.text) : null;
    String money(int minor) => exactMoney(minor, _currency, l10n.localeName);
    // Preset names are taken: the cards tell budgets apart by name. So is
    // Free Funds: the server's system Budget is called Dana Bebas.
    final taken =
        widget.preset == null &&
        [
          for (final p in _presets(l10n)) p.name,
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
      _dayError = _bill && (day == null || day < 1 || day > 31)
          ? l10n.budgetDayInvalid
          : null;
    });
    if (_nameError != null || _amountError != null || _dayError != null) return;
    final budget = SetupBudget(
      id: old?.id ?? controller.newId(),
      leafId: leaf.id,
      name: name,
      kind: widget.preset?.kind ?? BudgetKind.limit,
      amountMinor: amount!,
      dueDay: day,
      wants: widget.preset?.wants ?? old?.wants ?? false,
      icon: _icon,
    );
    controller.apply((d) => d.saveBudget(budget));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final old = widget.budget;
    return SetupSheet(
      title: widget.preset?.name ?? old?.name ?? l10n.budgetOther,
      leading: SheetButton(
        id: SemanticsIds.setupSheetCloseButton,
        icon: Icons.close,
        tooltip: l10n.close,
        onPressed: () => Navigator.pop(context),
      ),
      children: [
        if (widget.preset == null)
          SetupInput(
            id: SemanticsIds.setupBudgetNameInput,
            label: l10n.budgetName,
            field: TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [
                LengthLimitingTextInputFormatter(maxNameLength),
              ],
              onChanged: (_) => setState(() => _nameError = null),
              decoration: InputDecoration(
                errorText: _nameError,
                errorMaxLines: 3,
              ),
            ),
          ),
        SetupInput(
          id: SemanticsIds.setupBudgetAmountInput,
          label: l10n.budgetAmount,
          field: AmountField(
            controller: _amount!,
            currency: _currency,
            error: _amountError,
            style: theme.textTheme.headlineSmall,
            onChanged: (_) => setState(() => _amountError = null),
          ),
        ),
        if (_bill)
          SetupInput(
            id: SemanticsIds.setupBudgetDayInput,
            label: l10n.budgetDay,
            field: TextField(
              controller: _day,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
              onChanged: (_) => setState(() => _dayError = null),
              decoration: InputDecoration(
                errorText: _dayError,
                errorMaxLines: 3,
              ),
            ),
          ),
        BudgetIconPicker(
          idPrefix: SemanticsIds.setupBudgetIconItem,
          selected: budgetIconKey(_icon, _name.text.trim()),
          onSelected: (icon) => setState(() => _icon = icon),
        ),
        Semantics(
          identifier: SemanticsIds.setupBudgetSaveButton,
          child: FilledButton(onPressed: _save, child: Text(l10n.save)),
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
