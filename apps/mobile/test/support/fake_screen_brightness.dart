import 'package:simpul/core/screen_brightness.dart';

/// Records what the screen asked for.
class FakeScreenBrightness implements ScreenBrightness {
  final calls = <String>[];

  @override
  Future<void> setMax() async => calls.add('setMax');

  @override
  Future<void> restore() async => calls.add('restore');
}
