import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/session_controller.dart';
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

final activityPeriodProvider =
    NotifierProvider<ActivityPeriodPick, (ActivityPeriod, Span?)>(
      ActivityPeriodPick.new,
    );
