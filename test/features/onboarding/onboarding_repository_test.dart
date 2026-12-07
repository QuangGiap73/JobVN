import 'package:flutter_test/flutter_test.dart';
import 'package:job_vn/features/onboarding/data/onboarding_local_data_source.dart';
import 'package:job_vn/features/onboarding/data/onboarding_repository_impl.dart';

void main() {
  test('intro is shown once and remains seen after completion', () async {
    final repository = OnboardingRepositoryImpl(
      _FakeOnboardingLocalDataSource(),
    );

    expect(await repository.hasSeenIntro(), isFalse);

    await repository.markIntroSeen();

    expect(await repository.hasSeenIntro(), isTrue);
  });
}

class _FakeOnboardingLocalDataSource implements OnboardingLocalDataSource {
  bool? value;

  @override
  Future<bool?> getIntroSeen() async => value;

  @override
  Future<void> setIntroSeen() async => value = true;
}
