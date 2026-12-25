import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../money/data/money_repository.dart';
import '../../money_view/money_view_provider.dart';
import '../../report/presentation/trend_card.dart' show Month;
import '../domain/streak.dart';

/// The recorded days of a month and of the weeks at its edges; reloads after
/// a journal is recorded.
final streakProvider = FutureProvider.autoDispose.family<Streak, Month>((
  ref,
  m,
) async {
  final user = ref.watch(serverUserProvider);
  if (user == null) {
    final now = DateTime.now();
    final rows = ref.watch(moneyViewProvider.select((v) => v.transactions));
    return Streak.of([
      for (final t in rows) DateTime(now.year, now.month, now.day - t.daysAgo),
    ], DateTime(now.year, now.month, now.day));
  }
  ref.watch(serverMoneyProvider(user).select((v) => v.value));
  return ref.watch(moneyRepositoryProvider).streak(m.$1, m.$2);
}, retry: (_, _) => null);

/// This month's: what Home and Overview show.
Month currentMonth() {
  final now = DateTime.now();
  return (now.year, now.month);
}
