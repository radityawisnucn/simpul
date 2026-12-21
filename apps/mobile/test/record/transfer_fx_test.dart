import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/fx/data/fx_repository.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/wealth/domain/asset.dart' show FxStamp;

import '../support/fake_auth_repository.dart';
import '../support/fake_fx_repository.dart';
import '../support/pump_app.dart';
import 'record_robot.dart';

/// The transfer form on the sample, with the Wallet in dollars (s4) as the
/// target. The sample rate is Rp 16.250.
Future<ProviderContainer> _transfer(
  WidgetTester tester, {
  FxRepository? fx,
}) async {
  await pumpApp(tester, FakeAuthRepository()..restored = fakeSession(), fx: fx);
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  container.read(sampleDataProvider.notifier).use();
  await tester.pumpAndSettle();
  await tapId(tester, SemanticsIds.navAddButton);
  await tapId(tester, '${SemanticsIds.addKindItem}.transfer');
  await tapId(tester, SemanticsIds.transferToAccountButton);
  await tapId(tester, '${SemanticsIds.addAccountOption}.s4');
  return container;
}

bool _canReview(WidgetTester tester) =>
    tester
        .widget<FilledButton>(
          find.descendant(
            of: byId(SemanticsIds.transferReviewButton),
            matching: find.byType(FilledButton),
          ),
        )
        .onPressed !=
    null;

void main() {
  testWidgets('a Wallet in dollars shows a second amount pre-filled', (
    tester,
  ) async {
    await _transfer(tester);
    await type(tester, '325 000');

    expect(
      textIn(SemanticsIds.transferAmountOutButton, 'Rp 325.000'),
      findsOneWidget,
    );
    expect(
      textIn(SemanticsIds.transferAmountInButton, r'US$20,00'),
      findsOneWidget,
    );
    expect(
      textIn(SemanticsIds.transferRateText, 'Kursmu: 1 USD = Rp 16.250'),
      findsOneWidget,
    );
    expect(
      textIn(
        SemanticsIds.transferReferenceRateText,
        'Kurs acuan 7 Des: 1 USD = Rp 16.250',
      ),
      findsOneWidget,
    );
    expect(byId(SemanticsIds.transferDeviationText), findsNothing);
    expect(_canReview(tester), isTrue);
  });

  testWidgets('typing the amount received replaces the pre-fill', (
    tester,
  ) async {
    await _transfer(tester);
    await type(tester, '325 000');
    await tapId(tester, SemanticsIds.transferAmountInButton);
    await type(tester, '2 100');
    expect(
      textIn(SemanticsIds.transferAmountInButton, r'US$21,00'),
      findsOneWidget,
    );

    // Changing what is sent leaves what the user typed alone.
    await tapId(tester, SemanticsIds.transferAmountOutButton);
    await tapId(tester, '${SemanticsIds.addKeyItem}.back');
    expect(
      textIn(SemanticsIds.transferAmountOutButton, 'Rp 32.500'),
      findsOneWidget,
    );
    expect(
      textIn(SemanticsIds.transferAmountInButton, r'US$21,00'),
      findsOneWidget,
    );

    await tapId(tester, SemanticsIds.transferUseReferenceButton);
    expect(
      textIn(SemanticsIds.transferAmountInButton, r'US$2,00'),
      findsOneWidget,
    );
    expect(byId(SemanticsIds.transferUseReferenceButton), findsNothing);
  });

  testWidgets('a rate more than 5% off warns and review stays open', (
    tester,
  ) async {
    await _transfer(tester);
    await type(tester, '325 000');
    await tapId(tester, SemanticsIds.transferAmountInButton);
    await type(tester, '2 200');

    expect(
      textIn(
        SemanticsIds.transferDeviationText,
        'Kurs ini berbeda lebih dari 5% dari kurs acuan. Cek lagi kedua jumlahnya.',
      ),
      findsOneWidget,
    );
    expect(_canReview(tester), isTrue);
  });

  testWidgets('the review shows both amounts, then both move', (tester) async {
    final container = await _transfer(tester);
    await type(tester, '325 000');
    await tapId(tester, SemanticsIds.transferReviewButton);

    expect(find.text('Kamu terima US\$20,00'), findsOneWidget);
    expect(find.text('US\$270,00 sesudah'), findsOneWidget);
    expect(container.read(journalProvider), isEmpty);
    await tapId(tester, SemanticsIds.transferConfirmButton);

    final view = container.read(moneyViewProvider);
    expect(view.wallets.last.balanceMinor, 27000);
    expect(view.wallets.first.pockets.first.balanceMinor, 925000);
    expect(
      find.text('Transfer disimpan: Rp 325.000 jadi US\$20,00'),
      findsOneWidget,
    );
  });

  testWidgets('with no rate stored the amount received is typed by hand', (
    tester,
  ) async {
    await _transfer(tester, fx: FakeFxRepository(null));
    await type(tester, '325 000');

    expect(
      textIn(
        SemanticsIds.transferHintText,
        'Kurs acuan belum tersimpan. Ketik jumlah yang kamu terima.',
      ),
      findsOneWidget,
    );
    expect(_canReview(tester), isFalse);
    expect(byId(SemanticsIds.transferReferenceRateText), findsNothing);

    await tapId(tester, SemanticsIds.transferAmountInButton);
    await type(tester, '2 000');
    expect(_canReview(tester), isTrue);
  });

  testWidgets('an old reference rate says so in words', (tester) async {
    await _transfer(
      tester,
      fx: FakeFxRepository(
        FxStamp(rate: '16250', rateDate: DateTime(2026, 12, 1), stale: true),
      ),
    );
    await type(tester, '325 000');

    expect(
      textIn(
        SemanticsIds.transferRateStaleText,
        'Kurs acuan dari 1 Des, lebih dari 4 hari lalu.',
      ),
      findsOneWidget,
    );
  });
}
