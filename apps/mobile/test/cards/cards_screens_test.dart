import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/knot_loader.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/platform_capabilities.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/cards/domain/member_card.dart';
import 'package:simpul/features/cards/presentation/cards_screen.dart';

import 'package:simpul_api/simpul_api.dart'
    show JournalList, JournalListItem, standardSerializers;

import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_cards_cache.dart';
import '../support/fake_cards_repository.dart';
import '../support/in_memory_cards_repository.dart' show sampleCards;
import '../support/fake_money_repository.dart';
import '../support/fake_screen_brightness.dart';
import '../support/money_fixtures.dart';
import '../support/pump_app.dart';

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

String _item(String id) => '${SemanticsIds.cardsCardItem}.$id';

/// Opens the card and turns it over to its code.
Future<void> _code(WidgetTester tester, String id) async {
  await _tap(tester, _item(id));
  await _tap(tester, _item(id));
}

MemberCard _card(
  String id,
  String name, {
  String number = '880122764821',
  CodeFormat format = CodeFormat.code128,
  bool favorite = false,
  int order = 0,
  String? note,
}) => MemberCard(
  id: id,
  name: name,
  note: note,
  number: number,
  format: format,
  color: const Color(0xFF3B3EC4),
  favorite: favorite,
  sortOrder: order,
);

List<JournalListItem> _expenses(List<(String, String)> rows) =>
    standardSerializers
        .deserializeWith(
          JournalList.serializer,
          journalListJson([
            for (final (id, note) in rows)
              journalItemJson(
                id,
                'EXPENSE',
                [postingJson('a1', 'e1', -15000)],
                at: DateTime.now().toUtc().toIso8601String(),
                note: note,
              ),
          ]),
        )!
        .items
        .toList();

DioException _offline() => DioException.connectionError(
  requestOptions: RequestOptions(path: '/cards'),
  reason: 'no network',
);

typedef _Open = ({
  ProviderContainer container,
  FakeCardsRepository repo,
  FakeScreenBrightness brightness,
});

/// Signed in, on the cards list pushed over Home. The server is the fake
/// [repo]; [sample] gives it the five cards of the mockup.
Future<_Open> _cards(
  WidgetTester tester, {
  bool sample = false,
  FakeCardsRepository? repo,
  FakeCardsCache? cache,
  Locale locale = const Locale('id'),
  PlatformCapabilities? platform,
}) async {
  final api = repo ?? FakeCardsRepository(sample ? sampleCards : const []);
  final brightness = FakeScreenBrightness();
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    locale: locale,
    cards: api,
    cardsCache: cache,
    brightness: brightness,
    platform: platform,
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  container.read(routerProvider).push('/cards');
  await tester.pumpAndSettle();
  return (container: container, repo: api, brightness: brightness);
}

void _small(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  group('S60 list', () {
    testWidgets('the demo sample lists every card, favourites first', (
      tester,
    ) async {
      await _cards(tester, sample: true);

      expect(find.text('Kartu member'), findsOneWidget);
      for (final (id, name, note, last) in [
        ('s1', 'Alfamart', 'Member', '4821'),
        ('s2', 'Indomaret', 'Poinku', '1093'),
        ('s3', 'Toko Buku', 'Anggota', '7750'),
        ('s4', 'Gym', 'Bulanan', '0264'),
        ('s5', 'Kopi Tetangga', 'Kartu stempel', '3318'),
      ]) {
        expect(textIn(_item(id), name), findsOneWidget, reason: name);
        expect(textIn(_item(id), note), findsOneWidget, reason: note);
        expect(
          find.descendant(
            of: byId(_item(id)),
            matching: find.textContaining('••••$last'),
          ),
          findsOneWidget,
          reason: last,
        );
      }
      expect(
        find.descendant(
          of: byId(_item('s1')),
          matching: find.textContaining('★'),
        ),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(byId(_item('s1'))).dy,
        lessThan(tester.getTopLeft(byId(_item('s5'))).dy),
      );
      expect(
        find.text('Bisa dibuka tanpa internet. Favorit di atas.'),
        findsOneWidget,
      );
    });

    testWidgets('a server user sees the cards the API sent', (tester) async {
      await _cards(
        tester,
        repo: FakeCardsRepository([
          _card('a', 'Alfamart', order: 0, note: 'Member'),
          _card('b', 'Gym', order: 1, favorite: true),
        ]),
      );

      expect(textIn(_item('a'), 'Alfamart'), findsOneWidget);
      expect(textIn(_item('a'), 'Member'), findsOneWidget);
      expect(
        tester.getTopLeft(byId(_item('b'))).dy,
        lessThan(tester.getTopLeft(byId(_item('a'))).dy),
        reason: 'the favourite is first',
      );
      expect(byId(SemanticsIds.cardsOfflineText), findsNothing);
    });

    testWidgets('a spinner says the cards are loading', (tester) async {
      final repo = FakeCardsRepository([_card('a', 'Alfamart')])
        ..gate = Completer();
      await pumpApp(
        tester,
        FakeAuthRepository()..restored = fakeSession(),
        cards: repo,
      );
      final c = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      c.read(routerProvider).push('/cards');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(byId(SemanticsIds.cardsLoadingIndicator), findsOneWidget);
      expect(find.bySemanticsLabel('Memuat kartu...'), findsOneWidget);

      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(byId(_item('a')), findsOneWidget);
    });

    testWidgets(
      'without a connection and a saved copy: a message and a retry',
      (tester) async {
        final repo = FakeCardsRepository([_card('a', 'Alfamart')])
          ..failures['list'] = _offline();
        await _cards(tester, repo: repo);

        expect(
          textIn(
            SemanticsIds.cardsErrorText,
            'Kartu tidak bisa dimuat. Periksa koneksi, lalu coba lagi.',
          ),
          findsOneWidget,
        );
        expect(byId(SemanticsIds.cardsEmptyText), findsNothing);

        repo.failures.remove('list');
        repo.gate = Completer();
        await tester.tap(byId(SemanticsIds.cardsRetryButton));
        await tester.pump();
        // It shows that it is trying.
        expect(byId(SemanticsIds.cardsLoadingIndicator), findsOneWidget);
        expect(byId(SemanticsIds.cardsErrorText), findsNothing);
        repo.gate!.complete();
        await tester.pumpAndSettle();
        expect(byId(_item('a')), findsOneWidget);
        expect(byId(SemanticsIds.cardsErrorText), findsNothing);
      },
    );

    testWidgets('without a connection the saved copy still opens', (
      tester,
    ) async {
      final repo = FakeCardsRepository()..failures['list'] = _offline();
      final cache = FakeCardsCache(
        userId: fakeMe().id,
        cards: [_card('a', 'Alfamart')],
      );
      await _cards(tester, repo: repo, cache: cache);

      expect(byId(_item('a')), findsOneWidget);
      expect(
        textIn(
          SemanticsIds.cardsOfflineText,
          'Menampilkan salinan yang tersimpan di perangkat ini. Mengubah kartu butuh internet.',
        ),
        findsOneWidget,
      );

      repo
        ..failures.remove('list')
        ..create(
          name: 'Baru',
          number: '1',
          format: CodeFormat.code128,
          color: const Color(0xFF3B3EC4),
        );
      await _tap(tester, SemanticsIds.cardsOfflineRetryButton);
      expect(byId(SemanticsIds.cardsOfflineText), findsNothing);
      expect(find.text('Baru'), findsOneWidget);
    });

    testWidgets('a user with no cards sees an empty state with an add action', (
      tester,
    ) async {
      await _cards(tester);

      expect(byId(SemanticsIds.cardsEmptyText), findsOneWidget);
      expect(find.text('Belum ada kartu member'), findsOneWidget);
      expect(byId(SemanticsIds.cardsAddButton), findsNothing);
      await _tap(tester, SemanticsIds.cardsEmptyAddButton);
      expect(find.text('Kartu baru'), findsOneWidget);
    });

    testWidgets('the plus button opens the form, close returns', (
      tester,
    ) async {
      await _cards(tester, sample: true);
      await _tap(tester, SemanticsIds.cardsAddButton);
      expect(find.text('Kartu baru'), findsOneWidget);
      // A sheet over the cards, not a page of its own (ADR-0061).
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(CardsScreen), findsOneWidget);
      await _tap(tester, SemanticsIds.cardFormCloseButton);
      expect(byId(_item('s1')), findsOneWidget);
      await _tap(tester, SemanticsIds.cardsBackButton);
      expect(byId(_item('s1')), findsNothing);
    });

    testWidgets('English strings', (tester) async {
      await _cards(tester, sample: true, locale: const Locale('en'));
      expect(find.text('Member cards'), findsOneWidget);
      expect(
        find.text('Opens without internet. Favourites on top.'),
        findsOneWidget,
      );
    });
  });

  group('S61 detail', () {
    testWidgets('a tap opens the card in place and the others fold away', (
      tester,
    ) async {
      await _cards(tester, sample: true);
      final top = tester.getTopLeft(byId(_item('s1'))).dy;
      await _tap(tester, _item('s3'));

      expect(find.byType(BottomSheet), findsNothing);
      expect(tester.getTopLeft(byId(_item('s3'))).dy, moreOrLessEquals(top));
      expect(reachable(_item('s1')), findsNothing);
      expect(reachable(_item('s5')), findsNothing);
      expect(find.text('Ketuk kartu untuk melihat kodenya.'), findsOneWidget);

      await _tap(tester, SemanticsIds.cardDetailDoneButton);
      expect(reachable(_item('s1')), findsOne);
      expect(reachable(_item('s5')), findsOne);
      expect(reachable(SemanticsIds.cardDetailDoneButton), findsNothing);
    });

    testWidgets('the back of the system closes the card, not the page', (
      tester,
    ) async {
      await _cards(tester, sample: true);
      await _tap(tester, _item('s2'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(reachable(_item('s1')), findsOne);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(CardsScreen), findsNothing);
    });

    testWidgets('a second tap turns to the code, a third back', (tester) async {
      await _cards(tester, sample: true);
      await _tap(tester, _item('s1'));
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsNothing);

      await _tap(tester, _item('s1'));
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
      expect(
        textIn(SemanticsIds.cardDetailNumberText, '8801 2276 4821'),
        findsOneWidget,
      );

      await _tap(tester, _item('s1'));
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsNothing);
    });

    testWidgets('a screen reader gets the card and "Copy" as two buttons', (
      tester,
    ) async {
      await _cards(tester, sample: true);
      await _code(tester, 's1');
      expect(
        tester.getSemantics(byId(_item('s1'))),
        isSemantics(
          isButton: true,
          hasTapAction: true,
          hint: 'Tampilkan sisi depan',
        ),
      );
      expect(
        tester.getSemantics(find.byTooltip('Salin nomor')),
        isSemantics(isButton: true, hasTapAction: true),
      );
    });

    testWidgets('another card opens on its front', (tester) async {
      await _cards(tester, sample: true);
      await _code(tester, 's1');
      await _tap(tester, SemanticsIds.cardDetailDoneButton);
      await _tap(tester, _item('s2'));
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsNothing);
    });

    testWidgets('full screen shows the code and leads back to the card', (
      tester,
    ) async {
      await _cards(tester, sample: true);
      await _tap(tester, _item('s1'));
      await _tap(tester, SemanticsIds.cardDetailFullButton);

      expect(byId(SemanticsIds.cardCodeImage), findsOneWidget);
      expect(
        textIn(SemanticsIds.cardCodeNumberText, '8801 2276 4821'),
        findsOneWidget,
      );
      await _tap(tester, SemanticsIds.cardCodeCloseButton);
      expect(byId(SemanticsIds.cardCodeImage), findsNothing);
      expect(reachable(SemanticsIds.cardDetailDoneButton), findsOne);
    });

    testWidgets('with Reduce Motion it opens and turns at once', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _cards(tester, sample: true);
      await tester.tap(byId(_item('s1')));
      await tester.pump();
      await tester.pump();
      expect(reachable(_item('s2')), findsNothing);
      await tester.tap(byId(_item('s1')));
      await tester.pump();
      await tester.pump();
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
    });

    testWidgets('the address of a card opens it', (tester) async {
      final open = await _cards(tester, sample: true);
      open.container.read(routerProvider).go('/cards/s2');
      await tester.pumpAndSettle();
      expect(byId(_item('s2')), findsOneWidget);
      expect(reachable(SemanticsIds.cardDetailDoneButton), findsOne);
    });

    testWidgets('the address opens the card once the cards are loaded', (
      tester,
    ) async {
      final repo = FakeCardsRepository([_card('a', 'Alfamart')])
        ..gate = Completer();
      await pumpApp(
        tester,
        FakeAuthRepository()..restored = fakeSession(),
        cards: repo,
      );
      ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      ).read(routerProvider).go('/cards/a');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(reachable(SemanticsIds.cardDetailDoneButton), findsOne);
    });

    testWidgets('a QR card draws its code with the number below', (
      tester,
    ) async {
      await _cards(
        tester,
        repo: FakeCardsRepository([
          _card('q', 'Bioskop', number: 'MEMBER-77', format: CodeFormat.qr),
        ]),
      );
      await _code(tester, 'q');

      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
      expect(byId(SemanticsIds.cardDetailCodeUnavailableText), findsNothing);
      expect(
        textIn(SemanticsIds.cardDetailNumberText, 'MEMBER-77'),
        findsOneWidget,
      );
    });

    testWidgets('a number the format cannot draw does not crash', (
      tester,
    ) async {
      await _cards(
        tester,
        repo: FakeCardsRepository([
          _card('x', 'Odd', number: 'abc', format: CodeFormat.code39),
        ]),
      );
      await _code(tester, 'x');
      expect(byId(SemanticsIds.cardDetailCodeUnavailableText), findsOneWidget);
      await _tap(tester, SemanticsIds.cardDetailFullButton);
      expect(byId(SemanticsIds.cardCodeImage), findsNothing);
      expect(textIn(SemanticsIds.cardCodeNumberText, 'abc'), findsOneWidget);
    });

    testWidgets('favourite goes to the API and the card moves up', (
      tester,
    ) async {
      final repo = FakeCardsRepository([
        _card('a', 'Alfamart'),
        _card('b', 'Gym', order: 1),
      ]);
      await _cards(tester, repo: repo);
      await _tap(tester, _item('b'));
      await _tap(tester, SemanticsIds.cardDetailMenuButton);
      expect(find.text('Jadikan favorit'), findsOneWidget);
      await _tap(tester, SemanticsIds.cardDetailFavoriteItem);

      expect(repo.calls, contains('update:b'));
      await _tap(tester, SemanticsIds.cardDetailDoneButton);
      expect(
        tester.getTopLeft(byId(_item('b'))).dy,
        lessThan(tester.getTopLeft(byId(_item('a'))).dy),
      );
    });

    testWidgets('move up and down change the order through the API', (
      tester,
    ) async {
      final repo = FakeCardsRepository([
        _card('a', 'A'),
        _card('b', 'B', order: 1),
        _card('c', 'C', order: 2),
      ]);
      await _cards(tester, repo: repo);
      await _tap(tester, _item('c'));
      await _tap(tester, SemanticsIds.cardDetailMenuButton);
      expect(byId(SemanticsIds.cardDetailMoveDownItem), findsNothing);
      await _tap(tester, SemanticsIds.cardDetailMoveUpItem);

      expect([for (final x in await repo.list()) x.id], ['a', 'c', 'b']);
    });

    testWidgets('the first card cannot move up', (tester) async {
      await _cards(
        tester,
        repo: FakeCardsRepository([_card('a', 'A'), _card('b', 'B', order: 1)]),
      );
      await _tap(tester, _item('a'));
      await _tap(tester, SemanticsIds.cardDetailMenuButton);
      expect(byId(SemanticsIds.cardDetailMoveUpItem), findsNothing);
      expect(byId(SemanticsIds.cardDetailMoveDownItem), findsOneWidget);
    });

    testWidgets('delete asks first, calls the API, then goes back', (
      tester,
    ) async {
      final repo = FakeCardsRepository([
        _card('a', 'Alfamart'),
        _card('b', 'Gym', order: 1),
      ]);
      await _cards(tester, repo: repo);
      await _tap(tester, _item('b'));
      await _tap(tester, SemanticsIds.cardDetailMenuButton);
      await _tap(tester, SemanticsIds.cardDetailDeleteItem);
      expect(find.text('Hapus kartu Gym?'), findsOneWidget);

      await _tap(tester, SemanticsIds.cardDetailDeleteCancelButton);
      expect(repo.calls, isNot(contains('delete:b')));

      await _tap(tester, SemanticsIds.cardDetailMenuButton);
      await _tap(tester, SemanticsIds.cardDetailDeleteItem);
      await _tap(tester, SemanticsIds.cardDetailDeleteConfirmButton);
      expect(repo.calls, contains('delete:b'));
      expect(byId(_item('b')), findsNothing);
      expect(byId(_item('a')), findsOneWidget);
    });

    testWidgets('a failed delete keeps the card and says what to do', (
      tester,
    ) async {
      final repo = FakeCardsRepository([_card('a', 'Alfamart')])
        ..failures['delete:a'] = _offline();
      await _cards(tester, repo: repo);
      await _tap(tester, _item('a'));
      await _tap(tester, SemanticsIds.cardDetailMenuButton);
      await _tap(tester, SemanticsIds.cardDetailDeleteItem);
      await _tap(tester, SemanticsIds.cardDetailDeleteConfirmButton);

      expect(
        find.text('Tidak ada koneksi. Sambungkan internet, lalu coba lagi.'),
        findsOneWidget,
      );
      expect(reachable(SemanticsIds.cardDetailDoneButton), findsOne);
    });

    testWidgets('copy number puts it on the clipboard and confirms', (
      tester,
    ) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await _cards(tester, sample: true);
      await _code(tester, 's1');
      await tester.tap(byId(SemanticsIds.cardDetailCopyButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(copied, ['880122764821']);
      expect(find.text('Nomor disalin'), findsOneWidget);
    });

    testWidgets('an unknown card id goes back to the list', (tester) async {
      final open = await _cards(tester, sample: true);
      open.container.read(routerProvider).go('/cards/nope');
      await tester.pumpAndSettle();
      expect(byId(_item('s1')), findsOneWidget);
    });

    testWidgets('a Code39 card draws too', (tester) async {
      await _cards(tester, sample: true);
      await _code(tester, 's4');
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
      expect(
        textIn(SemanticsIds.cardDetailNumberText, 'GYM-0264'),
        findsOneWidget,
      );
    });
  });

  group('hold to move', () {
    Future<FakeCardsRepository> three(
      WidgetTester tester, {
      bool favoriteFirst = false,
    }) async {
      final repo = FakeCardsRepository([
        _card('a', 'A', favorite: favoriteFirst),
        _card('b', 'B', order: 1),
        _card('c', 'C', order: 2),
      ]);
      await _cards(tester, repo: repo);
      return repo;
    }

    /// Holds [from], then lets it go over [to].
    Future<void> hold(WidgetTester tester, String from, String to) async {
      final g = await tester.startGesture(
        tester.getTopLeft(byId(_item(from))) + const Offset(60, 30),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await g.moveTo(tester.getTopLeft(byId(_item(to))) + const Offset(60, 34));
      await tester.pump(const Duration(milliseconds: 50));
      await g.moveBy(const Offset(0, 2));
      await tester.pumpAndSettle();
      await g.up();
      await tester.pumpAndSettle();
    }

    testWidgets('a card let go over another takes its place', (tester) async {
      final repo = await three(tester);
      await hold(tester, 'a', 'c');
      expect([for (final c in await repo.list()) c.id], ['b', 'c', 'a']);
      expect(
        tester.getTopLeft(byId(_item('a'))).dy,
        greaterThan(tester.getTopLeft(byId(_item('c'))).dy),
      );
      expect(reachable(SemanticsIds.cardDetailDoneButton), findsNothing);
    });

    testWidgets('a favourite stays among the favourites', (tester) async {
      final repo = await three(tester, favoriteFirst: true);
      await hold(tester, 'c', 'a');
      expect([for (final c in await repo.list()) c.id], ['a', 'b', 'c']);
      expect(repo.calls.where((c) => c.startsWith('update')), isEmpty);
    });

    testWidgets('without a connection the old order returns, with a message', (
      tester,
    ) async {
      final repo = await three(tester);
      for (final id in ['a', 'b', 'c']) {
        repo.failures['update:$id'] = _offline();
      }
      await hold(tester, 'a', 'b');
      expect(
        find.text('Tidak ada koneksi. Sambungkan internet, lalu coba lagi.'),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(byId(_item('a'))).dy,
        lessThan(tester.getTopLeft(byId(_item('b'))).dy),
      );
    });
  });

  group('bought there', () {
    Future<FakeMoneyRepository> at(
      WidgetTester tester,
      List<(String, String)> rows, {
      Object? error,
    }) async {
      final money = FakeMoneyRepository(serverView)..historyError = error;
      await pumpApp(
        tester,
        FakeAuthRepository()..restored = fakeSession(),
        money: money,
        cards: FakeCardsRepository([_card('a', 'Alfamart')]),
      );
      money.history = {'': (items: _expenses(rows), nextCursor: null)};
      ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      ).read(routerProvider).push('/cards');
      await tester.pumpAndSettle();
      await _tap(tester, _item('a'));
      return money;
    }

    testWidgets('the last three with that name, and how many', (tester) async {
      final money = await at(tester, [
        for (final i in [1, 2, 3, 4]) ('j$i', 'Camilan $i di alfamart'),
        // Found by the name of a Budget, not by the note.
        ('x', 'Beras'),
      ]);
      expect(money.filtersAsked, contains(('EXPENSE', 'Alfamart')));
      expect(find.text('Belanja di sini'), findsOneWidget);
      expect(find.text('4 transaksi'), findsOneWidget);
      expect(find.text('Camilan 1 di alfamart'), findsOneWidget);
      expect(find.text('Camilan 4 di alfamart'), findsNothing);
      expect(find.text('Beras'), findsNothing);

      await _tap(tester, SemanticsIds.cardDetailBoughtButton);
      expect(find.text('Camilan 4 di alfamart'), findsOneWidget);
    });

    testWidgets('nothing bought, or no answer: nothing is said', (
      tester,
    ) async {
      await at(tester, [('x', 'Beras')]);
      expect(find.text('Belanja di sini'), findsNothing);
    });

    testWidgets('a failed search does not disturb the card', (tester) async {
      await at(tester, const [], error: _offline());
      expect(find.text('Belanja di sini'), findsNothing);
      expect(reachable(SemanticsIds.cardDetailFullButton), findsOne);
    });
  });

  group('FR-CRD-04 brightness', () {
    testWidgets('Android raises it while the code is in sight', (tester) async {
      final open = await _cards(
        tester,
        sample: true,
        platform: const AndroidCapabilities(),
      );
      final calls = open.brightness.calls;
      await _tap(tester, _item('s1'));
      expect(calls, isEmpty, reason: 'the front has no code');

      await _tap(tester, _item('s1'));
      expect(calls, ['setMax']);
      expect(
        find.text('Kecerahan layar dinaikkan selama kode terlihat.'),
        findsOneWidget,
      );
      // Still in sight in full screen, and after it.
      await _tap(tester, SemanticsIds.cardDetailFullButton);
      await _tap(tester, SemanticsIds.cardCodeCloseButton);
      expect(calls, ['setMax']);

      await _tap(tester, SemanticsIds.cardDetailDoneButton);
      expect(calls, ['setMax', 'restore']);

      await _tap(tester, _item('s1'));
      await _tap(tester, SemanticsIds.cardDetailFullButton);
      expect(calls, ['setMax', 'restore', 'setMax']);
      await _tap(tester, SemanticsIds.cardCodeCloseButton);
      expect(calls, ['setMax', 'restore', 'setMax', 'restore']);
    });

    testWidgets('leaving the page with the code in sight restores it', (
      tester,
    ) async {
      final open = await _cards(
        tester,
        sample: true,
        platform: const AndroidCapabilities(),
      );
      await _code(tester, 's1');
      await _tap(tester, SemanticsIds.cardsBackButton);
      expect(open.brightness.calls, ['setMax', 'restore']);
    });

    testWidgets('another tab dims it, and coming back raises it again', (
      tester,
    ) async {
      final brightness = FakeScreenBrightness();
      await pumpApp(
        tester,
        FakeAuthRepository()..restored = fakeSession(),
        cards: FakeCardsRepository([_card('a', 'Alfamart')]),
        brightness: brightness,
        platform: const AndroidCapabilities(),
      );
      await _tap(tester, SemanticsIds.navWalletTab);
      await _tap(tester, SemanticsIds.walletKindsButton);
      await _tap(tester, '${SemanticsIds.walletKindsButton}.other');
      const card = '${SemanticsIds.walletMemberItem}.a';
      await _tap(tester, card);
      await _tap(tester, card);
      expect(brightness.calls, ['setMax']);

      await _tap(tester, SemanticsIds.navHomeTab);
      expect(brightness.calls, ['setMax', 'restore']);
      await _tap(tester, SemanticsIds.navWalletTab);
      expect(brightness.calls, ['setMax', 'restore', 'setMax']);
    });

    testWidgets('the PWA only shows a hint and never calls the platform', (
      tester,
    ) async {
      final open = await _cards(
        tester,
        sample: true,
        platform: const WebCapabilities(),
      );
      await _code(tester, 's1');
      expect(
        find.text('Naikkan kecerahan layar agar kode mudah dipindai.'),
        findsOneWidget,
      );
      await _tap(tester, SemanticsIds.cardDetailDoneButton);
      expect(open.brightness.calls, isEmpty);
    });
  });

  group('S62 form', () {
    Future<_Open> form(WidgetTester tester, {FakeCardsRepository? repo}) async {
      final open = await _cards(tester, repo: repo);
      await _tap(tester, SemanticsIds.cardsEmptyAddButton);
      return open;
    }

    Future<void> fill(WidgetTester tester, {String number = '123456'}) async {
      await enter(tester, SemanticsIds.cardFormNameInput, 'Kopi Tetangga');
      await enter(tester, SemanticsIds.cardFormNumberInput, number);
    }

    testWidgets('the preview follows the name and number', (tester) async {
      await form(tester);
      expect(
        find.descendant(
          of: byId(SemanticsIds.cardFormPreviewImage),
          matching: find.text('Nama kartu'),
        ),
        findsOneWidget,
      );
      await enter(tester, SemanticsIds.cardFormNameInput, 'Kopi');
      await enter(tester, SemanticsIds.cardFormNumberInput, '99887766');
      await tester.pumpAndSettle();
      expect(textIn(SemanticsIds.cardFormPreviewImage, 'Kopi'), findsOneWidget);
      expect(
        find.descendant(
          of: byId(SemanticsIds.cardFormPreviewImage),
          matching: find.textContaining('7766'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the design tiles are gone and QR is offered', (tester) async {
      await form(tester);
      expect(find.text('Desain'), findsNothing);
      expect(byId('${SemanticsIds.cardFormFormatItem}.qr'), findsOneWidget);
    });

    testWidgets('a new card can be saved as QR', (tester) async {
      final open = await form(tester);
      await enter(tester, SemanticsIds.cardFormNameInput, 'Bioskop');
      await enter(tester, SemanticsIds.cardFormNumberInput, 'https://x.id/a');
      await _tap(tester, '${SemanticsIds.cardFormFormatItem}.qr');
      await _tap(tester, SemanticsIds.cardFormSaveButton);
      expect((await open.repo.list()).single.format, CodeFormat.qr);
    });

    testWidgets('QR refuses a number with letters outside ASCII', (
      tester,
    ) async {
      final open = await form(tester);
      await enter(tester, SemanticsIds.cardFormNameInput, 'Bioskop');
      await enter(tester, SemanticsIds.cardFormNumberInput, 'café');
      await _tap(tester, '${SemanticsIds.cardFormFormatItem}.qr');
      await _tap(tester, SemanticsIds.cardFormSaveButton);
      expect(open.repo.calls, isNot(contains('create')));
    });

    testWidgets('an empty form shows what is required', (tester) async {
      final open = await form(tester);
      await _tap(tester, SemanticsIds.cardFormSaveButton);
      expect(find.text('Wajib diisi.'), findsNWidgets(2));
      expect(find.text('Kartu baru'), findsOneWidget);
      expect(open.repo.calls, isNot(contains('create')));
    });

    testWidgets('EAN13 checks the last digit', (tester) async {
      await form(tester);
      await enter(tester, SemanticsIds.cardFormNameInput, 'Toko');
      await _tap(tester, '${SemanticsIds.cardFormFormatItem}.ean13');
      await enter(tester, SemanticsIds.cardFormNumberInput, '4006381333932');
      await _tap(tester, SemanticsIds.cardFormSaveButton);
      expect(
        find.text('Angka terakhir tidak cocok. Periksa nomornya.'),
        findsOneWidget,
      );
      await enter(tester, SemanticsIds.cardFormNumberInput, '4006381333931');
      await tester.pumpAndSettle();
      expect(
        find.text('Angka terakhir tidak cocok. Periksa nomornya.'),
        findsNothing,
      );
    });

    testWidgets('Code39 refuses lower case', (tester) async {
      await form(tester);
      await enter(tester, SemanticsIds.cardFormNameInput, 'Toko');
      await _tap(tester, '${SemanticsIds.cardFormFormatItem}.code39');
      await enter(tester, SemanticsIds.cardFormNumberInput, 'abc');
      await _tap(tester, SemanticsIds.cardFormSaveButton);
      expect(
        find.text('Ada karakter yang tidak bisa digambar format ini.'),
        findsOneWidget,
      );
    });

    testWidgets('a name over 60 characters and a note over 140 are refused', (
      tester,
    ) async {
      await form(tester);
      await enter(tester, SemanticsIds.cardFormNameInput, 'x' * 61);
      await enter(tester, SemanticsIds.cardFormNumberInput, '1');
      await enter(tester, SemanticsIds.cardFormNoteInput, 'y' * 141);
      await _tap(tester, SemanticsIds.cardFormSaveButton);
      expect(find.text('Maksimal 60 karakter.'), findsOneWidget);
      expect(find.text('Maksimal 140 karakter.'), findsOneWidget);
    });

    testWidgets('saves to the API with the chosen colour and format', (
      tester,
    ) async {
      final open = await form(tester);
      await enter(tester, SemanticsIds.cardFormNameInput, '  Kopi Tetangga ');
      await enter(tester, SemanticsIds.cardFormNumberInput, ' 123456 ');
      await enter(tester, SemanticsIds.cardFormNoteInput, 'Stempel');
      await _tap(tester, '${SemanticsIds.cardFormColorItem}.6');
      await _tap(tester, '${SemanticsIds.cardFormFormatItem}.code39');
      await _tap(tester, SemanticsIds.cardFormSaveButton);

      final card = (await open.repo.list()).single;
      expect(card.name, 'Kopi Tetangga');
      expect(card.number, '123456');
      expect(card.note, 'Stempel');
      expect(card.color, colorOfHex(cardPalette[6]));
      expect(card.format, CodeFormat.code39);
      expect(byId('${SemanticsIds.cardsCardItem}.${card.id}'), findsOneWidget);
      expect(byId(SemanticsIds.cardsEmptyText), findsNothing);
    });

    testWidgets(
      'a server field error shows under the field until it is edited',
      (tester) async {
        final repo = FakeCardsRepository()
          ..failures['create'] = problemError(
            400,
            'VALIDATION_FAILED',
            errors: [
              {'field': 'cardNumber', 'code': 'INVALID'},
            ],
          );
        await form(tester, repo: repo);
        await fill(tester);
        await _tap(tester, SemanticsIds.cardFormSaveButton);

        expect(
          find.text('Nomor ini tidak cocok dengan format kode. Periksa lagi.'),
          findsOneWidget,
        );
        expect(find.text('Kartu baru'), findsOneWidget);

        await enter(tester, SemanticsIds.cardFormNumberInput, '1234567');
        await tester.pumpAndSettle();
        expect(
          find.text('Nomor ini tidak cocok dengan format kode. Periksa lagi.'),
          findsNothing,
        );
      },
    );

    testWidgets('the card limit says what to do', (tester) async {
      final repo = FakeCardsRepository()
        ..failures['create'] = problemError(409, 'LIMIT_REACHED');
      await form(tester, repo: repo);
      await fill(tester);
      await _tap(tester, SemanticsIds.cardFormSaveButton);

      expect(
        textIn(
          SemanticsIds.cardFormErrorText,
          'Batas kartu tercapai. Hapus kartu yang tidak dipakai, lalu simpan lagi.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('offline: a message, and saving works again once connected', (
      tester,
    ) async {
      final repo = FakeCardsRepository()..failures['create'] = _offline();
      await form(tester, repo: repo);
      await fill(tester);
      await _tap(tester, SemanticsIds.cardFormSaveButton);
      expect(
        find.text('Tidak ada koneksi. Sambungkan internet, lalu coba lagi.'),
        findsOneWidget,
      );

      repo.failures.remove('create');
      await _tap(tester, SemanticsIds.cardFormSaveButton);
      expect(await repo.list(), hasLength(1));
      expect(byId(SemanticsIds.cardFormSaveButton), findsNothing);
    });

    testWidgets('a second tap while saving sends nothing more', (tester) async {
      final repo = FakeCardsRepository();
      await form(tester, repo: repo);
      await fill(tester);
      repo.gate = Completer();
      await tester.ensureVisible(byId(SemanticsIds.cardFormSaveButton));
      await tester.tap(byId(SemanticsIds.cardFormSaveButton));
      await tester.pump();
      await tester.tap(
        byId(SemanticsIds.cardFormSaveButton),
        warnIfMissed: false,
      );
      await tester.pump();

      expect(find.byType(KnotLoader), findsOneWidget);
      expect(repo.calls.where((c) => c == 'create'), hasLength(1));

      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(await repo.list(), hasLength(1));
    });

    testWidgets('editing a card swaps the sheet for the form, prefilled', (
      tester,
    ) async {
      final repo = FakeCardsRepository([
        _card('a', 'Alfamart', number: '880122764821', note: 'Member'),
      ]);
      await _cards(tester, repo: repo);
      await _tap(tester, _item('a'));
      await _tap(tester, SemanticsIds.cardDetailEditButton);

      expect(find.text('Ubah kartu'), findsOneWidget);
      expect(find.text('Alfamart'), findsWidgets);
      expect(find.text('880122764821'), findsOneWidget);

      await enter(tester, SemanticsIds.cardFormNameInput, 'Alfamidi');
      await _tap(tester, SemanticsIds.cardFormSaveButton);

      expect(repo.calls, contains('update:a'));
      expect((await repo.list()).single.name, 'Alfamidi');
      expect(reachable(SemanticsIds.cardDetailDoneButton), findsOne);
      expect(find.text('Alfamidi'), findsWidgets);
    });

    testWidgets('one swipe on the edit form leads back to the cards', (
      tester,
    ) async {
      await _cards(tester, repo: FakeCardsRepository([_card('a', 'Alfamart')]));
      await _tap(tester, _item('a'));
      await _tap(tester, SemanticsIds.cardDetailEditButton);
      await tester.fling(find.text('Ubah kartu'), const Offset(0, 500), 2000);
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsNothing);
      // The cards are there and work again.
      await _tap(tester, _item('a'));
      expect(reachable(SemanticsIds.cardDetailDoneButton), findsOne);
    });

    testWidgets('editing a card from another client keeps its QR format', (
      tester,
    ) async {
      final repo = FakeCardsRepository([
        _card('q', 'Bioskop', number: 'M-1', format: CodeFormat.qr),
      ]);
      await _cards(tester, repo: repo);
      await _tap(tester, _item('q'));
      await _tap(tester, SemanticsIds.cardDetailEditButton);
      expect(byId('${SemanticsIds.cardFormFormatItem}.qr'), findsOneWidget);
    });
  });

  group('layout', () {
    testWidgets('large text on a small phone does not overflow', (
      tester,
    ) async {
      _small(tester);
      await _cards(tester, sample: true);
      expect(byId(_item('s5')), findsOneWidget);
      await _code(tester, 's5');
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
      await _tap(tester, SemanticsIds.cardDetailFullButton);
      expect(byId(SemanticsIds.cardCodeImage), findsOneWidget);
      await _tap(tester, SemanticsIds.cardCodeCloseButton);
      await _tap(tester, SemanticsIds.cardDetailDoneButton);
      await _tap(tester, SemanticsIds.cardsAddButton);
      expect(byId(SemanticsIds.cardFormSaveButton), findsOneWidget);
    });

    testWidgets('a QR code on a small phone does not overflow', (tester) async {
      _small(tester);
      await _cards(
        tester,
        repo: FakeCardsRepository([
          _card('q', 'Bioskop', number: 'M' * 64, format: CodeFormat.qr),
        ]),
      );
      await _code(tester, 'q');
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
      await _tap(tester, SemanticsIds.cardDetailFullButton);
      expect(byId(SemanticsIds.cardCodeImage), findsOneWidget);
      await _tap(tester, SemanticsIds.cardCodeCloseButton);
    });

    testWidgets('dark mode builds all three screens', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await _cards(tester, sample: true);
      await _code(tester, 's2');
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
      await _tap(tester, SemanticsIds.cardDetailFullButton);
      expect(byId(SemanticsIds.cardCodeImage), findsOneWidget);
      await _tap(tester, SemanticsIds.cardCodeCloseButton);
      await _tap(tester, SemanticsIds.cardDetailDoneButton);
      await _tap(tester, SemanticsIds.cardsAddButton);
      expect(find.text('Kartu baru'), findsOneWidget);
    });
  });
}
