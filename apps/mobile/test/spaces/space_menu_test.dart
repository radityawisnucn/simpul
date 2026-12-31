import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul_api/simpul_api.dart';

import '../record/record_robot.dart';
import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

final _main = fakeMe();

Space _space(
  String id,
  String? name, {
  bool ready = true,
  bool sample = false,
}) => Space(
  (b) => b
    ..id = id
    ..name = name
    ..isOnboarded = ready
    ..isSample = sample,
);

AuthSession _in(String id, String? name, {bool ready = true}) => AuthSession(
  accessToken: 'b',
  user: fakeMe(isOnboarded: ready).rebuild(
    (b) => b
      ..id = id
      ..spaceName = name,
  ),
);

Future<FakeAuthRepository> _open(
  WidgetTester tester, {
  bool isDemo = false,
  int extra = 1,
}) async {
  final repo = FakeAuthRepository()
    ..restored = fakeSession(isDemo: isDemo)
    ..spaceList = [
      _space(_main.id, null),
      for (var i = 0; i < extra; i++) _space('s$i', 'Usaha $i'),
    ];
  await pumpApp(tester, repo);
  await tapId(tester, SemanticsIds.homeAvatarButton);
  return repo;
}

String _item(String id) => '${SemanticsIds.spaceItem}.$id';

void main() {
  testWidgets('switching opens the other Space and names it on Home', (
    tester,
  ) async {
    final repo = await _open(tester);
    final asked = <String>[];
    repo.onSwitch = (id) async {
      asked.add(id);
      return _in(id, 'Usaha 0');
    };
    expect(find.text('Utama'), findsOneWidget);
    await tapId(tester, _item('s0'));

    expect(asked, ['s0']);
    expect(byId(_item('s0')), findsNothing);
    expect(textIn(SemanticsIds.homeAvatarButton, 'Usaha 0'), findsOneWidget);
  });

  testWidgets('a new Space is made, opened, and starts with setup', (
    tester,
  ) async {
    final repo = await _open(tester);
    repo.onSwitch = (id) async => _in(id, 'Toko', ready: false);
    await tapId(tester, SemanticsIds.spaceNewButton);
    await tapId(tester, SemanticsIds.spaceCreateButton);
    expect(find.text('Isi nama Space.'), findsOneWidget);
    expect(repo.createdSpaces, isEmpty);

    await enter(tester, SemanticsIds.spaceNameInput, '  Toko ');
    await tapId(tester, SemanticsIds.spaceCreateButton);

    expect(repo.createdSpaces, ['Toko']);
    expect(byId(SemanticsIds.homeAvatarButton), findsNothing);
    expect(byId(SemanticsIds.setupNextButton), findsOneWidget);
  });

  testWidgets('a switch that fails says so and stays', (tester) async {
    final repo = await _open(tester);
    repo.onSwitch = (_) async =>
        throw DioException(requestOptions: RequestOptions());
    await tapId(tester, _item('s0'));

    expect(byId(SemanticsIds.spaceErrorText), findsOneWidget);
    expect(byId(_item('s0')), findsOneWidget);
  });

  testWidgets('at five Spaces the menu says why there is no new one', (
    tester,
  ) async {
    await _open(tester, extra: 4);
    expect(byId(_item('s3')), findsOneWidget);
    expect(byId(SemanticsIds.spaceNewButton), findsNothing);
    expect(find.text('Batas 5 Space sudah tercapai.'), findsOneWidget);
    expect(byId(SemanticsIds.spaceSampleButton), findsOneWidget);
  });

  testWidgets('a demo adds a Space and sets it up, with no second choice', (
    tester,
  ) async {
    final repo = await _open(tester, isDemo: true, extra: 0);
    repo.onSwitch = (id) async => AuthSession(
      accessToken: 'b',
      user: _in(id, 'Toko', ready: false).user.rebuild((b) => b.isDemo = true),
    );
    await tapId(tester, SemanticsIds.spaceNewButton);
    await enter(tester, SemanticsIds.spaceNameInput, 'Toko');
    await tapId(tester, SemanticsIds.spaceCreateButton);

    expect(repo.createdSpaces, ['Toko']);
    expect(byId('${SemanticsIds.setupPickItem}.goals'), findsOneWidget);
    expect(byId(SemanticsIds.setupSpaceButton), findsOneWidget);
  });

  testWidgets(
    'sample data opens in a Space of its own; a retry keeps the key',
    (tester) async {
      final repo = await _open(tester);
      repo
        ..sampleError = StateError('down')
        ..onSwitch = (id) async => _in(id, 'Contoh');
      await tapId(tester, SemanticsIds.spaceSampleButton);
      expect(
        find.textContaining('Data contoh belum bisa dibuat.'),
        findsOneWidget,
      );

      repo.sampleError = null;
      await tapId(tester, SemanticsIds.spaceSampleButton);
      expect(repo.sampleKeys, hasLength(2));
      expect(repo.sampleKeys.toSet(), hasLength(1));
      expect(textIn(SemanticsIds.homeAvatarButton, 'Contoh'), findsOneWidget);
    },
  );

  testWidgets('removing the sample from inside it goes to the main Space', (
    tester,
  ) async {
    final repo = FakeAuthRepository()
      ..restored = _in('sample', 'Contoh')
      ..spaceList = [
        _space(_main.id, null),
        _space('sample', 'Contoh', sample: true),
      ];
    final asked = <String>[];
    repo.onSwitch = (id) async {
      asked.add(id);
      expect(repo.deletedSpaces, isEmpty);
      return _in(id, null);
    };
    await pumpApp(tester, repo);
    await tapId(tester, SemanticsIds.homeAvatarButton);
    expect(byId(SemanticsIds.spaceSampleButton), findsNothing);

    await tapId(tester, '${SemanticsIds.spaceRemoveButton}.sample');
    await tapId(tester, SemanticsIds.spaceSampleCancelButton);
    expect(repo.deletedSpaces, isEmpty);
    await tapId(tester, '${SemanticsIds.spaceRemoveButton}.sample');
    await tapId(tester, SemanticsIds.spaceSampleConfirmButton);

    expect(asked, [_main.id]);
    expect(repo.deletedSpaces, ['sample']);
    expect(byId(SemanticsIds.homeAvatarButton), findsOneWidget);
  });

  testWidgets('any Space but the main one can be deleted', (tester) async {
    final repo = FakeAuthRepository()
      ..restored = fakeSession()
      ..spaceList = [_space(_main.id, null), _space('toko', 'Toko')];
    await pumpApp(tester, repo);
    await tapId(tester, SemanticsIds.homeAvatarButton);
    String remove(String id) => '${SemanticsIds.spaceRemoveButton}.$id';
    expect(byId(remove(_main.id)), findsNothing);

    await tapId(tester, remove('toko'));
    expect(find.text('Hapus Space Toko?'), findsOneWidget);
    await tapId(tester, SemanticsIds.spaceSampleConfirmButton);
    expect(repo.deletedSpaces, ['toko']);
    // Not inside it: the menu stays.
    expect(byId(SemanticsIds.spaceSettingsButton), findsOneWidget);
  });

  testWidgets('a list that fails can be asked again', (tester) async {
    final repo = FakeAuthRepository()
      ..restored = fakeSession()
      ..spacesError = StateError('down');
    await pumpApp(tester, repo);
    await tapId(tester, SemanticsIds.homeAvatarButton);
    expect(byId(SemanticsIds.spaceSettingsButton), findsOneWidget);

    repo
      ..spacesError = null
      ..spaceList = [_space(_main.id, null)];
    await tapId(tester, SemanticsIds.spaceRetryButton);
    expect(byId(_item(_main.id)), findsOneWidget);
  });

  testWidgets('the menu scrolls to its last row when the screen is low', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(tester, extra: 4);
    expect(
      tester.getRect(byId(SemanticsIds.spaceSettingsButton)).top,
      greaterThan(480),
    );

    await tapId(tester, SemanticsIds.spaceSettingsButton);
    expect(byId(SemanticsIds.settingsBackButton), findsOneWidget);
  });

  testWidgets('during setup the menu holds only Spaces', (tester) async {
    await pumpApp(
      tester,
      FakeAuthRepository()
        ..restored = _in('s0', 'Toko', ready: false)
        ..spaceList = [_space(_main.id, null), _space('s0', 'Toko')],
    );
    await tapId(tester, SemanticsIds.setupSpaceButton);
    expect(byId(_item(_main.id)), findsOneWidget);
    for (final id in [
      SemanticsIds.spaceOverviewButton,
      SemanticsIds.spaceBillsButton,
      SemanticsIds.spaceCardsButton,
      SemanticsIds.spaceSettingsButton,
    ]) {
      expect(byId(id), findsNothing, reason: id);
    }
  });
}
