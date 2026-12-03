import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/welcome/data/demo_repository.dart';
import 'package:simpul/features/welcome/presentation/welcome_controller.dart';

class _CountingRepository implements DemoRepository {
  final completer = Completer<String>();
  int calls = 0;

  @override
  Future<String> startDemo() {
    calls++;
    return completer.future;
  }
}

void main() {
  test(
    'a second start while one is in flight does not call the API again',
    () async {
      final repo = _CountingRepository();
      final container = ProviderContainer(
        overrides: [demoRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      await container.read(welcomeControllerProvider.future);
      final controller = container.read(welcomeControllerProvider.notifier);

      final first = controller.startDemo();
      final second = controller.startDemo();
      repo.completer.complete('Demo');
      await Future.wait([first, second]);

      expect(repo.calls, 1);
      expect(container.read(welcomeControllerProvider).value, 'Demo');
    },
  );
}
