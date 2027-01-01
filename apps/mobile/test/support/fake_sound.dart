import 'package:simpul/core/sound.dart';

/// Remembers what was asked of it.
class FakeSound implements SoundPlayer {
  final prepared = <String>[];
  final played = <(String, double)>[];

  @override
  void prepare(String asset) => prepared.add(asset);

  @override
  Future<void> play(String asset, {double rate = 1}) async =>
      played.add((asset, rate));
}
