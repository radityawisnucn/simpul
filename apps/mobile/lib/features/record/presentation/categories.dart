import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/budget_icons.dart';
import '../../../core/design/choice_row.dart';
import '../../../core/design/motion.dart';
import '../../../core/design/tokens.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money/data/money_repository.dart';

/// The system categories, read once per session and user. A failure leaves
/// them unknown: the record screen hides the chip and the server picks the
/// category (BR-10).
final categoriesProvider = FutureProvider.autoDispose
    .family<List<JournalCategory>, String>((ref, userId) async {
      final all = await ref.watch(moneyRepositoryProvider).categories();
      ref.keepAlive();
      return all;
    }, retry: (_, _) => null);

/// The EXPENSE categories and the parts of each, with the icon of both, in the
/// order of the server (ADR-0073). Setup shows them before there is one to ask.
const expenseCategories = <String, (String, List<(String, String)>)>{
  'food_drinks': (
    'restaurant',
    [
      ('eating_out', 'restaurant'),
      ('coffee_snacks', 'local_cafe'),
      ('delivery', 'delivery_dining'),
    ],
  ),
  'groceries': (
    'shopping_basket',
    [
      ('monthly', 'shopping_cart'),
      ('fresh', 'egg'),
      ('household', 'cleaning_services'),
    ],
  ),
  'transport': (
    'directions_car',
    [
      ('fuel', 'local_gas_station'),
      ('ride_hailing', 'two_wheeler'),
      ('public', 'train'),
      ('parking_toll', 'local_parking'),
      ('service', 'build'),
    ],
  ),
  'shopping': (
    'shopping_bag',
    [('clothes', 'checkroom'), ('home_goods', 'chair'), ('hobby', 'palette')],
  ),
  'bills_utilities': (
    'receipt_long',
    [('electricity', 'bolt'), ('water', 'water_drop'), ('gas', 'propane_tank')],
  ),
  'housing': (
    'home',
    [
      ('rent', 'home'),
      ('repairs', 'handyman'),
      ('helper', 'cleaning_services'),
    ],
  ),
  'health': (
    'favorite',
    [
      ('doctor', 'medical_services'),
      ('medicine', 'medication'),
      ('fitness', 'fitness_center'),
      ('insurance', 'health_and_safety'),
    ],
  ),
  'entertainment': (
    'smart_display',
    [
      ('movies', 'movie'),
      ('games', 'sports_esports'),
      ('events', 'confirmation_number'),
      ('books', 'menu_book'),
    ],
  ),
  'education': (
    'school',
    [
      ('tuition', 'school'),
      ('courses', 'cast_for_education'),
      ('supplies', 'edit'),
    ],
  ),
  'subscriptions': (
    'autorenew',
    [
      ('video', 'smart_display'),
      ('music', 'music_note'),
      ('software', 'apps'),
      ('cloud', 'cloud'),
    ],
  ),
  'family_gifts': (
    'card_giftcard',
    [
      ('parents', 'elderly'),
      ('gifts', 'card_giftcard'),
      ('donations', 'volunteer_activism'),
    ],
  ),
  'fees_admin': (
    'account_balance',
    [
      ('bank_fees', 'account_balance'),
      ('taxes', 'receipt_long'),
      ('fines', 'gavel'),
    ],
  ),
  'internet': ('wifi', [('home', 'router'), ('mobile', 'smartphone')]),
  'travel': (
    'flight',
    [
      ('tickets', 'flight'),
      ('hotels', 'hotel'),
      ('activities', 'beach_access'),
    ],
  ),
  'technology': (
    'devices',
    [('gadgets', 'devices'), ('accessories', 'headphones')],
  ),
  'personal_care': (
    'spa',
    [
      ('haircut', 'content_cut'),
      ('skincare', 'spa'),
      ('laundry', 'local_laundry_service'),
    ],
  ),
  'kids': (
    'child_care',
    [('school', 'school'), ('toys', 'toys'), ('baby', 'child_care')],
  ),
  'social_life': ('groups', [('hangouts', 'groups'), ('celebrations', 'cake')]),
  'pets': ('pets', [('food', 'pets'), ('vet', 'medical_services')]),
  'installments': (
    'credit_card',
    [
      ('paylater', 'credit_card'),
      ('vehicle', 'directions_car'),
      ('mortgage', 'home'),
    ],
  ),
  'other_expense': ('sell', []),
};

/// The category [code] is part of; itself when it is a whole one.
String wholeOf(String code) => code.split('.').first;

bool isPart(String code) => code.contains('.');

/// The codes of the parts of the category [code] belongs to.
List<String> partsOfCategory(String code) => [
  for (final (part, _) in expenseCategories[wholeOf(code)]?.$2 ?? const [])
    '${wholeOf(code)}.$part',
];

/// A key of `budgetIcons`.
String categoryIcon(String code) {
  final (icon, parts) = expenseCategories[wholeOf(code)] ?? ('sell', const []);
  return [
        for (final (part, own) in parts)
          if (code == '${wholeOf(code)}.$part') own,
      ].firstOrNull ??
      icon;
}

const _light = [
  Warna.tileAmethyst,
  Warna.tileLangit,
  Warna.tilePlum,
  Warna.tileNila,
  Warna.tileBatu,
];
const _dark = [
  WarnaDark.tileAmethyst,
  WarnaDark.tileLangit,
  WarnaDark.tilePlum,
  WarnaDark.tileNila,
  WarnaDark.tileBatu,
];

/// The colour of its icon: no two neighbours share one.
Color categoryColor(BuildContext context, String code) {
  final at = expenseCategories.keys.toList().indexOf(wholeOf(code));
  final all = Theme.of(context).brightness == Brightness.dark ? _dark : _light;
  return all[(at < 0 ? 4 : at) % all.length];
}

/// The localized name; a code this app does not know shows as it is.
String categoryName(AppLocalizations l10n, String code) => switch (code) {
  'food_drinks' => l10n.categoryFoodDrinks,
  'groceries' => l10n.categoryGroceries,
  'transport' => l10n.categoryTransport,
  'shopping' => l10n.categoryShopping,
  'bills_utilities' => l10n.categoryBillsUtilities,
  'housing' => l10n.categoryHousing,
  'health' => l10n.categoryHealth,
  'entertainment' => l10n.categoryEntertainment,
  'education' => l10n.categoryEducation,
  'subscriptions' => l10n.categorySubscriptions,
  'family_gifts' => l10n.categoryFamilyGifts,
  'fees_admin' => l10n.categoryFeesAdmin,
  'internet' => l10n.categoryInternet,
  'travel' => l10n.categoryTravel,
  'technology' => l10n.categoryTechnology,
  'personal_care' => l10n.categoryPersonalCare,
  'kids' => l10n.categoryKids,
  'social_life' => l10n.categorySocialLife,
  'pets' => l10n.categoryPets,
  'installments' => l10n.categoryInstallments,
  'other_expense' => l10n.categoryOtherExpense,
  'salary' => l10n.categorySalary,
  'freelance' => l10n.categoryFreelance,
  'bonus' => l10n.categoryBonus,
  'gift_income' => l10n.categoryGiftIncome,
  'interest' => l10n.categoryInterest,
  'refund' => l10n.categoryRefund,
  'other_income' => l10n.categoryOtherIncome,
  _ when isPart(code) => switch (l10n.categoryPart(code.replaceAll('.', '_'))) {
    '' => code,
    final name => name,
  },
  _ => code,
};

/// The parts of the category picked, to be more exact about it; nothing when
/// it has none. Items are `<idPrefix>.<code>`.
class CategoryParts extends StatelessWidget {
  const CategoryParts({
    super.key,
    required this.idPrefix,
    required this.selected,
    required this.codes,
    required this.onSelected,
    this.centered = false,
  });

  final bool centered;
  final String idPrefix;
  final String? selected;

  /// The parts to offer.
  final List<String> codes;

  /// The whole category again when the part picked is tapped.
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (codes.isEmpty) return const SizedBox(width: double.infinity);
    return ChoiceRow<String>(
      centered: centered,
      idPrefix: idPrefix,
      selected: selected ?? '',
      onSelected: (code) => onSelected(code == selected ? wholeOf(code) : code),
      options: [for (final c in codes) (c, c, categoryName(l10n, c))],
    );
  }
}

/// Every category as a tile with its icon in colour, three in a row or fewer
/// in large text. Items are `<idPrefix>.<code>`.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.idPrefix,
    required this.codes,
    required this.selected,
    required this.onSelected,
  });

  final String idPrefix;
  final List<String> codes;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    Widget tile(String code) {
      final on = code == selected;
      final color = categoryColor(context, code);
      return MergeSemantics(
        child: Semantics(
          identifier: '$idPrefix.$code',
          button: true,
          selected: on,
          child: PressScale(
            child: Material(
              color: on ? colors.onSurface : colors.surface,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onSelected(code),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 12,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 6,
                    children: [
                      Icon(
                        budgetIcons[categoryIcon(code)],
                        color: on ? colors.surface : color,
                      ),
                      Text(
                        categoryName(l10n, code),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelMedium!.copyWith(
                          color: on ? colors.surface : colors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        final wide = MediaQuery.textScalerOf(context).scale(100);
        final across = (box.maxWidth ~/ wide).clamp(1, 3);
        return Column(
          spacing: 8,
          children: [
            for (var i = 0; i < codes.length; i += across)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    for (var j = i; j < i + across; j++)
                      Expanded(
                        child: j < codes.length
                            ? tile(codes[j])
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
