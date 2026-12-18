import 'package:simpul/features/cards/data/cards_cache.dart';
import 'package:simpul/features/cards/domain/member_card.dart';

/// Keeps the copy in memory; [fails] is a store that cannot be reached.
class FakeCardsCache implements CardsCache {
  FakeCardsCache({this.userId, List<MemberCard>? cards, this.fails = false})
    : cards = cards == null ? null : [...cards];

  String? userId;
  List<MemberCard>? cards;
  final bool fails;
  var cleared = 0;

  @override
  Future<List<MemberCard>?> read(String userId) async {
    if (fails) throw StateError('keystore');
    return userId == this.userId ? cards : null;
  }

  @override
  Future<void> write(String userId, List<MemberCard> cards) async {
    if (fails) throw StateError('keystore');
    this.userId = userId;
    this.cards = [...cards];
  }

  @override
  Future<void> clear() async {
    cleared++;
    userId = null;
    cards = null;
  }
}
