import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';

/// The icons a Budget can take, by the name the server stores (ADR-0037).
const budgetIcons = <String, IconData>{
  'restaurant': Icons.restaurant,
  'directions_car': Icons.directions_car_outlined,
  'smart_display': Icons.smart_display_outlined,
  'wifi': Icons.wifi,
  'local_cafe': Icons.local_cafe_outlined,
  'shopping_basket': Icons.shopping_basket_outlined,
  'shopping_bag': Icons.shopping_bag_outlined,
  'two_wheeler': Icons.two_wheeler,
  'local_gas_station': Icons.local_gas_station_outlined,
  'train': Icons.train_outlined,
  'flight': Icons.flight_takeoff,
  'smartphone': Icons.smartphone,
  'bolt': Icons.bolt,
  'receipt_long': Icons.receipt_long_outlined,
  'home': Icons.home_outlined,
  'favorite': Icons.favorite_border,
  'fitness_center': Icons.fitness_center,
  'sports_esports': Icons.sports_esports_outlined,
  'school': Icons.school_outlined,
  'card_giftcard': Icons.card_giftcard,
  'child_care': Icons.child_care,
  'pets': Icons.pets,
  'content_cut': Icons.content_cut,
  'sell': Icons.sell_outlined,
};

/// The preset Budgets, in both languages.
const _byName = {
  'makan': 'restaurant',
  'food': 'restaurant',
  'transport': 'directions_car',
  'hiburan': 'smart_display',
  'entertainment': 'smart_display',
  'internet': 'wifi',
};

/// A key of [budgetIcons]: the one picked, else what [name] suggests.
String budgetIconKey(String? picked, String name) =>
    budgetIcons.containsKey(picked)
    ? picked!
    : _byName[name.toLowerCase()] ?? 'sell';

/// Every icon in a grid; one is selected. Items are `<idPrefix>.<key>`.
class BudgetIconPicker extends StatelessWidget {
  const BudgetIconPicker({
    super.key,
    required this.idPrefix,
    required this.selected,
    required this.onSelected,
  });

  final String idPrefix;
  final String selected;
  final ValueChanged<String> onSelected;

  static const _perRow = 6;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          l10n.budgetIcon,
          style: theme.textTheme.bodySmall!.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        for (var at = 0; at < budgetIcons.length; at += _perRow)
          Row(
            spacing: 8,
            children: [
              for (final MapEntry(:key, value: icon)
                  in budgetIcons.entries.skip(at).take(_perRow))
                Expanded(
                  child: Semantics(
                    identifier: '$idPrefix.$key',
                    selected: key == selected,
                    child: IconButton(
                      icon: Icon(icon, size: 22),
                      tooltip: l10n.budgetIconName(key),
                      style: IconButton.styleFrom(
                        fixedSize: const Size.fromHeight(46),
                        padding: EdgeInsets.zero,
                        backgroundColor: key == selected
                            ? colors.onSurface
                            : colors.surface,
                        foregroundColor: key == selected
                            ? colors.surface
                            : colors.onSurface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => onSelected(key),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
