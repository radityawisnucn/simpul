import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/session_controller.dart';
import '../../money_view/money_view_provider.dart';
import '../domain/member_card.dart';

const _sample = [
  MemberCard(
    id: 's1',
    name: 'Alfamart',
    note: 'Member',
    number: '880122764821',
    format: CodeFormat.code128,
    colorIndex: 1,
    favorite: true,
  ),
  MemberCard(
    id: 's2',
    name: 'Indomaret',
    note: 'Poinku',
    number: '290110041093',
    format: CodeFormat.code128,
    colorIndex: 2,
    favorite: true,
  ),
  MemberCard(
    id: 's3',
    name: 'Toko Buku',
    note: 'Anggota',
    number: '5001842017750',
    format: CodeFormat.code128,
    colorIndex: 3,
  ),
  MemberCard(
    id: 's4',
    name: 'Gym',
    note: 'Bulanan',
    number: 'GYM-0264',
    format: CodeFormat.code39,
    colorIndex: 5,
    design: CardDesign.waves,
  ),
  MemberCard(
    id: 's5',
    name: 'Kopi Tetangga',
    note: 'Kartu stempel',
    number: '730041003318',
    format: CodeFormat.code128,
    colorIndex: 7,
  ),
];

/// The user's member cards, kept in memory until the cards endpoint exists
/// (TKT-21). Empty for a normal user; the sample only for a demo that picked
/// it. Rebuilt, and so reset, when the signed-in user or that choice changes.
/// The list is always sorted: favourites first, then the rest in the order
/// they already have (un-favouriting puts a card first among those).
class CardsController extends Notifier<List<MemberCard>> {
  var _lastId = 0;

  @override
  List<MemberCard> build() {
    ref.watch(sessionControllerProvider.select((s) => s.value?.id));
    _lastId = 0;
    return ref.watch(sampleDataProvider) ? _sort(_sample) : const [];
  }

  static List<MemberCard> _sort(List<MemberCard> cards) => [
    ...cards.where((c) => c.favorite),
    ...cards.where((c) => !c.favorite),
  ];

  /// The new card, or null at the limit of [maxCards] (BR-41). The values
  /// must already pass the validators.
  MemberCard? add({
    required String name,
    String? note,
    required String number,
    required CodeFormat format,
    required int colorIndex,
    required CardDesign design,
  }) {
    if (state.length >= maxCards) return null;
    final trimmedNote = note?.trim();
    final card = MemberCard(
      id: 'c${++_lastId}',
      name: name.trim(),
      note: trimmedNote == null || trimmedNote.isEmpty ? null : trimmedNote,
      number: number.trim(),
      format: format,
      colorIndex: colorIndex,
      design: design,
    );
    state = _sort([...state, card]);
    return card;
  }

  void toggleFavorite(String id) => state = _sort([
    for (final c in state) c.id == id ? c.copyWith(favorite: !c.favorite) : c,
  ]);

  void remove(String id) => state = [
    for (final c in state)
      if (c.id != id) c,
  ];
}

final cardsProvider = NotifierProvider<CardsController, List<MemberCard>>(
  CardsController.new,
);
