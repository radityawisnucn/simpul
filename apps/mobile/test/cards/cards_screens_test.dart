import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/cards/domain/member_card.dart';
import 'package:simpul/features/cards/presentation/cards_controller.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

String _item(String id) => '${SemanticsIds.cardsCardItem}.$id';

/// Signed in, on the cards list pushed over Home.
Future<ProviderContainer> _cards(
  WidgetTester tester, {
  bool sample = true,
  Locale locale = const Locale('id'),
}) async {
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    locale: locale,
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  if (sample) container.read(sampleDataProvider.notifier).use();
  container.read(routerProvider).push('/cards');
  await tester.pumpAndSettle();
  return container;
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
    testWidgets('lists every card, favourites first, with masked numbers', (
      tester,
    ) async {
      await _cards(tester);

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
      // Favourites carry a star.
      expect(
        find.descendant(
          of: byId(_item('s1')),
          matching: find.textContaining('★'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: byId(_item('s3')),
          matching: find.textContaining('★'),
        ),
        findsNothing,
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

    testWidgets('a normal user sees an empty state with an add action', (
      tester,
    ) async {
      await _cards(tester, sample: false);

      expect(byId(SemanticsIds.cardsEmptyText), findsOneWidget);
      expect(find.text('Belum ada kartu.'), findsOneWidget);
      expect(byId(SemanticsIds.cardsAddButton), findsNothing);
      expect(
        find.text('Bisa dibuka tanpa internet. Favorit di atas.'),
        findsNothing,
      );
      await _tap(tester, SemanticsIds.cardsEmptyAddButton);
      expect(find.text('Kartu baru'), findsOneWidget);
    });

    testWidgets('the plus button opens the form, back returns', (tester) async {
      await _cards(tester);
      await _tap(tester, SemanticsIds.cardsAddButton);
      expect(find.text('Kartu baru'), findsOneWidget);
      await _tap(tester, SemanticsIds.cardFormCloseButton);
      expect(byId(_item('s1')), findsOneWidget);
      await _tap(tester, SemanticsIds.cardsBackButton);
      expect(byId(_item('s1')), findsNothing);
    });

    testWidgets('English strings', (tester) async {
      await _cards(tester, locale: const Locale('en'));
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
      await _cards(tester);
      await _tap(tester, _item('s1'));

      expect(find.text('Alfamart'), findsWidgets);
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
      expect(
        textIn(SemanticsIds.cardDetailNumberText, '8801 2276 4821'),
        findsOneWidget,
      );
      expect(
        find.text('Naikkan kecerahan layar agar kode mudah dipindai.'),
        findsOneWidget,
      );
      await _tap(tester, SemanticsIds.cardDetailDoneButton);
      expect(byId(_item('s1')), findsOneWidget);
    });

    testWidgets('the menu removes a favourite and the card moves down', (
      tester,
    ) async {
      final c = await _cards(tester);
      await _tap(tester, _item('s1'));
      await _tap(tester, SemanticsIds.cardDetailMenuButton);
      expect(find.text('Hapus dari favorit'), findsOneWidget);
      await _tap(tester, SemanticsIds.cardDetailFavoriteItem);

      expect(c.read(cardsProvider).first.name, 'Indomaret');
      await _tap(tester, SemanticsIds.cardDetailBackButton);
      expect(
        tester.getTopLeft(byId(_item('s1'))).dy,
        greaterThan(tester.getTopLeft(byId(_item('s2'))).dy),
      );
    });

    testWidgets('delete asks first, then goes back to the list', (
      tester,
    ) async {
      final c = await _cards(tester);
      await _tap(tester, _item('s4'));
      await _tap(tester, SemanticsIds.cardDetailMenuButton);
      await _tap(tester, SemanticsIds.cardDetailDeleteItem);
      expect(find.text('Hapus kartu ini?'), findsOneWidget);

      await _tap(tester, SemanticsIds.cardDetailDeleteCancelButton);
      expect(c.read(cardsProvider), hasLength(5));

      await _tap(tester, SemanticsIds.cardDetailMenuButton);
      await _tap(tester, SemanticsIds.cardDetailDeleteItem);
      await _tap(tester, SemanticsIds.cardDetailDeleteConfirmButton);
      expect(c.read(cardsProvider), hasLength(4));
      expect(byId(_item('s4')), findsNothing);
      expect(byId(_item('s1')), findsOneWidget);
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
      await _cards(tester);
      await _tap(tester, _item('s1'));
      await _tap(tester, SemanticsIds.cardDetailMenuButton);
      await tester.tap(byId(SemanticsIds.cardDetailCopyItem));
      // Not settled: the snack bar goes away on its own.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(copied, ['880122764821']);
      expect(find.text('Nomor disalin.'), findsOneWidget);
    });

    testWidgets('an unknown card id goes back to the list', (tester) async {
      final c = await _cards(tester);
      c.read(routerProvider).go('/cards/nope');
      await tester.pumpAndSettle();
      expect(byId(_item('s1')), findsOneWidget);
    });

    testWidgets('a Code39 card draws too', (tester) async {
      await _cards(tester);
      await _tap(tester, _item('s4'));
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
      expect(
        textIn(SemanticsIds.cardDetailNumberText, 'GYM-0264'),
        findsOneWidget,
      );
    });
  });

  group('S62 form', () {
    Future<ProviderContainer> form(WidgetTester tester) async {
      final c = await _cards(tester, sample: false);
      await _tap(tester, SemanticsIds.cardsEmptyAddButton);
      return c;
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

    testWidgets('an empty form shows what is required', (tester) async {
      await form(tester);
      await _tap(tester, SemanticsIds.cardFormSaveButton);
      expect(find.text('Wajib diisi.'), findsNWidgets(2));
      expect(find.text('Kartu baru'), findsOneWidget);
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

    testWidgets('saves with the chosen design, colour and format', (
      tester,
    ) async {
      final c = await form(tester);
      await enter(tester, SemanticsIds.cardFormNameInput, '  Kopi Tetangga ');
      await enter(tester, SemanticsIds.cardFormNumberInput, ' 123456 ');
      await enter(tester, SemanticsIds.cardFormNoteInput, 'Stempel');
      await _tap(tester, '${SemanticsIds.cardFormDesignItem}.waves');
      await _tap(tester, '${SemanticsIds.cardFormColorItem}.6');
      await _tap(tester, '${SemanticsIds.cardFormFormatItem}.code39');
      await _tap(tester, SemanticsIds.cardFormSaveButton);

      final card = c.read(cardsProvider).single;
      expect(card.name, 'Kopi Tetangga');
      expect(card.number, '123456');
      expect(card.note, 'Stempel');
      expect(card.design, CardDesign.waves);
      expect(card.colorIndex, 6);
      expect(card.format, CodeFormat.code39);
      // Back on the list, which now has the card.
      expect(byId('${SemanticsIds.cardsCardItem}.${card.id}'), findsOneWidget);
      expect(byId(SemanticsIds.cardsEmptyText), findsNothing);
    });

    testWidgets('at 50 cards the form says so', (tester) async {
      final c = await form(tester);
      for (var i = 0; i < maxCards; i++) {
        c
            .read(cardsProvider.notifier)
            .add(
              name: 'C$i',
              number: '1',
              format: CodeFormat.code128,
              colorIndex: 0,
              design: CardDesign.plain,
            );
      }
      await enter(tester, SemanticsIds.cardFormNameInput, 'One more');
      await enter(tester, SemanticsIds.cardFormNumberInput, '123');
      await _tap(tester, SemanticsIds.cardFormSaveButton);
      expect(find.text('Maksimal 50 kartu.'), findsOneWidget);
    });
  });

  group('layout', () {
    testWidgets('large text on a small phone does not overflow', (
      tester,
    ) async {
      _small(tester);
      await _cards(tester);
      expect(byId(_item('s5')), findsOneWidget);
      await _tap(tester, _item('s5'));
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
      await _tap(tester, SemanticsIds.cardDetailDoneButton);
      await _tap(tester, SemanticsIds.cardsAddButton);
      expect(byId(SemanticsIds.cardFormSaveButton), findsOneWidget);
    });

    testWidgets('dark mode builds all three screens', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await _cards(tester);
      await _tap(tester, _item('s2'));
      expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
      await _tap(tester, SemanticsIds.cardDetailDoneButton);
      await _tap(tester, SemanticsIds.cardsAddButton);
      expect(find.text('Kartu baru'), findsOneWidget);
    });
  });
}
