import 'package:dio/dio.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart' as api;

import '../../../core/api_client.dart';
import '../../money_view/money_view_provider.dart';
import '../domain/member_card.dart';

/// The card screens depend on this only. Failures are the generated client's
/// `DioException`; read them with `problemCode` and `fieldErrors`. The list
/// comes in the server's order: favourites first, then `sortOrder`.
abstract interface class CardsRepository {
  Future<List<MemberCard>> list();

  Future<MemberCard> create({
    required String name,
    required String number,
    required CodeFormat format,
    required Color color,
    CardCategory category = CardCategory.other,
    String? note,
  });

  /// Only what is given changes (last write wins); an empty [note] clears it.
  Future<MemberCard> update(
    String id, {
    String? name,
    String? number,
    CodeFormat? format,
    Color? color,
    CardCategory? category,
    String? note,
    bool? favorite,
    int? sortOrder,
  });

  Future<void> delete(String id);
}

api.MemberCardFormat _wireFormat(CodeFormat f) => switch (f) {
  CodeFormat.qr => api.MemberCardFormat.QR,
  CodeFormat.code128 => api.MemberCardFormat.CODE128,
  CodeFormat.ean13 => api.MemberCardFormat.EAN13,
  CodeFormat.code39 => api.MemberCardFormat.CODE39,
};

api.MemberCardCategory _wireCategory(CardCategory c) =>
    api.MemberCardCategory.valueOf(c.name.toUpperCase());

class ApiCardsRepository implements CardsRepository {
  ApiCardsRepository(this._api);

  // The shared dio sends X-Client on every call, so `xClient` stays unset.
  final api.SimpulApi _api;

  api.CardsApi get _cards => _api.getCardsApi();

  @override
  Future<List<MemberCard>> list() async {
    final response = await _cards.listCards();
    return [for (final c in response.data!.items) memberCardOf(c)];
  }

  @override
  Future<MemberCard> create({
    required String name,
    required String number,
    required CodeFormat format,
    required Color color,
    CardCategory category = CardCategory.other,
    String? note,
  }) async {
    final trimmedNote = note?.trim();
    final response = await _cards.createCard(
      memberCardCreate: api.MemberCardCreate(
        (b) => b
          ..name = name.trim()
          ..cardNumber = number.trim()
          ..codeFormat = _wireFormat(format)
          ..color = hexOf(color)
          ..category = _wireCategory(category)
          ..note = trimmedNote == null || trimmedNote.isEmpty
              ? null
              : trimmedNote,
      ),
    );
    return memberCardOf(response.data!);
  }

  @override
  Future<MemberCard> update(
    String id, {
    String? name,
    String? number,
    CodeFormat? format,
    Color? color,
    CardCategory? category,
    String? note,
    bool? favorite,
    int? sortOrder,
  }) async {
    final response = await _cards.updateCard(
      id: id,
      memberCardUpdate: api.MemberCardUpdate(
        (b) => b
          ..name = name?.trim()
          ..cardNumber = number?.trim()
          ..codeFormat = format == null ? null : _wireFormat(format)
          ..color = color == null ? null : hexOf(color)
          ..category = category == null ? null : _wireCategory(category)
          ..note = note?.trim()
          ..isFavorite = favorite
          ..sortOrder = sortOrder,
      ),
    );
    return memberCardOf(response.data!);
  }

  @override
  Future<void> delete(String id) async {
    await _cards.deleteCard(id: id);
  }
}

DioException _problem(int status, String code) {
  final request = RequestOptions(path: '/cards');
  return DioException.badResponse(
    statusCode: status,
    requestOptions: request,
    response: Response(
      requestOptions: request,
      statusCode: status,
      data: {'code': code},
    ),
  );
}

/// Cards kept in memory, answering like the server does. For the demo sample
/// and for a user the server does not hold yet (D-75): no domain call there.
class InMemoryCardsRepository implements CardsRepository {
  InMemoryCardsRepository([
    Iterable<MemberCard> seed = const [],
    this.limit = maxCards,
  ]) : _cards = [...seed];

  final int limit;
  final List<MemberCard> _cards;
  var _lastId = 0;

  @override
  Future<List<MemberCard>> list() async => [..._cards]..sort(compareCards);

  @override
  Future<MemberCard> create({
    required String name,
    required String number,
    required CodeFormat format,
    required Color color,
    CardCategory category = CardCategory.other,
    String? note,
  }) async {
    if (_cards.length >= limit) throw _problem(409, 'LIMIT_REACHED');
    final trimmed = note?.trim();
    final card = MemberCard(
      id: 'c${++_lastId}',
      name: name.trim(),
      note: trimmed == null || trimmed.isEmpty ? null : trimmed,
      number: number.trim(),
      format: format,
      color: color,
      category: category,
      sortOrder:
          _cards.fold(-1, (m, c) => c.sortOrder > m ? c.sortOrder : m) + 1,
    );
    _cards.add(card);
    return card;
  }

  @override
  Future<MemberCard> update(
    String id, {
    String? name,
    String? number,
    CodeFormat? format,
    Color? color,
    CardCategory? category,
    String? note,
    bool? favorite,
    int? sortOrder,
  }) async {
    final i = _cards.indexWhere((c) => c.id == id);
    if (i < 0) throw _problem(404, 'NOT_FOUND');
    final c = _cards[i];
    final trimmed = note?.trim();
    return _cards[i] = MemberCard(
      id: id,
      name: name?.trim() ?? c.name,
      note: trimmed == null ? c.note : (trimmed.isEmpty ? null : trimmed),
      number: number?.trim() ?? c.number,
      format: format ?? c.format,
      color: color ?? c.color,
      category: category ?? c.category,
      favorite: favorite ?? c.favorite,
      sortOrder: sortOrder ?? c.sortOrder,
    );
  }

  @override
  Future<void> delete(String id) async {
    if (!_cards.any((c) => c.id == id)) throw _problem(404, 'NOT_FOUND');
    _cards.removeWhere((c) => c.id == id);
  }
}

const sampleCards = [
  MemberCard(
    id: 's1',
    name: 'Alfamart',
    category: CardCategory.shopping,
    note: 'Member',
    number: '880122764821',
    format: CodeFormat.code128,
    color: Color(0xFF4A20D8),
    favorite: true,
    sortOrder: 0,
  ),
  MemberCard(
    id: 's2',
    name: 'Indomaret',
    category: CardCategory.shopping,
    note: 'Poinku',
    number: '290110041093',
    format: CodeFormat.code128,
    color: Color(0xFF7A3E9D),
    favorite: true,
    sortOrder: 1,
  ),
  MemberCard(
    id: 's3',
    name: 'Toko Buku',
    category: CardCategory.shopping,
    note: 'Anggota',
    number: '5001842017750',
    format: CodeFormat.code128,
    color: Color(0xFF5838C2),
    sortOrder: 2,
  ),
  MemberCard(
    id: 's4',
    name: 'Gym',
    category: CardCategory.sport,
    note: 'Bulanan',
    number: 'GYM-0264',
    format: CodeFormat.code39,
    color: Color(0xFF475569),
    sortOrder: 3,
  ),
  MemberCard(
    id: 's5',
    name: 'Kopi Tetangga',
    category: CardCategory.food,
    note: 'Kartu stempel',
    number: '730041003318',
    format: CodeFormat.code128,
    color: Color(0xFF0A0B12),
    sortOrder: 4,
  ),
];

/// The API repository; widget tests override this one.
final apiCardsRepositoryProvider = Provider<CardsRepository>(
  (ref) => ApiCardsRepository(ref.watch(simpulApiProvider)),
);

/// Server data for a user the server holds; memory for the sample and for
/// everyone else. A rebuilt provider starts from nothing, so no user sees
/// another's cards.
final cardsRepositoryProvider = Provider<CardsRepository>((ref) {
  if (ref.watch(serverUserProvider) != null) {
    return ref.watch(apiCardsRepositoryProvider);
  }
  return InMemoryCardsRepository(
    ref.watch(sampleDataProvider) ? sampleCards : const [],
  );
});
