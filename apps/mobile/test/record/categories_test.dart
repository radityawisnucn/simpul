import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/budget_icons.dart';
import 'package:simpul/features/record/presentation/categories.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

void main() {
  // Setup sends codes before it can ask the server which ones there are.
  test('the parts are those the server seeds', () {
    final sql = File(
      '../api/db/migrations/00019_subcategories_and_market_prices.sql',
    ).readAsStringSync();
    final seeded = {
      for (final m in RegExp(
        r"\('(\w+)', '(\w+)', '\w+', \d+\)",
      ).allMatches(sql))
        '${m[1]}.${m[2]}',
    };
    expect({
      for (final c in expenseCategories.keys) ...partsOfCategory(c),
    }, seeded);
    expect(seeded, hasLength(61));
  });

  test('every category and part has a name and an icon', () async {
    for (final locale in ['id', 'en']) {
      final l10n = await AppLocalizations.delegate.load(Locale(locale));
      for (final whole in expenseCategories.keys) {
        for (final code in [whole, ...partsOfCategory(whole)]) {
          expect(categoryName(l10n, code), isNot(code), reason: code);
          expect(budgetIcons, contains(categoryIcon(code)), reason: code);
        }
      }
      expect(categoryName(l10n, 'food_drinks.new'), 'food_drinks.new');
      for (final icon in budgetIcons.keys.where((k) => k != 'sell')) {
        expect(
          l10n.budgetIconName(icon),
          isNot(l10n.budgetIconName('sell')),
          reason: icon,
        );
      }
    }
  });
}
