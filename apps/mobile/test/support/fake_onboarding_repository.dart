import 'package:simpul/features/setup/data/onboarding_repository.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';

class OnboardingCall {
  OnboardingCall(this.draft, this.locale, this.key, this.now);

  final SetupDraft draft;
  final String locale;
  final String key;
  final DateTime now;
}

class FakeOnboardingRepository implements OnboardingRepository {
  final calls = <OnboardingCall>[];
  Future<void> Function(int call) script = (_) async {};

  @override
  Future<Map<String, String>> complete(
    SetupDraft draft, {
    required String locale,
    required String idempotencyKey,
    required DateTime now,
  }) async {
    calls.add(OnboardingCall(draft, locale, idempotencyKey, now));
    await script(calls.length);
    // The server's ids: the draft's own with a mark.
    return {for (final l in draft.leaves) l.id: 'srv-${l.id}'};
  }

  /// The key of each `seedSample` call; [sampleScript] answers it by number.
  final sampleKeys = <String>[];
  Future<void> Function(int call) sampleScript = (_) async {};

  @override
  Future<void> seedSample({required String idempotencyKey}) {
    sampleKeys.add(idempotencyKey);
    return sampleScript(sampleKeys.length);
  }
}
