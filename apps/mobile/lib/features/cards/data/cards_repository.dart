import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart' as api;

import '../../../core/api_client.dart';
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

/// The API repository; widget tests override this one.
final apiCardsRepositoryProvider = Provider<CardsRepository>(
  (ref) => ApiCardsRepository(ref.watch(simpulApiProvider)),
);
