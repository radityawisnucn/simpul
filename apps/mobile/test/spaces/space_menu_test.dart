import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul_api/simpul_api.dart';

import '../record/record_robot.dart';
import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

final _main = fakeMe();

Space _space(String id, String? name, {bool ready = true}) => Space(
  (b) => b
    ..id = id
    ..name = name
    ..isOnboarded = ready,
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
    expect(textIn(SemanticsIds.homeSpaceText, 'Usaha 0'), findsOneWidget);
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

  testWidgets('five Spaces, or a demo, cannot add another', (tester) async {
    await _open(tester, extra: 4);
    expect(byId(_item('s3')), findsOneWidget);
    expect(byId(SemanticsIds.spaceNewButton), findsNothing);
  });

  testWidgets('a demo cannot add a Space', (tester) async {
    await _open(tester, isDemo: true, extra: 0);
    expect(byId(SemanticsIds.spaceNewButton), findsNothing);
  });

  testWidgets('a list that fails can be asked again', (tester) async {
    final repo = FakeAuthRepository()
      ..restored = fakeSession()
      ..spacesError = StateError('down');
    await pumpApp(tester, repo);
    await tapId(tester, SemanticsIds.homeAvatarButton);
    expect(byId(SemanticsIds.spaceMoreButton), findsOneWidget);

    repo
      ..spacesError = null
      ..spaceList = [_space(_main.id, null)];
    await tapId(tester, SemanticsIds.spaceRetryButton);
    expect(byId(_item(_main.id)), findsOneWidget);
  });
}
