import 'package:simpul/features/settings/data/profile_repository.dart';

/// Records every language sent to the account; [error] makes the call fail.
class FakeProfileRepository implements ProfileRepository {
  final sent = <String>[];
  Object? error;

  /// Runs while the request is in flight (a session refresh, say).
  Future<void> Function()? during;

  @override
  Future<void> setLocale(String code) async {
    sent.add(code);
    await during?.call();
    if (error case final e?) throw e;
  }
}
