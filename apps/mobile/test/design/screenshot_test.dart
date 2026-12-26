// Renders the entry screens at the mockup size for side-by-side comparison
// (ADR-0022). Opt-in, because fonts render differently per platform:
//   flutter test --update-goldens --dart-define=SHOTS=true test/design/screenshot_test.dart
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul/app/router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul/features/auth/presentation/session_controller.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';
import 'package:simpul/features/tour/presentation/tour_controller.dart';
import 'package:simpul/features/setup/presentation/setup_controller.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

const _enabled = bool.fromEnvironment('SHOTS');

/// A restore that never finishes keeps the splash on screen.
class _NeverRestores extends FakeAuthRepository {
  @override
  Future<AuthSession?> restore() => Completer<AuthSession?>().future;
}

Future<void> _loadFonts() async {
  Future<ByteData> file(String path) async =>
      ByteData.sublistView(await File(path).readAsBytes());

  final text = FontLoader('PlusJakartaSans');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    text.addFont(file('assets/fonts/PlusJakartaSans-$weight.ttf'));
  }
  await text.load();
  final sdk = Platform.environment['FLUTTER_ROOT']!;
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      file('$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'),
    );
  await icons.load();
}

/// The sample data of the mockups.
SetupDraft _sample(SetupDraft d) {
  SetupWallet wallet(
    String id,
    String code,
    String institution,
    String name,
    int balance, {
    List<SetupPocket> pockets = const [],
  }) => SetupWallet(
    id: id,
    name: name,
    institutionCode: code,
    institutionName: institution,
    type: code == 'gopay' ? WalletType.ewallet : WalletType.bank,
    currency: 'IDR',
    budgeted: true,
    balanceMinor: balance,
    pockets: pockets,
  );
  SetupBudget budget(String id, String name, int amount) => SetupBudget(
    id: id,
    leafId: 'p1',
    name: name,
    kind: BudgetKind.limit,
    amountMinor: amount,
  );
  return d
      .saveWallet(
        wallet(
          'w1',
          'jago',
          'Jago',
          'Utama',
          3250000,
          pockets: const [
            SetupPocket(id: 'p1', name: 'Harian', amountMinor: 1250000),
            SetupPocket(id: 'p2', name: 'Tabungan', amountMinor: 2000000),
          ],
        ),
      )
      .saveWallet(wallet('w2', 'bca', 'BCA', 'Gaji', 2350000))
      .saveWallet(wallet('w3', 'gopay', 'GoPay', 'Harian', 150000))
      .saveBudget(budget('b1', 'Makan', 620000))
      .saveBudget(budget('b2', 'Transport', 220000));
}

void main() {
  Future<void> tap(WidgetTester tester, String id) async {
    await tester.tap(byId(id));
    await tester.pumpAndSettle();
  }

  final screens = <String, Future<void> Function(WidgetTester)>{
    'welcome': (tester) async {},
    'register': (tester) => openPath(tester, '/register'),
    'login': (tester) => tap(tester, SemanticsIds.welcomeLoginButton),
    'forgot': (tester) async {
      await tap(tester, SemanticsIds.welcomeLoginButton);
      await tap(tester, SemanticsIds.loginForgotPasswordButton);
    },
    'code': (tester) async {
      await tap(tester, SemanticsIds.welcomeLoginButton);
      await tap(tester, SemanticsIds.loginForgotPasswordButton);
      await enter(
        tester,
        SemanticsIds.forgotPasswordEmailInput,
        'a@example.com',
      );
      await tap(tester, SemanticsIds.forgotPasswordSendButton);
      await enter(tester, SemanticsIds.forgotPasswordCodeInput, '481');
      await tester.pumpAndSettle();
    },
  };

  void phone(WidgetTester tester, Brightness brightness) {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    tester.view.padding = const FakeViewPadding(top: 100, bottom: 68);
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }

  Future<void> shot(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('shots/$name.png'),
  );

  Future<void> setup(
    WidgetTester tester,
    String step, {
    bool sample = true,
  }) async {
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(isOnboarded: false),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    if (sample) {
      container.read(setupControllerProvider.notifier).apply(_sample);
    }
    container.read(routerProvider).go('/setup/$step');
    await tester.pumpAndSettle();
  }

  final setupScreens = <String, Future<void> Function(WidgetTester)>{
    'o02_income': (t) => setup(t, 'income', sample: false),
    'o03a_empty': (t) => setup(t, 'wallets', sample: false),
    'o03b_pick': (t) async {
      await setup(t, 'wallets', sample: false);
      await tap(t, SemanticsIds.setupWalletAddButton);
    },
    'o03c_detail': (t) async {
      await setup(t, 'wallets', sample: false);
      await tap(t, SemanticsIds.setupWalletAddButton);
      await tap(t, '${SemanticsIds.setupInstitutionItem}.jago');
    },
    'o03d_list': (t) => setup(t, 'wallets'),
    'o04_pockets': (t) => setup(t, 'pockets'),
    'o05_budgets': (t) => setup(t, 'budgets'),
    'o06_review': (t) => setup(t, 'review'),
    'o07_done': (t) => setup(t, 'done'),
  };

  Future<void> demo(WidgetTester tester) => pumpApp(
    tester,
    FakeAuthRepository()
      ..restored = fakeSession(
        displayName: 'Rani',
        isDemo: true,
        isOnboarded: false,
      ),
  );

  // The in-memory sample the mockups show; a real demo seeds the server instead.
  Future<void> home(WidgetTester tester) async {
    await demo(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    container.read(sampleDataProvider.notifier).use();
    container.read(sessionControllerProvider.notifier).setupFinished();
    await tester.pumpAndSettle();
  }

  /// Signed in with a password, so every row shows.
  Future<void> settings(WidgetTester tester) async {
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(displayName: 'Rani'),
    );
    await tap(tester, SemanticsIds.homeAvatarButton);
    await tap(tester, SemanticsIds.spaceMoreButton);
    await tap(tester, SemanticsIds.moreSettingsButton);
  }

  /// The tour at step [at], started the way Settings does.
  Future<void> tour(WidgetTester tester, int at) async {
    await home(tester);
    final c = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    final controller = c.read(tourProvider.notifier)..replay();
    for (var i = 0; i < at; i++) {
      controller.next();
    }
    await tester.pumpAndSettle();
  }

  final homeScreens = <String, Future<void> Function(WidgetTester)>{
    's09_demo': demo,
    's19_home': home,
    's20_home_empty': (t) async {
      await setup(t, 'done');
      await tap(t, SemanticsIds.setupDoneHomeButton);
    },
    's86_card': (t) async {
      await home(t);
      await tap(t, SemanticsIds.homeSwitchCardButton);
    },
    's90_wallet': (t) async {
      await home(t);
      await tap(t, SemanticsIds.navWalletTab);
    },
    's91_wallet': (t) async {
      await home(t);
      await tap(t, SemanticsIds.navWalletTab);
      await tap(t, '${SemanticsIds.walletCardItem}.s1');
    },
    's23_more': (t) async {
      await home(t);
      await tap(t, SemanticsIds.homeAvatarButton);
      await tap(t, SemanticsIds.spaceMoreButton);
    },
    's57_bills': (t) async {
      await home(t);
      await tap(t, SemanticsIds.homeAvatarButton);
      await tap(t, SemanticsIds.spaceMoreButton);
      await tap(t, SemanticsIds.moreBillsButton);
    },
    's58_mark_paid': (t) async {
      await home(t);
      await tap(t, SemanticsIds.homeAvatarButton);
      await tap(t, SemanticsIds.spaceMoreButton);
      await tap(t, SemanticsIds.moreBillsButton);
      await tap(t, '${SemanticsIds.billsItem}.listrik');
      await tap(t, SemanticsIds.billsPayAction);
    },
    's59_bill_form': (t) async {
      await home(t);
      await tap(t, SemanticsIds.homeAvatarButton);
      await tap(t, SemanticsIds.spaceMoreButton);
      await tap(t, SemanticsIds.moreBillsButton);
      await tap(t, SemanticsIds.billsAddButton);
    },
    't01_tour_record': (t) => tour(t, 0),
    't04_tour_budgets': (t) => tour(t, 1),
    't05_tour_bills': (t) => tour(t, 2),
    't06_tour_done': (t) => tour(t, 3),
    's63_settings': (t) => settings(t),
    's117_password': (t) async {
      await settings(t);
      await tap(t, SemanticsIds.settingsPasswordButton);
    },
  };

  for (final brightness in Brightness.values) {
    for (final MapEntry(:key, :value) in {
      ...setupScreens,
      ...homeScreens,
    }.entries) {
      testWidgets('$key ${brightness.name}', (tester) async {
        await tester.runAsync(_loadFonts);
        phone(tester, brightness);
        await value(tester);
        await shot('${key}_${brightness.name}');
      }, skip: !_enabled);
    }

    testWidgets('splash ${brightness.name}', (tester) async {
      await tester.runAsync(_loadFonts);
      phone(tester, brightness);
      await pumpApp(tester, _NeverRestores());
      await shot('splash_${brightness.name}');
    }, skip: !_enabled);

    for (final MapEntry(:key, :value) in screens.entries) {
      testWidgets('$key ${brightness.name}', (tester) async {
        await tester.runAsync(_loadFonts);
        phone(tester, brightness);
        await pumpApp(tester, FakeAuthRepository());
        await value(tester);
        await shot('${key}_${brightness.name}');
      }, skip: !_enabled);
    }
  }
}
