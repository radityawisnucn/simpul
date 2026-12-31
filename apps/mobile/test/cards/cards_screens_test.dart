import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/platform_capabilities.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/cards/domain/member_card.dart';
import 'package:simpul/features/cards/presentation/cards_screen.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_cards_cache.dart';
import '../support/fake_cards_repository.dart';
import '../support/fake_screen_brightness.dart';
import '../support/pump_app.dart';

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

String _item(String id) => '${SemanticsIds.cardsCardItem}.$id';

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

DioException _offline() => DioException.connectionError(
  requestOptions: RequestOptions(path: '/cards'),
  reason: 'no network',
);

typedef _Open = ({
  ProviderContainer container,
  FakeCardsRepository repo,
  FakeScreenBrightness brightness,
});

/// Signed in, on the cards list pushed over Home. With [sample] the demo
/// sample in memory; otherwise the server (the fake [repo]).
Future<_Open> _cards(
  WidgetTester tester, {
  bool sample = false,
  FakeCardsRepository? repo,
  FakeCardsCache? cache,
  Locale locale = const Locale('id'),
  PlatformCapabilities? platform,
}) async {
  final api = repo ?? FakeCardsRepository();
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
  if (sample) container.read(sampleDataProvider.notifier).use();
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
      expect(find.text('Belum ada kartu.'), findsOneWidget);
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
    testWidgets('shows the code, the number and closes with Selesai', (
      tester,
    ) async {
      await _cards(tester, sample: true);
      await _tap(tester, _item('s1'));

      expect(find.text('Alfamart'), findsWidgets);
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
      expect(
        textIn(SemanticsIds.cardDetailNumberText, '8801 2276 4821'),
        findsOneWidget,
      );
      await _tap(tester, SemanticsIds.cardDetailDoneButton);
      expect(byId(_item('s1')), findsOneWidget);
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
      await _tap(tester, _item('q'));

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
      await _tap(tester, _item('x'));
      expect(byId(SemanticsIds.cardDetailCodeUnavailableText), findsOneWidget);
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
      await _tap(tester, SemanticsIds.cardDetailBackButton);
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
      expect(find.text('Hapus kartu ini?'), findsOneWidget);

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
      expect(byId(SemanticsIds.cardDetailDoneButton), findsOneWidget);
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
      await _tap(tester, _item('s1'));
      await _tap(tester, SemanticsIds.cardDetailMenuButton);
      await tester.tap(byId(SemanticsIds.cardDetailCopyItem));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(copied, ['880122764821']);
      expect(find.text('Nomor disalin.'), findsOneWidget);
    });

    testWidgets('an unknown card id goes back to the list', (tester) async {
      final open = await _cards(tester, sample: true);
      open.container.read(routerProvider).go('/cards/nope');
      await tester.pumpAndSettle();
      expect(byId(_item('s1')), findsOneWidget);
    });

    testWidgets('a Code39 card draws too', (tester) async {
      await _cards(tester, sample: true);
      await _tap(tester, _item('s4'));
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
      expect(
        textIn(SemanticsIds.cardDetailNumberText, 'GYM-0264'),
        findsOneWidget,
      );
    });
  });

  group('FR-CRD-04 brightness', () {
    testWidgets('Android raises it on open and restores it on leave', (
      tester,
    ) async {
      final open = await _cards(
        tester,
        sample: true,
        platform: const AndroidCapabilities(),
      );
      await _tap(tester, _item('s1'));
      expect(open.brightness.calls, ['setMax']);
      expect(
        find.text('Kecerahan layar dinaikkan selama kartu ini terbuka.'),
        findsOneWidget,
      );

      await _tap(tester, SemanticsIds.cardDetailDoneButton);
      expect(open.brightness.calls, ['setMax', 'restore']);
    });

    testWidgets('the PWA only shows a hint and never calls the platform', (
      tester,
    ) async {
      final open = await _cards(
        tester,
        sample: true,
        platform: const WebCapabilities(),
      );
      await _tap(tester, _item('s1'));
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

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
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
      await _tap(tester, SemanticsIds.cardDetailMenuButton);
      await _tap(tester, SemanticsIds.cardDetailEditItem);

      expect(find.text('Ubah kartu'), findsOneWidget);
      expect(find.text('Alfamart'), findsWidgets);
      expect(find.text('880122764821'), findsOneWidget);

      await enter(tester, SemanticsIds.cardFormNameInput, 'Alfamidi');
      await _tap(tester, SemanticsIds.cardFormSaveButton);

      expect(repo.calls, contains('update:a'));
      expect((await repo.list()).single.name, 'Alfamidi');
      expect(byId(SemanticsIds.cardDetailDoneButton), findsOneWidget);
      expect(find.text('Alfamidi'), findsWidgets);
    });

    testWidgets('one swipe on the edit form leads back to the cards', (
      tester,
    ) async {
      await _cards(tester, repo: FakeCardsRepository([_card('a', 'Alfamart')]));
      await _tap(tester, _item('a'));
      await _tap(tester, SemanticsIds.cardDetailMenuButton);
      await _tap(tester, SemanticsIds.cardDetailEditItem);
      await tester.fling(find.text('Ubah kartu'), const Offset(0, 500), 2000);
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsNothing);
      // The cards are there and work again.
      await _tap(tester, _item('a'));
      expect(byId(SemanticsIds.cardDetailDoneButton), findsOneWidget);
    });

    testWidgets('editing a card from another client keeps its QR format', (
      tester,
    ) async {
      final repo = FakeCardsRepository([
        _card('q', 'Bioskop', number: 'M-1', format: CodeFormat.qr),
      ]);
      await _cards(tester, repo: repo);
      await _tap(tester, _item('q'));
      await _tap(tester, SemanticsIds.cardDetailMenuButton);
      await _tap(tester, SemanticsIds.cardDetailEditItem);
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
      await _tap(tester, _item('s5'));
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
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
      await _tap(tester, _item('q'));
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
    });

    testWidgets('dark mode builds all three screens', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await _cards(tester, sample: true);
      await _tap(tester, _item('s2'));
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
      await _tap(tester, SemanticsIds.cardDetailDoneButton);
      await _tap(tester, SemanticsIds.cardsAddButton);
      expect(find.text('Kartu baru'), findsOneWidget);
    });
  });
}
