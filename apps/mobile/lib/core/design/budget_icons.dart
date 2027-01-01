import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import 'motion.dart';

/// The icons a Budget can take, by the name the server stores (ADR-0037); the
/// ones used most come first.
const budgetIcons = <String, IconData>{
  'restaurant': Icons.restaurant,
  'local_cafe': Icons.local_cafe_outlined,
  'delivery_dining': Icons.delivery_dining_outlined,
  'shopping_basket': Icons.shopping_basket_outlined,
  'shopping_bag': Icons.shopping_bag_outlined,
  'directions_car': Icons.directions_car_outlined,
  'two_wheeler': Icons.two_wheeler,
  'local_gas_station': Icons.local_gas_station_outlined,
  'train': Icons.train_outlined,
  'flight': Icons.flight_takeoff,
  'home': Icons.home_outlined,
  'wifi': Icons.wifi,
  'smartphone': Icons.smartphone,
  'bolt': Icons.bolt,
  'receipt_long': Icons.receipt_long_outlined,
  'smart_display': Icons.smart_display_outlined,
  'favorite': Icons.favorite_border,
  'sell': Icons.sell_outlined,
  'shopping_cart': Icons.shopping_cart_outlined,
  'egg': Icons.egg_outlined,
  'ramen_dining': Icons.ramen_dining_outlined,
  'local_pizza': Icons.local_pizza_outlined,
  'icecream': Icons.icecream_outlined,
  'cake': Icons.cake_outlined,
  'kitchen': Icons.kitchen_outlined,
  'directions_bus': Icons.directions_bus_outlined,
  'local_taxi': Icons.local_taxi_outlined,
  'directions_bike': Icons.directions_bike,
  'local_parking': Icons.local_parking,
  'build': Icons.build_outlined,
  'hotel': Icons.hotel_outlined,
  'beach_access': Icons.beach_access,
  'hiking': Icons.hiking,
  'map': Icons.map_outlined,
  'luggage': Icons.luggage_outlined,
  'camera_alt': Icons.camera_alt_outlined,
  'chair': Icons.chair_outlined,
  'bed': Icons.bed_outlined,
  'lightbulb': Icons.lightbulb_outline,
  'water_drop': Icons.water_drop_outlined,
  'propane_tank': Icons.propane_tank_outlined,
  'handyman': Icons.handyman_outlined,
  'cleaning_services': Icons.cleaning_services_outlined,
  'local_laundry_service': Icons.local_laundry_service_outlined,
  'yard': Icons.yard_outlined,
  'key': Icons.key_outlined,
  'router': Icons.router_outlined,
  'tv': Icons.tv_outlined,
  'checkroom': Icons.checkroom_outlined,
  'watch': Icons.watch_outlined,
  'diamond': Icons.diamond_outlined,
  'spa': Icons.spa_outlined,
  'content_cut': Icons.content_cut,
  'face': Icons.face_outlined,
  'medical_services': Icons.medical_services_outlined,
  'medication': Icons.medication_outlined,
  'health_and_safety': Icons.health_and_safety_outlined,
  'fitness_center': Icons.fitness_center,
  'sports_soccer': Icons.sports_soccer,
  'pool': Icons.pool,
  'movie': Icons.movie_outlined,
  'sports_esports': Icons.sports_esports_outlined,
  'music_note': Icons.music_note_outlined,
  'confirmation_number': Icons.confirmation_number_outlined,
  'palette': Icons.palette_outlined,
  'menu_book': Icons.menu_book_outlined,
  'school': Icons.school_outlined,
  'cast_for_education': Icons.cast_for_education,
  'edit': Icons.edit_outlined,
  'work': Icons.work_outline,
  'devices': Icons.devices_outlined,
  'headphones': Icons.headphones_outlined,
  'apps': Icons.apps,
  'cloud': Icons.cloud_outlined,
  'autorenew': Icons.autorenew,
  'credit_card': Icons.credit_card,
  'account_balance': Icons.account_balance_outlined,
  'savings': Icons.savings_outlined,
  'payments': Icons.payments_outlined,
  'gavel': Icons.gavel,
  'groups': Icons.groups_outlined,
  'celebration': Icons.celebration_outlined,
  'card_giftcard': Icons.card_giftcard,
  'volunteer_activism': Icons.volunteer_activism_outlined,
  'mosque': Icons.mosque_outlined,
  'church': Icons.church_outlined,
  'elderly': Icons.elderly,
  'child_care': Icons.child_care,
  'toys': Icons.toys_outlined,
  'pets': Icons.pets,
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

/// The icons in a grid, the first rows until all are asked for; one is
/// selected. Items are `<idPrefix>.<key>`.
class BudgetIconPicker extends StatefulWidget {
  const BudgetIconPicker({
    super.key,
    required this.idPrefix,
    required this.selected,
    required this.onSelected,
  });

  final String idPrefix;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  State<BudgetIconPicker> createState() => _BudgetIconPickerState();
}

class _BudgetIconPickerState extends State<BudgetIconPicker> {
  static const _perRow = 6;
  static const _few = 3 * _perRow;
  var _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final BudgetIconPicker(:idPrefix, :selected, :onSelected) = widget;
    final few = [...budgetIcons.keys.take(_few)];
    // The one picked is always among them.
    if (!few.contains(selected)) few.last = selected;
    final keys = _all ? [...budgetIcons.keys] : few;
    return SmoothSize(
      child: Column(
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
          for (var at = 0; at < keys.length; at += _perRow)
            Row(
              spacing: 8,
              children: [
                for (final key in keys.skip(at).take(_perRow))
                  Expanded(
                    child: Semantics(
                      identifier: '$idPrefix.$key',
                      selected: key == selected,
                      child: IconButton(
                        icon: Icon(budgetIcons[key], size: 22),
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
          Semantics(
            identifier: '$idPrefix.more',
            expanded: _all,
            child: TextButton.icon(
              iconAlignment: IconAlignment.end,
              icon: Icon(
                _all ? Icons.expand_less : Icons.expand_more,
                size: 18,
              ),
              onPressed: () => setState(() => _all = !_all),
              label: Text(_all ? l10n.budgetIconsLess : l10n.budgetIconsMore),
            ),
          ),
        ],
      ),
    );
  }
}
