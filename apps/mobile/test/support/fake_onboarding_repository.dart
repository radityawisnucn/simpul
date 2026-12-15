import 'package:simpul/features/setup/data/onboarding_repository.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';

class OnboardingCall {
  OnboardingCall(this.draft, this.locale, this.key);

  final SetupDraft draft;
  final String locale;
  final String key;
}

class FakeOnboardingRepository implements OnboardingRepository {
  final calls = <OnboardingCall>[];
  Future<void> Function(int call) script = (_) async {};

  @override
  Future<void> complete(
    SetupDraft draft, {
    required String locale,
    required String idempotencyKey,
  }) {
    calls.add(OnboardingCall(draft, locale, idempotencyKey));
    return script(calls.length);
  }
}
