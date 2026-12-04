import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul/features/auth/presentation/session_controller.dart';
import 'package:simpul/features/welcome/presentation/welcome_controller.dart';

import 'support/fake_auth_repository.dart';

void main() {
  test(
    'a second start while one is in flight does not call the API again',
    () async {
      final completer = Completer<AuthSession>();
      final repo = FakeAuthRepository(() => completer.future);
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      await container.read(welcomeControllerProvider.future);
      final controller = container.read(welcomeControllerProvider.notifier);

      final first = controller.startDemo();
      final second = controller.startDemo();
      completer.complete(fakeSession());
      await Future.wait([first, second]);

      expect(repo.demoCalls, 1);
      expect(container.read(welcomeControllerProvider).hasValue, isTrue);
      expect(
        container.read(sessionControllerProvider).value?.displayName,
        'Demo',
      );
    },
  );
}
