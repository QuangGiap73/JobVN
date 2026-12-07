import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/onboarding_repository_impl.dart';
import '../../data/onboarding_local_data_source.dart';
import '../../domain/onboarding_repository.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => OnboardingRepositoryImpl(
    SharedPreferencesOnboardingLocalDataSource(SharedPreferencesAsync()),
  ),
);

final hasSeenOnboardingProvider = FutureProvider<bool>(
  (ref) => ref.watch(onboardingRepositoryProvider).hasSeenIntro(),
);
