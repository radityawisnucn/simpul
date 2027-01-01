import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/session_controller.dart';
import '../../home/presentation/active_card.dart' show activeCardProvider;
import '../../report/domain/span.dart';

/// The days Activity is about (ADR-0049); [all] is the whole history under the
/// chart of this month.
enum ActivityPeriod { all, month, week, twoWeeks, thirtyDays, quarter, custom }

/// The period Activity shows, with the days of [ActivityPeriod.custom]. The
/// filter of Home sets it too, so Activity opens on the same days. Lasts while
/// the app is open and belongs to one user.
class ActivityPeriodPick extends Notifier<(ActivityPeriod, Span?)> {
  @override
  (ActivityPeriod, Span?) build() {
    ref.watch(sessionUserProvider);
    return (ActivityPeriod.all, null);
  }

  void pick(ActivityPeriod period, [Span? days]) => state = (period, days);
}

/// The Wallet picked on Activity; null follows the card picked on Home, which
/// also takes the place of a pick made here before it (ADR-0071). The record
/// is there because all Wallets are a null id.
class ActivityAccountPick extends Notifier<({String? id})?> {
  @override
  ({String? id})? build() {
    ref.watch(activeCardProvider);
    return null;
  }

  void pick(String? id) => state = (id: id);
}

final activityAccountProvider =
    NotifierProvider<ActivityAccountPick, ({String? id})?>(
      ActivityAccountPick.new,
    );

final activityPeriodProvider =
    NotifierProvider<ActivityPeriodPick, (ActivityPeriod, Span?)>(
      ActivityPeriodPick.new,
    );
