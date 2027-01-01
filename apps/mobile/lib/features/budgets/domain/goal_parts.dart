import 'dart:math' as math;

import '../../money_view/envelopes.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/setup_draft.dart' show maxNameLength;

/// As many as the server takes (BR-53).
const maxGoalParts = 20;

int partsTotal(List<GoalPart> parts) =>
    parts.fold(0, (sum, p) => sum + p.amountMinor);

/// Every part has a name and an amount.
bool partsComplete(List<GoalPart> parts) => parts.every(
  (p) =>
      p.name.isNotEmpty && p.name.length <= maxNameLength && p.amountMinor > 0,
);

/// What each part has: a paid one all of it, the others what [savedMinor]
/// leaves when it fills them from the first (BR-53).
List<int> fillParts(int savedMinor, List<GoalPart> parts) {
  var left = math.max(0, savedMinor);
  return [
    for (final p in parts)
      () {
        if (p.paid) return p.amountMinor;
        final has = math.min(left, p.amountMinor);
        left -= has;
        return has;
      }(),
  ];
}

/// How far a goal is (BR-53): what is saved, and the parts that are paid.
int coverOf(int savedMinor, List<GoalPart> parts) =>
    savedMinor + partsTotal([...parts.where((p) => p.paid)]);

extension GoalCover on Envelope {
  int get coveredMinor => coverOf(remainingMinor, parts);
}
