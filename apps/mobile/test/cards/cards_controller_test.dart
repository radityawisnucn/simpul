import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/cards/domain/member_card.dart';
import 'package:simpul/features/cards/presentation/cards_controller.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

Future<ProviderContainer> _container(WidgetTester tester) async {
  await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

MemberCard? _add(ProviderContainer c, String name) => c
    .read(cardsProvider.notifier)
    .add(
      name: name,
      number: '123456',
      format: CodeFormat.code128,
      colorIndex: 0,
      design: CardDesign.rings,
    );

void main() {
  testWidgets('a normal user starts with no cards', (tester) async {
    final c = await _container(tester);
    expect(c.read(cardsProvider), isEmpty);
  });

  testWidgets('the sample data brings five cards, favourites first', (
    tester,
  ) async {
    final c = await _container(tester);
    c.read(sampleDataProvider.notifier).use();
    final cards = c.read(cardsProvider);

    expect(
      [for (final card in cards) card.name],
      ['Alfamart', 'Indomaret', 'Toko Buku', 'Gym', 'Kopi Tetangga'],
    );
    expect(
      [for (final card in cards) card.favorite],
      [true, true, false, false, false],
    );
    for (final card in cards) {
      expect(validateCardNumber(card.number, card.format), isNull);
    }
  });

  testWidgets('a new card goes below the favourites with a fresh id', (
    tester,
  ) async {
    final c = await _container(tester);
    final a = _add(c, 'A')!;
    final b = _add(c, 'B')!;
    expect(a.id, isNot(b.id));

    c.read(cardsProvider.notifier).toggleFavorite(b.id);
    expect([for (final x in c.read(cardsProvider)) x.name], ['B', 'A']);

    c.read(cardsProvider.notifier).toggleFavorite(b.id);
    expect([for (final x in c.read(cardsProvider)) x.name], ['B', 'A']);
    c.read(cardsProvider.notifier).toggleFavorite(a.id);
    expect([for (final x in c.read(cardsProvider)) x.name], ['A', 'B']);
  });

  testWidgets('remove drops the card', (tester) async {
    final c = await _container(tester);
    final a = _add(c, 'A')!;
    _add(c, 'B');
    c.read(cardsProvider.notifier).remove(a.id);
    expect([for (final x in c.read(cardsProvider)) x.name], ['B']);
  });

  testWidgets('the 51st card is refused (BR-41)', (tester) async {
    final c = await _container(tester);
    for (var i = 0; i < maxCards; i++) {
      expect(_add(c, 'C$i'), isNotNull);
    }
    expect(_add(c, 'one more'), isNull);
    expect(c.read(cardsProvider), hasLength(maxCards));
  });
}
