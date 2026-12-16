import 'package:simpul/features/settings/data/profile_repository.dart';

/// Records every language sent to the account; [error] makes the call fail.
class FakeProfileRepository implements ProfileRepository {
  final sent = <String>[];
  Object? error;

  @override
  Future<void> setLocale(String code) async {
    sent.add(code);
    if (error case final e?) throw e;
  }
}
