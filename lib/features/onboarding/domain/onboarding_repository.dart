abstract interface class OnboardingRepository {
  Future<bool> hasSeenIntro();
  Future<void> markIntroSeen();
}
