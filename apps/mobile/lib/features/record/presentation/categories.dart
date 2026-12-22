import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  'other_expense' => l10n.categoryOtherExpense,
  'salary' => l10n.categorySalary,
  'freelance' => l10n.categoryFreelance,
  'bonus' => l10n.categoryBonus,
  'gift_income' => l10n.categoryGiftIncome,
  'interest' => l10n.categoryInterest,
  'refund' => l10n.categoryRefund,
  'other_income' => l10n.categoryOtherIncome,
  _ => code,
};
