import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/budget_icons.dart';
import '../../../core/design/choice_row.dart';
import '../../../core/design/ring_icon.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../bills/presentation/bill_mark.dart';
import '../../cards/domain/member_card.dart' show CodeFormat;
import '../../cards/presentation/card_form_screen.dart';
import '../../cards/presentation/member_cards.dart' show cardCategoryLabel;
import '../../wealth/domain/asset.dart';
import '../../wealth/domain/decimal.dart';
import '../../wealth/presentation/asset_form_screen.dart';
import '../../wealth/presentation/wealth_widgets.dart' show assetClassLabel;
import '../domain/money.dart';
import '../domain/setup_draft.dart';
import '../domain/setup_path.dart';
import 'amount_field.dart';
import 'setup_controller.dart';
import 'setup_step.dart';
import 'wallet_sheets.dart';
import 'wallets_screen.dart' show DashedButton;

typedef _Item = ({
  String id,
  Widget leading,
  String title,
  String? detail,
  String? amount,

  /// Opens it to change; null when it can only be taken off.
  VoidCallback? onTap,
  VoidCallback onRemove,
});

/// A step that fills a list: suggestions while it is empty, then what was
/// added. Leaving it empty skips it (ADR-0069).
class _ListStep extends ConsumerWidget {
  const _ListStep({
    required this.path,
    required this.title,
    required this.hint,
    required this.addLabel,
    required this.onAdd,
    required this.items,
    this.ideas = const [],
  });

  final String path;
  final String title;
  final String hint;
  final String addLabel;
  final VoidCallback onAdd;
  final List<_Item> items;

  /// One tap away from the form with its name in it.
  final List<({String id, Widget leading, String name, VoidCallback onTap})>
  ideas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final picks = ref.watch(setupControllerProvider.select((d) => d.picks));
    void next() => context.go(stepAfter(path, picks));
    return SetupStep(
      step: stepCount(path, picks),
      title: title,
      subtitle: items.isEmpty ? hint : null,
      backId: SemanticsIds.setupBackButton,
      onBack: () => context.go(stepBefore(path, picks)),
      actions: [
        if (items.isEmpty) ...[
          Semantics(
            identifier: SemanticsIds.setupItemAddButton,
            child: FilledButton(onPressed: onAdd, child: Text(addLabel)),
          ),
          SetupSkip(onPressed: next),
        ] else
          Semantics(
            identifier: SemanticsIds.setupNextButton,
            child: FilledButton(onPressed: next, child: Text(l10n.next)),
          ),
      ],
      children: [
        if (items.isEmpty)
          for (final idea in ideas)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SimpulCard(
                child: MergeSemantics(
                  child: Semantics(
                    identifier: '${SemanticsIds.setupIdeaItem}.${idea.id}',
                    button: true,
                    child: InkWell(
                      onTap: idea.onTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          spacing: 14,
                          children: [
                            idea.leading,
                            Expanded(
                              child: Text(
                                idea.name,
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            Icon(
                              Icons.add,
                              size: 20,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            )
        else ...[
          RowCard(children: [for (final i in items) _ItemRow(i)]),
          const SizedBox(height: 16),
          DashedButton(
            id: SemanticsIds.setupItemAddButton,
            label: addLabel,
            height: 52,
            onPressed: onAdd,
          ),
        ],
      ],
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow(this.item);

  final _Item item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Row(
      children: [
        Expanded(
          child: MergeSemantics(
            child: Semantics(
              identifier: '${SemanticsIds.setupItem}.${item.id}',
              button: item.onTap != null,
              child: InkWell(
                onTap: item.onTap,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 0, 12),
                  child: Row(
                    spacing: 12,
                    children: [
                      item.leading,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: theme.textTheme.titleMedium,
                            ),
                            if (item.detail != null)
                              Text(item.detail!, style: muted),
                            if (item.amount != null)
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  item.amount!,
                                  style: theme.textTheme.labelLarge,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Semantics(
          identifier: '${SemanticsIds.setupItemRemoveButton}.${item.id}',
          child: IconButton(
            icon: const Icon(Icons.close, size: 20),
            tooltip: l10n.setupItemRemove(item.title),
            onPressed: item.onRemove,
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

/// What to save up for.
class GoalsStep extends ConsumerWidget {
  const GoalsStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(setupControllerProvider);
    final apply = ref.read(setupControllerProvider.notifier).apply;
    void open({SetupGoal? goal, String? name, String? icon}) =>
        showSetupSheet<void>(
          context,
          _GoalSheet(goal: goal, name: name, icon: icon),
        );
    Widget mark(String icon) => RingIcon(budgetIcons[icon]!);
    return _ListStep(
      path: '/setup/goals',
      title: l10n.setupGoalsTitle,
      hint: l10n.setupGoalsHint,
      addLabel: l10n.setupGoalsAdd,
      onAdd: open,
      ideas: [
        for (final (id, icon, name) in [
          ('emergency', 'favorite', l10n.setupGoalEmergency),
          ('holiday', 'flight', l10n.setupGoalHoliday),
          ('gadget', 'smartphone', l10n.setupGoalGadget),
        ])
          (
            id: id,
            leading: mark(icon),
            name: name,
            onTap: () => open(name: name, icon: icon),
          ),
      ],
      items: [
        for (final g in draft.goals)
          (
            id: g.id,
            leading: mark(budgetIconKey(g.icon, g.name)),
            title: g.name,
            detail: null,
            amount: exactMoney(g.targetMinor, draft.currency, l10n.localeName),
            onTap: () => open(goal: g),
            onRemove: () => apply(
              (d) => d.copyWith(goals: [...d.goals.where((x) => x.id != g.id)]),
            ),
          ),
      ],
    );
  }
}

/// What is paid every month.
class BillsStep extends ConsumerWidget {
  const BillsStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final color = Theme.of(context).colorScheme.primary;
    final draft = ref.watch(setupControllerProvider);
    final apply = ref.read(setupControllerProvider.notifier).apply;
    void open({SetupBill? bill, String? name}) =>
        showSetupSheet<void>(context, _BillSheet(bill: bill, name: name));
    return _ListStep(
      path: '/setup/bills',
      title: l10n.setupBillsTitle,
      hint: l10n.setupBillsHint,
      addLabel: l10n.setupBillsAdd,
      onAdd: open,
      ideas: [
        for (final (id, name) in [
          ('internet', l10n.budgetInternet),
          ('power', l10n.setupBillPower),
          ('rent', l10n.setupBillRent),
          ('phone', l10n.setupBillPhone),
        ])
          (
            id: id,
            leading: BillMark(name: name, color: color),
            name: name,
            onTap: () => open(name: name),
          ),
      ],
      items: [
        for (final b in draft.bills)
          () {
            final leaf = draft.leafOf(b);
            return (
              id: b.id,
              leading: BillMark(name: b.name, color: color),
              title: b.name,
              detail: [
                l10n.setupBillDay(b.dueDay),
                if (leaf != null) draft.labelOf(leaf),
              ].join(' · '),
              amount: exactMoney(
                b.amountMinor,
                leaf?.wallet.currency ?? draft.currency,
                l10n.localeName,
              ),
              onTap: () => open(bill: b),
              onRemove: () => apply(
                (d) =>
                    d.copyWith(bills: [...d.bills.where((x) => x.id != b.id)]),
              ),
            );
          }(),
      ],
    );
  }
}

/// What an asset of the draft is worth now.
String assetWorth(AssetInput a, String locale) => exactMoney(
  valueMinor(a.quantity ?? '1', a.currentPrice, exponentOf(a.currency)),
  a.currency,
  locale,
);

/// What is held outside the Wallets, with the form of the app.
class AssetsStep extends ConsumerWidget {
  const AssetsStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(setupControllerProvider);
    final controller = ref.read(setupControllerProvider.notifier);
    return _ListStep(
      path: '/setup/assets',
      title: l10n.setupAssetsTitle,
      hint: l10n.setupAssetsHint,
      addLabel: l10n.setupAssetsAdd,
      onAdd: () => showSimpulSheet<void>(
        context,
        (_) => AssetFormScreen(
          onInput: (input) => controller.apply(
            (d) => d.copyWith(
              assets: [...d.assets, (id: controller.newId(), input: input)],
            ),
          ),
        ),
      ),
      items: [
        for (final a in draft.assets)
          (
            id: a.id,
            leading: const RingIcon(Icons.show_chart),
            title: a.input.name,
            detail: assetClassLabel(l10n, a.input.klass),
            amount: assetWorth(a.input, l10n.localeName),
            onTap: null,
            onRemove: () => controller.apply(
              (d) =>
                  d.copyWith(assets: [...d.assets.where((x) => x.id != a.id)]),
            ),
          ),
      ],
    );
  }
}

/// The cards for the till, with the form of the app.
class CardsStep extends ConsumerWidget {
  const CardsStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(setupControllerProvider);
    final controller = ref.read(setupControllerProvider.notifier);
    return _ListStep(
      path: '/setup/cards',
      title: l10n.setupCardsTitle,
      hint: l10n.setupCardsHint,
      addLabel: l10n.setupCardsAdd,
      onAdd: () => showSimpulSheet<void>(
        context,
        (_) => CardFormScreen(
          onInput: (card) => controller.apply(
            (d) => d.copyWith(
              cards: [
                ...d.cards,
                (
                  id: controller.newId(),
                  name: card.name,
                  number: card.number,
                  format: card.format,
                  color: card.color,
                  category: card.category,
                  note: card.note,
                ),
              ],
            ),
          ),
        ),
      ),
      items: [
        for (final c in draft.cards)
          (
            id: c.id,
            leading: Container(
              width: 48,
              height: 30,
              decoration: BoxDecoration(
                color: c.color,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                c.format == CodeFormat.qr ? Icons.qr_code : Icons.view_week,
                size: 16,
                color: Colors.white,
              ),
            ),
            title: c.name,
            detail: cardCategoryLabel(l10n, c.category),
            amount: null,
            onTap: null,
            onRemove: () => controller.apply(
              (d) => d.copyWith(cards: [...d.cards.where((x) => x.id != c.id)]),
            ),
          ),
      ],
    );
  }
}

/// The name field both sheets start with.
Widget _nameField(
  AppLocalizations l10n,
  TextEditingController name,
  String? error,
  VoidCallback onChanged,
) => SetupInput(
  id: SemanticsIds.setupItemNameInput,
  label: l10n.setupItemName,
  field: TextField(
    controller: name,
    textCapitalization: TextCapitalization.sentences,
    inputFormatters: [LengthLimitingTextInputFormatter(maxNameLength)],
    onChanged: (_) => onChanged(),
    decoration: InputDecoration(errorText: error, errorMaxLines: 3),
  ),
);

/// Null when [minor] is an amount that can be saved.
String? _amountError(AppLocalizations l10n, int? minor, String currency) =>
    minor == null
    ? l10n.walletBalanceMax(
        exactMoney(maxAmountMinor, currency, l10n.localeName),
      )
    : minor == 0
    ? l10n.fieldRequired
    : null;

class _GoalSheet extends ConsumerStatefulWidget {
  const _GoalSheet({this.goal, this.name, this.icon});

  final SetupGoal? goal;

  /// Of a suggestion.
  final String? name;
  final String? icon;

  @override
  ConsumerState<_GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends ConsumerState<_GoalSheet> {
  late final _name = TextEditingController(
    text: widget.goal?.name ?? widget.name,
  );
  TextEditingController? _amount;
  late var _icon = widget.goal?.icon ?? widget.icon;
  String? _nameError;
  String? _targetError;

  String get _currency => ref.read(setupControllerProvider).currency;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final old = widget.goal;
    _amount ??= TextEditingController(
      text: old == null
          ? ''
          : amountText(
              old.targetMinor,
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
    final controller = ref.read(setupControllerProvider.notifier);
    final draft = ref.read(setupControllerProvider);
    final name = _name.text.trim();
    final target = parseMoney(_amount!.text, _currency);
    final taken =
        draft.nameTaken(name, excluding: widget.goal?.id) ||
        [
          l10n.freeFunds,
          freeFundsServerName,
        ].any((n) => n.toLowerCase() == name.toLowerCase());
    setState(() {
      _nameError = name.isEmpty
          ? l10n.fieldRequired
          : taken
          ? l10n.budgetNameTaken
          : null;
      _targetError = _amountError(l10n, target, _currency);
    });
    if (_nameError != null || _targetError != null) return;
    final goal = SetupGoal(
      id: widget.goal?.id ?? controller.newId(),
      name: name,
      targetMinor: target!,
      icon: _icon,
    );
    controller.apply((d) => d.saveGoal(goal));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SetupSheet(
      title: l10n.setupGoalsAdd,
      leading: SheetButton(
        id: SemanticsIds.setupSheetCloseButton,
        icon: Icons.close,
        tooltip: l10n.close,
        onPressed: () => Navigator.pop(context),
      ),
      children: [
        _nameField(
          l10n,
          _name,
          _nameError,
          () => setState(() => _nameError = null),
        ),
        SetupInput(
          id: SemanticsIds.setupItemAmountInput,
          label: l10n.setupGoalTarget,
          field: AmountField(
            controller: _amount!,
            currency: _currency,
            error: _targetError,
            style: Theme.of(context).textTheme.headlineSmall,
            onChanged: (_) => setState(() => _targetError = null),
          ),
        ),
        BudgetIconPicker(
          idPrefix: SemanticsIds.setupBudgetIconItem,
          selected: budgetIconKey(_icon, _name.text.trim()),
          onSelected: (icon) => setState(() => _icon = icon),
        ),
        Semantics(
          identifier: SemanticsIds.setupItemSaveButton,
          child: FilledButton(onPressed: _save, child: Text(l10n.save)),
        ),
      ],
    );
  }
}

class _BillSheet extends ConsumerStatefulWidget {
  const _BillSheet({this.bill, this.name});

  final SetupBill? bill;

  /// Of a suggestion.
  final String? name;

  @override
  ConsumerState<_BillSheet> createState() => _BillSheetState();
}

class _BillSheetState extends ConsumerState<_BillSheet> {
  late final _name = TextEditingController(
    text: widget.bill?.name ?? widget.name,
  );
  late final _day = TextEditingController(text: '${widget.bill?.dueDay ?? ''}');
  TextEditingController? _amount;
  late String? _leafId = widget.bill?.leafId;
  String? _nameError;
  String? _priceError;
  String? _dayError;

  SetupLeaf get _leaf {
    final leaves = ref.read(setupControllerProvider).leaves;
    return leaves.where((l) => l.id == _leafId).firstOrNull ?? leaves.first;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final old = widget.bill;
    _amount ??= TextEditingController(
      text: old == null
          ? ''
          : amountText(
              old.amountMinor,
              _leaf.wallet.currency,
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

  void _pickLeaf(String id) => setState(() {
    final before = _leaf.wallet.currency;
    _leafId = id;
    // Digits typed as rupiah are no dollars.
    if (_leaf.wallet.currency != before) _amount!.clear();
  });

  void _save() {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(setupControllerProvider.notifier);
    final name = _name.text.trim();
    final currency = _leaf.wallet.currency;
    final amount = parseMoney(_amount!.text, currency);
    final day = int.tryParse(_day.text);
    setState(() {
      _nameError = name.isEmpty ? l10n.fieldRequired : null;
      _priceError = _amountError(l10n, amount, currency);
      _dayError = day == null || day < 1 || day > 31
          ? l10n.budgetDayInvalid
          : null;
    });
    if (_nameError != null || _priceError != null || _dayError != null) return;
    final bill = SetupBill(
      id: widget.bill?.id ?? controller.newId(),
      name: name,
      amountMinor: amount!,
      dueDay: day!,
      leafId: _leaf.id,
    );
    controller.apply((d) => d.saveBill(bill));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(setupControllerProvider);
    final leaf = _leaf;
    return SetupSheet(
      title: l10n.setupBillsAdd,
      leading: SheetButton(
        id: SemanticsIds.setupSheetCloseButton,
        icon: Icons.close,
        tooltip: l10n.close,
        onPressed: () => Navigator.pop(context),
      ),
      children: [
        _nameField(
          l10n,
          _name,
          _nameError,
          () => setState(() => _nameError = null),
        ),
        SetupInput(
          id: SemanticsIds.setupItemAmountInput,
          label: l10n.budgetAmount,
          field: AmountField(
            controller: _amount!,
            currency: leaf.wallet.currency,
            error: _priceError,
            style: Theme.of(context).textTheme.headlineSmall,
            onChanged: (_) => setState(() => _priceError = null),
          ),
        ),
        SetupInput(
          id: SemanticsIds.setupItemDayInput,
          label: l10n.budgetDay,
          field: TextField(
            controller: _day,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(2),
            ],
            onChanged: (_) => setState(() => _dayError = null),
            decoration: InputDecoration(errorText: _dayError, errorMaxLines: 3),
          ),
        ),
        // With one place to pay from there is nothing to choose.
        if (draft.leaves.length > 1)
          ChoiceRow(
            idPrefix: SemanticsIds.setupItemLeafItem,
            options: [
              for (final l in draft.leaves) (l.id, l.id, draft.labelOf(l)),
            ],
            selected: leaf.id,
            onSelected: _pickLeaf,
          ),
        Semantics(
          identifier: SemanticsIds.setupItemSaveButton,
          child: FilledButton(onPressed: _save, child: Text(l10n.save)),
        ),
      ],
    );
  }
}
