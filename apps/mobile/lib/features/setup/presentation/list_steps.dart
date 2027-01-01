import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/budget_icons.dart';
import '../../../core/design/choice_row.dart';
import '../../../core/design/color_stack.dart';
import '../../../core/design/motion.dart';
import '../../../core/design/ring_icon.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/sheet.dart';
import '../../../core/design/ticket_deck.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../bills/presentation/bill_mark.dart';
import '../../bills/presentation/bill_suggestions.dart';
import '../../budgets/presentation/goal_ticket.dart';
import '../../budgets/presentation/target_form_screen.dart';
import '../../cards/domain/member_card.dart' show CardCategory, CodeFormat;
import '../../cards/presentation/card_form_screen.dart';
import '../../cards/presentation/member_cards.dart' show cardCategoryLabel;
import '../../money_view/envelopes.dart';
import '../../wealth/domain/asset.dart';
import '../../wealth/domain/decimal.dart';
import '../../wealth/presentation/asset_form_screen.dart';
import '../../wealth/presentation/wealth_widgets.dart' show assetClassLabel;
import '../domain/money.dart';
import '../domain/setup_draft.dart';
import '../domain/setup_path.dart';
import 'amount_field.dart';
import 'figure_head.dart';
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
    this.tickets,
  });

  /// In place of the list and the button that adds to it.
  final Widget? tickets;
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
    bool open(
      ({String id, Widget leading, String name, VoidCallback onTap}) i,
    ) => !items.any((x) => x.title.toLowerCase() == i.name.toLowerCase());
    return SetupStep(
      step: stepCount(path, picks),
      title: title,
      subtitle: items.isEmpty ? hint : null,
      backId: SemanticsIds.setupBackButton,
      onBack: () => context.go(stepBefore(path, picks)),
      actions: [
        if (items.isEmpty) ...[
          // The ticket for a new one is the button.
          if (tickets == null)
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
        if (items.isEmpty && tickets == null)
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
          tickets ?? RowCard(children: [for (final i in items) _ItemRow(i)]),
          const SizedBox(height: 16),
          // What was not taken yet stays a tap away.
          if (ideas.any(open)) ...[
            Wrap(
              alignment: tickets == null
                  ? WrapAlignment.start
                  : WrapAlignment.center,
              spacing: 8,
              children: [
                for (final idea in ideas.where(open))
                  DashedPill(
                    id: '${SemanticsIds.setupIdeaItem}.${idea.id}',
                    label: idea.name,
                    onPressed: idea.onTap,
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          if (tickets == null)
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
    final controller = ref.read(setupControllerProvider.notifier);
    void open({SetupGoal? goal, String? name}) => showSimpulSheet<void>(
      context,
      (_) => TargetFormScreen(
        goal:
            goal ??
            SetupGoal(id: controller.newId(), name: name ?? '', targetMinor: 0),
        currency: draft.currency,
        taken: {
          for (final b in draft.budgets) b.name,
          for (final g in draft.goals)
            if (g.id != goal?.id) g.name,
        },
        onGoal: (g) => apply((d) => d.saveGoal(g)),
        onRemove: goal == null
            ? null
            : () => apply(
                (d) => d.copyWith(
                  goals: [...d.goals.where((x) => x.id != goal.id)],
                ),
              ),
      ),
    );
    Widget mark(String icon) => RingIcon(budgetIcons[icon]!);
    return _ListStep(
      path: '/setup/goals',
      title: l10n.setupGoalsTitle,
      hint: l10n.setupGoalsHint,
      addLabel: l10n.setupGoalsAdd,
      onAdd: open,
      tickets: _GoalTickets(
        goals: draft.goals,
        currency: draft.currency,
        onOpen: (g) => open(goal: g),
        onAdd: open,
      ),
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
            onTap: () => open(name: name),
          ),
      ],
      items: [
        for (final g in draft.goals)
          (
            id: g.id,
            leading: mark(budgetIconKey(null, g.name)),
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

/// The goals as the tickets they are in the app, the last one a new goal.
class _GoalTickets extends StatefulWidget {
  const _GoalTickets({
    required this.goals,
    required this.currency,
    required this.onOpen,
    required this.onAdd,
  });

  final List<SetupGoal> goals;
  final String currency;
  final ValueChanged<SetupGoal> onOpen;
  final VoidCallback onAdd;

  @override
  State<_GoalTickets> createState() => _GoalTicketsState();
}

class _GoalTicketsState extends State<_GoalTickets> {
  final _deck = GlobalKey<OrbitTurnState>();
  var _front = 0;

  @override
  void didUpdateWidget(_GoalTickets old) {
    super.didUpdateWidget(old);
    // The one just added comes forward.
    if (widget.goals.length > old.goals.length) {
      _front = widget.goals.length - 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final goals = widget.goals;
    final count = goals.length + 1;
    final front = _front.clamp(0, count - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TicketDeck(
          turn: _deck,
          count: count,
          front: front,
          onFront: (i) => setState(() => _front = i),
          keyOf: (i) => i == goals.length ? 'new' : goals[i].id,
          builder: (context, i, go) => i == goals.length
              ? NewTicket(
                  id: SemanticsIds.setupItemAddButton,
                  label: l10n.budgetsNewTarget,
                  hint: l10n.targetNewHint,
                  onTap: () => i == front ? widget.onAdd() : go(i),
                )
              : MergeSemantics(
                  child: Semantics(
                    identifier: '${SemanticsIds.setupItem}.${goals[i].id}',
                    button: true,
                    selected: i == front,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => i == front ? widget.onOpen(goals[i]) : go(i),
                      child: GoalTicket(
                        target: _ticketOf(goals[i]),
                        color: stackFill(i),
                        currency: widget.currency,
                        opens: true,
                      ),
                    ),
                  ),
                ),
        ),
        if (goals.isNotEmpty) ...[
          const SizedBox(height: 16),
          StepArrows(
            previousId: SemanticsIds.goalsPreviousButton,
            nextId: SemanticsIds.goalsNextButton,
            previousLabel: l10n.goalsPrevious,
            nextLabel: l10n.goalsNext,
            count: count,
            at: front,
            onStep: (by) => _deck.currentState?.go((front + by) % count),
          ),
        ],
      ],
    );
  }
}

Envelope _ticketOf(SetupGoal g) => (
  key: g.id,
  name: g.name,
  remainingMinor: 0,
  limitMinor: g.targetMinor,
  target: true,
  targetDate: g.date,
  parts: g.parts,
  requiredPerPeriodMinor: null,
  kind: 'SAVINGS',
  period: null,
  icon: null,
  defaultCategoryId: null,
  cells: const [],
);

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
    void open({AssetClass? klass}) => showSimpulSheet<void>(
      context,
      (_) => AssetFormScreen(
        klass: klass,
        name: klass == null ? null : assetClassLabel(l10n, klass),
        onInput: (input) => controller.apply(
          (d) => d.copyWith(
            assets: [...d.assets, (id: controller.newId(), input: input)],
          ),
        ),
      ),
    );
    return _ListStep(
      path: '/setup/assets',
      title: l10n.setupAssetsTitle,
      hint: l10n.setupAssetsHint,
      addLabel: l10n.setupAssetsAdd,
      onAdd: open,
      ideas: [
        for (final (id, klass, icon) in const [
          ('gold', AssetClass.gold, Icons.workspace_premium_outlined),
          ('deposit', AssetClass.deposit, Icons.savings_outlined),
          ('fund', AssetClass.fund, Icons.pie_chart_outline),
          ('stock', AssetClass.stock, Icons.show_chart),
        ])
          (
            id: id,
            leading: RingIcon(icon),
            name: assetClassLabel(l10n, klass),
            onTap: () => open(klass: klass),
          ),
      ],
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
    void open({String? name, CardCategory? category}) => showSimpulSheet<void>(
      context,
      (_) => CardFormScreen(
        name: name,
        category: category,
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
    );
    return _ListStep(
      path: '/setup/cards',
      title: l10n.setupCardsTitle,
      hint: l10n.setupCardsHint,
      addLabel: l10n.setupCardsAdd,
      onAdd: open,
      ideas: [
        for (final (id, icon, name, category) in [
          (
            'alfamart',
            Icons.storefront_outlined,
            'Alfamart',
            CardCategory.shopping,
          ),
          (
            'indomaret',
            Icons.storefront_outlined,
            'Indomaret',
            CardCategory.shopping,
          ),
          (
            'gramedia',
            Icons.menu_book_outlined,
            'Gramedia',
            CardCategory.shopping,
          ),
          ('gym', Icons.fitness_center, l10n.setupCardGym, CardCategory.sport),
        ])
          (
            id: id,
            leading: RingIcon(icon),
            name: name,
            onTap: () => open(name: name, category: category),
          ),
      ],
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

/// Null when [minor] is an amount that can be saved.
String? _amountError(AppLocalizations l10n, int? minor, String currency) =>
    minor == null
    ? l10n.walletBalanceMax(
        exactMoney(maxAmountMinor, currency, l10n.localeName),
      )
    : minor == 0
    ? l10n.fieldRequired
    : null;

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
  late var _day = widget.bill?.dueDay ?? 1;
  TextEditingController? _amount;
  late String? _leafId = widget.bill?.leafId;
  String? _nameError;
  String? _priceError;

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
    setState(() {
      _nameError = name.isEmpty ? l10n.fieldRequired : null;
      _priceError = _amountError(l10n, amount, currency);
    });
    if (_nameError != null || _priceError != null) return;
    final bill = SetupBill(
      id: widget.bill?.id ?? controller.newId(),
      name: name,
      amountMinor: amount!,
      dueDay: _day,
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
      saveId: SemanticsIds.setupItemSaveButton,
      onSave: _save,
      children: [
        FigureHead(
          currency: leaf.wallet.currency,
          amount: _amount!,
          amountId: SemanticsIds.setupItemAmountInput,
          amountLabel: l10n.budgetAmount,
          onAmount: (_) => setState(() => _priceError = null),
          name: _name,
          nameId: SemanticsIds.setupItemNameInput,
          nameHint: l10n.setupItemName,
          maxName: maxNameLength,
          onName: (_) => setState(() => _nameError = null),
          error: _nameError ?? _priceError,
          autofocus: widget.bill == null,
        ),
        SmoothSize(
          child: BillSuggestions(
            name: _name.text,
            suggestId: SemanticsIds.billFormSuggestItem,
            detectedId: SemanticsIds.billFormDetectedText,
            onPick: (name) => setState(() {
              _name.text = name;
              _nameError = null;
            }),
          ),
        ),
        DayOfMonth(
          idPrefix: SemanticsIds.setupItemDayItem,
          label: l10n.setupBillDayPick,
          selected: _day,
          onSelected: (day) => setState(() => _day = day),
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
      ],
    );
  }
}

/// The days of a month in rows of seven; one is picked with a tap.
class DayOfMonth extends StatelessWidget {
  const DayOfMonth({
    super.key,
    required this.idPrefix,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String idPrefix;
  final String label;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SimpulCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall!.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            for (var row = 0; row < 5; row++)
              Row(
                children: [
                  for (var day = row * 7 + 1; day <= row * 7 + 7; day++)
                    Expanded(
                      child: day > 31
                          ? const SizedBox.shrink()
                          : Semantics(
                              identifier: '$idPrefix.$day',
                              selected: day == selected,
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(0, 44),
                                  padding: EdgeInsets.zero,
                                  shape: const StadiumBorder(),
                                  backgroundColor: day == selected
                                      ? colors.onSurface
                                      : null,
                                  foregroundColor: day == selected
                                      ? colors.surface
                                      : colors.onSurface,
                                ),
                                onPressed: () => onSelected(day),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('$day'),
                                ),
                              ),
                            ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
