import 'dart:async';

import 'package:flutter/painting.dart';
import 'package:simpul/features/cards/data/cards_repository.dart';
import 'package:simpul/features/cards/domain/member_card.dart';

/// The in-memory repository with a call log and failures on demand.
/// [failures] maps a call (`list`, `create`, `update:<id>`, `delete:<id>`) to
/// what it throws; a failure stays until removed.
class FakeCardsRepository extends InMemoryCardsRepository {
  FakeCardsRepository([super.seed, super.limit]);

  final calls = <String>[];
  final failures = <String, Object>{};

  /// Holds every answer until completed.
  Completer<void>? gate;

  Future<void> _enter(String call) async {
    calls.add(call);
    await gate?.future;
    if (failures[call] case final e?) throw e;
  }

  @override
  Future<List<MemberCard>> list() async {
    await _enter('list');
    return super.list();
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
    await _enter('create');
    return super.create(
      name: name,
      number: number,
      format: format,
      color: color,
      category: category,
      note: note,
    );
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
    await _enter('update:$id');
    return super.update(
      id,
      name: name,
      number: number,
      format: format,
      color: color,
      category: category,
      note: note,
      favorite: favorite,
      sortOrder: sortOrder,
    );
  }

  @override
  Future<void> delete(String id) async {
    await _enter('delete:$id');
    return super.delete(id);
  }
}
