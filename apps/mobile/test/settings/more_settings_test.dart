import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

Future<void> _more(
  WidgetTester tester, {
  String name = 'Rani',
  bool isDemo = false,
}) async {
  await pumpApp(
    tester,
    FakeAuthRepository()
      ..restored = fakeSession(displayName: name, isDemo: isDemo),
    overrides: [moneyViewProvider.overrideWithValue(sampleMoneyView)],
  );
  await _tap(tester, SemanticsIds.homeAvatarButton);
}

const _notice = 'Simpul bukan bank dan tidak memindahkan uangmu.';

void main() {
  testWidgets('More shows the profile, the wallet count and the notice', (
    tester,
  ) async {
    await _more(tester);

    expect(find.text('Lainnya'), findsOneWidget);
    expect(find.text('R'), findsOneWidget);
    expect(find.text('Rani'), findsOneWidget);
    expect(find.text('a@example.com'), findsOneWidget);
    expect(textIn(SemanticsIds.moreWalletButton, '3'), findsOneWidget);
    expect(find.text(_notice), findsOneWidget);
  });

  testWidgets('More rows lead to their screens', (tester) async {
    await _more(tester);

    await _tap(tester, SemanticsIds.moreBillsButton);
    expect(find.text('Tagihan dan rutin'), findsOneWidget);
    expect(byId(SemanticsIds.comingSoonText), findsOneWidget);
    await _tap(tester, SemanticsIds.comingSoonBackButton);

    await _tap(tester, SemanticsIds.moreCardsButton);
    expect(find.text('Kartu member'), findsOneWidget);
    expect(byId(SemanticsIds.comingSoonText), findsOneWidget);
    await _tap(tester, SemanticsIds.comingSoonBackButton);

    await _tap(tester, SemanticsIds.moreWalletButton);
    expect(byId(SemanticsIds.walletTotalText), findsOneWidget);
  });

  testWidgets('Settings groups the rows that work', (tester) async {
    await _more(tester);
    await _tap(tester, SemanticsIds.moreSettingsButton);

    for (final text in [
      'Pengaturan',
      'Kamu',
      'Profil',
      'Rani',
      'Data',
      'Ubah kata sandi',
      'Keluar',
      'Hapus akun',
      'Pencatat keuangan pribadi. Bukan bank. Tidak ada uang yang berpindah.',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Bahasa'), findsNothing);
  });

  testWidgets('a demo user cannot reach the password screen', (tester) async {
    await _more(tester, isDemo: true);
    await _tap(tester, SemanticsIds.moreSettingsButton);

    expect(byId(SemanticsIds.settingsPasswordButton), findsNothing);
    expect(byId(SemanticsIds.homeDeleteAccountButton), findsNothing);
    ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(routerProvider).go('/settings/password');
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.homeNewPasswordInput), findsNothing);
    expect(byId(SemanticsIds.homeLogoutButton), findsOneWidget);
  });

  testWidgets('the password screen has the mockup copy and goes back', (
    tester,
  ) async {
    await _more(tester);
    await _tap(tester, SemanticsIds.moreSettingsButton);
    await _tap(tester, SemanticsIds.settingsPasswordButton);

    for (final text in [
      'Ubah kata sandi',
      'Akun Google tanpa sandi cukup isi sandi baru.',
      'Sandi lama',
      'Sandi baru',
      'Simpan sandi',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }

    await _tap(tester, SemanticsIds.settingsPasswordBackButton);
    expect(byId(SemanticsIds.homeLogoutButton), findsOneWidget);
  });

  testWidgets('large text on a small phone does not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _more(tester, name: 'Rani Wulandari Kusumaningrum Hadiprasetyo');
    await _tap(tester, SemanticsIds.moreSettingsButton);
    await _tap(tester, SemanticsIds.settingsPasswordButton);
    await _tap(tester, SemanticsIds.homeSetPasswordButton);
    await _tap(tester, SemanticsIds.settingsPasswordBackButton);
    await _tap(tester, SemanticsIds.homeDeleteAccountButton);
    expect(byId(SemanticsIds.homeDeletePasswordInput), findsOneWidget);
  });

  testWidgets('dark mode builds', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await _more(tester);
    await _tap(tester, SemanticsIds.moreSettingsButton);
    await _tap(tester, SemanticsIds.settingsPasswordButton);
    expect(byId(SemanticsIds.homeNewPasswordInput), findsOneWidget);
  });
}
