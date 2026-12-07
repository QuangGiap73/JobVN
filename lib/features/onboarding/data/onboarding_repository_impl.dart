import '../domain/onboarding_repository.dart';
import 'onboarding_local_data_source.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._local);

  final OnboardingLocalDataSource _local;

  @override
  Future<bool> hasSeenIntro() async => await _local.getIntroSeen() ?? false;

  @override
  Future<void> markIntroSeen() => _local.setIntroSeen();
}
