import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/joined_group.dart';

void main() {
  test('a tab fills the cut below it and leaves a gap', () {
    const size = Size(340, 120);
    const mid = 170.0;
    final card = joinedPath(size, top: JoinedGroup.cut, tab: JoinedGroup.cut);
    // Cut above, and the tab hangs below the box.
    expect(card.contains(const Offset(mid, 5)), isFalse);
    expect(card.contains(const Offset(mid, 20)), isTrue);
    expect(card.contains(const Offset(mid, 130)), isTrue);
    expect(card.contains(const Offset(60, 130)), isFalse);
    // The next card, 5 further down: nowhere on both.
    final next = card.shift(const Offset(0, 125));
    final both = Path.combine(PathOperation.intersect, card, next);
    expect(both.getBounds().isEmpty, isTrue);
    // The first one has a flat top.
    expect(
      joinedPath(size, top: 0, tab: 16).contains(const Offset(mid, 5)),
      isTrue,
    );
  });
}
