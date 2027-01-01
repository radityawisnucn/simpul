/// The onboarding draft and its rules. It lives in memory until TKT-07 sends it.
library;

import 'dart:ui' show Color;

import '../../cards/domain/member_card.dart' show CardCategory, CodeFormat;
import '../../money_view/money_view.dart' show GoalPart;
import '../../wealth/domain/asset.dart' show AssetInput;

/// What the first screen offers to set up, in the order it is asked
/// (ADR-0069). Wallets are always on.
enum SetupPick { wallets, budgets, goals, bills, assets, cards }

enum Frequency { daily, weekly, biweekly, monthly }

enum WalletType { bank, ewallet, cash }

/// limit: spending cap; bill: monthly due day; saving: a goal (ADR-0018).
enum BudgetKind { limit, bill, saving }

const maxAccounts = 40;

/// What a session without an account may hold (BR-41).
const demoMaxAccounts = 20;
const demoMaxBudgets = 15;
const maxNameLength = 40;

/// The name of the server's Free Funds Budget: no other Budget may take it.
const freeFundsServerName = 'Dana Bebas';

class SetupPocket {
  const SetupPocket({
    required this.id,
    required this.name,
    required this.amountMinor,
  });

  final String id;
  final String name;
  final int amountMinor;
}

class SetupWallet {
  const SetupWallet({
    required this.id,
    required this.name,
    required this.institutionCode,
    required this.institutionName,
    required this.type,
    required this.currency,
    required this.budgeted,
    required this.balanceMinor,
    this.pockets = const [],
    this.design,
  });

  final String id;
  final String name;
  final String institutionCode;
  final String institutionName;
  final WalletType type;
  final String currency;
  final bool budgeted;
  final int balanceMinor;
  final List<SetupPocket> pockets;

  /// The card art picked; null is the bank's default.
  final String? design;

  SetupWallet copyWith({bool? budgeted, List<SetupPocket>? pockets}) =>
      SetupWallet(
        id: id,
        name: name,
        institutionCode: institutionCode,
        institutionName: institutionName,
        type: type,
        currency: currency,
        budgeted: budgeted ?? this.budgeted,
        balanceMinor: balanceMinor,
        pockets: pockets ?? this.pockets,
        design: design,
      );
}

/// Where money sits: a Pocket, or a Wallet without Pockets.
class SetupLeaf {
  const SetupLeaf({
    required this.id,
    required this.wallet,
    required this.amountMinor,
    this.pocket,
  });

  final String id;
  final SetupWallet wallet;
  final SetupPocket? pocket;
  final int amountMinor;

  String get label =>
      '${wallet.institutionName} · ${pocket?.name ?? wallet.name}';
}

class SetupBudget {
  const SetupBudget({
    required this.id,
    required this.leafId,
    required this.name,
    required this.kind,
    required this.amountMinor,
    this.dueDay,
    this.wants = false,
    this.icon,
    this.category,
  });

  final String id;
  final String leafId;
  final String name;
  final BudgetKind kind;
  final int amountMinor;

  /// Day of month, for a bill.
  final int? dueDay;

  /// Discretionary spending (the "Fun" preset): a Wants Budget, not a Needs one.
  final bool wants;

  /// A key of `budgetIcons`; null follows the name.
  final String? icon;

  /// Code of the category its spending takes (ADR-0073).
  final String? category;
}

/// A goal: something to save up to. Nothing is put in it during setup.
class SetupGoal {
  const SetupGoal({
    required this.id,
    required this.name,
    required this.targetMinor,
    this.date,
    this.parts = const [],
  });

  final String id;
  final String name;
  final int targetMinor;

  /// When it should be there.
  final DateTime? date;

  /// What it is made of (BR-53); empty without a plan.
  final List<GoalPart> parts;
}

/// A monthly expense, paid on [dueDay] from [leafId].
class SetupBill {
  const SetupBill({
    required this.id,
    required this.name,
    required this.amountMinor,
    required this.dueDay,
    required this.leafId,
  });

  final String id;
  final String name;
  final int amountMinor;
  final int dueDay;
  final String leafId;
}

typedef SetupAsset = ({String id, AssetInput input});

typedef SetupCard = ({
  String id,
  String name,
  String number,
  CodeFormat format,
  Color color,
  CardCategory category,
  String? note,
});

class SetupDraft {
  const SetupDraft({
    this.picks = const {SetupPick.wallets, SetupPick.budgets},
    this.pickedCurrency = 'IDR',
    this.frequency = Frequency.monthly,
    this.monthDay = 25,
    this.weekday = DateTime.monday,
    this.biweeklyDate,
    this.wallets = const [],
    this.budgets = const [],
    this.goals = const [],
    this.bills = const [],
    this.assets = const [],
    this.cards = const [],
  });

  /// What to set up. What was filled in for something else waits, unused.
  final Set<SetupPick> picks;

  /// The answer that counts only while the Wallets are in both currencies.
  final String pickedCurrency;
  final Frequency frequency;
  final int monthDay;
  final int weekday;
  final DateTime? biweeklyDate;
  final List<SetupWallet> wallets;
  final List<SetupBudget> budgets;
  final List<SetupGoal> goals;
  final List<SetupBill> bills;
  final List<SetupAsset> assets;
  final List<SetupCard> cards;

  SetupDraft copyWith({
    Set<SetupPick>? picks,
    String? pickedCurrency,
    Frequency? frequency,
    int? monthDay,
    int? weekday,
    DateTime? biweeklyDate,
    List<SetupWallet>? wallets,
    List<SetupBudget>? budgets,
    List<SetupGoal>? goals,
    List<SetupBill>? bills,
    List<SetupAsset>? assets,
    List<SetupCard>? cards,
  }) => SetupDraft(
    picks: picks ?? this.picks,
    pickedCurrency: pickedCurrency ?? this.pickedCurrency,
    frequency: frequency ?? this.frequency,
    monthDay: monthDay ?? this.monthDay,
    weekday: weekday ?? this.weekday,
    biweeklyDate: biweeklyDate ?? this.biweeklyDate,
    wallets: wallets ?? this.wallets,
    budgets: budgets ?? this.budgets,
    goals: goals ?? this.goals,
    bills: bills ?? this.bills,
    assets: assets ?? this.assets,
    cards: cards ?? this.cards,
  );

  Set<String> get currencies => {for (final w in wallets) w.currency};

  /// What Budgets are kept in: the currency of the Wallets, and the user's
  /// pick when there are two (ADR-0061).
  String get currency =>
      currencies.length == 1 ? currencies.single : pickedCurrency;

  List<SetupLeaf> get leaves => [
    for (final w in wallets)
      if (w.pockets.isEmpty)
        SetupLeaf(id: w.id, wallet: w, amountMinor: w.balanceMinor)
      else
        for (final p in w.pockets)
          SetupLeaf(id: p.id, wallet: w, pocket: p, amountMinor: p.amountMinor),
  ];

  /// A foreign currency tracks only; the user's wish is kept (BR-11).
  bool isBudgeted(SetupWallet w) => w.budgeted && w.currency == currency;

  List<SetupLeaf> get budgetLeaves => [
    for (final leaf in leaves)
      if (isBudgeted(leaf.wallet)) leaf,
  ];

  /// Budgets that count: those of a tracking wallet wait, unused.
  List<SetupBudget> get activeBudgets {
    if (!picks.contains(SetupPick.budgets)) return const [];
    final ids = {for (final l in budgetLeaves) l.id};
    return [
      for (final b in budgets)
        if (ids.contains(b.leafId)) b,
    ];
  }

  List<T> _if<T>(SetupPick pick, List<T> all) =>
      picks.contains(pick) ? all : const [];

  List<SetupGoal> get activeGoals => _if(SetupPick.goals, goals);
  List<SetupBill> get activeBills => _if(SetupPick.bills, bills);
  List<SetupAsset> get activeAssets => _if(SetupPick.assets, assets);
  List<SetupCard> get activeCards => _if(SetupPick.cards, cards);

  /// Where [bill] is paid from; the first place once its own is gone.
  SetupLeaf? leafOf(SetupBill bill) =>
      leaves.where((l) => l.id == bill.leafId).firstOrNull ??
      leaves.firstOrNull;

  /// A Budget and a goal cannot share a name: both are Budgets to the server.
  bool nameTaken(String name, {String? excluding}) => [
    for (final b in budgets)
      if (b.id != excluding) b.name,
    for (final g in goals)
      if (g.id != excluding) g.name,
  ].any((n) => n.toLowerCase() == name.toLowerCase());

  SetupDraft saveGoal(SetupGoal goal) =>
      copyWith(goals: _put(goals, goal, (g) => g.id));

  SetupDraft saveBill(SetupBill bill) =>
      copyWith(bills: _put(bills, bill, (b) => b.id));

  /// In the place of the one it replaces, else at the end.
  static List<T> _put<T>(List<T> all, T one, String Function(T) id) =>
      all.any((x) => id(x) == id(one))
      ? [for (final x in all) id(x) == id(one) ? one : x]
      : [...all, one];

  /// False once a balance no longer covers what was budgeted from it.
  bool get budgetsFit => budgetLeaves.every((l) => freeFunds(l.id) >= 0);

  /// [SetupLeaf.label], with the Wallet's name when two would look alike.
  String labelOf(SetupLeaf leaf) {
    final alike = leaves.where((l) => l.label == leaf.label).length > 1;
    final pocket = leaf.pocket;
    if (!alike || pocket == null) return leaf.label;
    final w = leaf.wallet;
    return '${w.institutionName} · ${w.name} · ${pocket.name}';
  }

  /// Wallets and Pockets both count toward the account limit (BR-41).
  int get accountCount =>
      wallets.length + wallets.fold(0, (n, w) => n + w.pockets.length);

  bool get fitsDemo =>
      accountCount <= demoMaxAccounts &&
      {for (final b in activeBudgets) b.name.toLowerCase()}.length +
              activeGoals.length <=
          demoMaxBudgets;

  int totalMinor(String currency) => wallets
      .where((w) => w.currency == currency)
      .fold(0, (sum, w) => sum + w.balanceMinor);

  /// No other Pocket holds more than its Wallet has.
  bool get pocketsBalanced => wallets.every(
    (w) => w.pockets.isEmpty || w.pockets.first.amountMinor >= 0,
  );

  int _budgeted(String leafId, {String? excluding}) =>
      _if(SetupPick.budgets, budgets)
          .where((b) => b.leafId == leafId && b.id != excluding)
          .fold(0, (sum, b) => sum + b.amountMinor);

  int freeFunds(String leafId) =>
      leaves.firstWhere((l) => l.id == leafId).amountMinor - _budgeted(leafId);

  /// Setup never allocates more than a leaf holds (ADR-0018 R2).
  bool canBudget(String leafId, int amountMinor, {String? excluding}) {
    final leaf = budgetLeaves.where((l) => l.id == leafId).firstOrNull;
    return leaf != null &&
        _budgeted(leafId, excluding: excluding) + amountMinor <=
            leaf.amountMinor;
  }

  /// Adds or replaces a Wallet. Budgets follow its money into new Pockets
  /// and back; nothing is dropped behind the user's back.
  SetupDraft saveWallet(SetupWallet saved) {
    final wallet = _daily(saved);
    final old = wallets.where((w) => w.id == wallet.id).firstOrNull;
    final next = copyWith(
      wallets: old == null
          ? [...wallets, wallet]
          : [for (final w in wallets) w.id == wallet.id ? wallet : w],
    );
    if (old == null) return next;
    return next._moveBudgets(_leafIds(old), _leafIds(wallet));
  }

  /// The first Pocket holds what the others leave (ADR-0073): below zero when
  /// they take more than there is.
  static SetupWallet _daily(SetupWallet w) {
    if (w.pockets.isEmpty) return w;
    final [first, ...rest] = w.pockets;
    return w.copyWith(
      pockets: [
        SetupPocket(
          id: first.id,
          name: first.name,
          amountMinor:
              w.balanceMinor - rest.fold(0, (sum, p) => sum + p.amountMinor),
        ),
        ...rest,
      ],
    );
  }

  SetupDraft removeWallet(String id) {
    final gone = {
      for (final w in wallets)
        if (w.id == id) ..._leafIds(w),
    };
    return copyWith(
      wallets: [
        for (final w in wallets)
          if (w.id != id) w,
      ],
      budgets: [
        for (final b in budgets)
          if (!gone.contains(b.leafId)) b,
      ],
    );
  }

  SetupDraft withBaseCurrency(String base) => copyWith(pickedCurrency: base);

  static List<String> _leafIds(SetupWallet w) =>
      w.pockets.isEmpty ? [w.id] : [for (final p in w.pockets) p.id];

  /// Budgets of leaves that are gone move to the first new one; budgets
  /// that then share a name become one.
  SetupDraft _moveBudgets(List<String> before, List<String> after) {
    final gone = before.toSet().difference(after.toSet());
    if (gone.isEmpty) return this;
    final merged = <(String, String), SetupBudget>{};
    for (final b in budgets) {
      final leafId = gone.contains(b.leafId) ? after.first : b.leafId;
      final key = (leafId, b.name.toLowerCase());
      final same = merged[key];
      merged[key] = SetupBudget(
        id: same?.id ?? b.id,
        leafId: leafId,
        name: same?.name ?? b.name,
        kind: same?.kind ?? b.kind,
        amountMinor: (same?.amountMinor ?? 0) + b.amountMinor,
        dueDay: same?.dueDay ?? b.dueDay,
        wants: (same?.wants ?? false) || b.wants,
        icon: same?.icon ?? b.icon,
        category: same?.category ?? b.category,
      );
    }
    return copyWith(budgets: [...merged.values]);
  }

  SetupDraft saveBudget(SetupBudget budget) =>
      copyWith(budgets: [...budgets.where((b) => b.id != budget.id), budget]);

  SetupDraft removeBudget(String id) =>
      copyWith(budgets: [...budgets.where((b) => b.id != id)]);
}
