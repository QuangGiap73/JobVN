import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/seeker_profile_remote_data_source.dart';
import '../../data/seeker_profile_repository_impl.dart';
import '../../domain/seeker_profile.dart';
import '../../domain/seeker_profile_repository.dart';
import '../state/seeker_profile_state.dart';

final seekerProfileRepositoryProvider = Provider<SeekerProfileRepository>(
  (ref) => SeekerProfileRepositoryImpl(
    SeekerProfileRemoteDataSource(ref.watch(apiClientProvider)),
    ref.watch(tokenStorageProvider),
  ),
);

final seekerProfileControllerProvider =
    NotifierProvider.autoDispose<SeekerProfileController, SeekerProfileState>(
      SeekerProfileController.new,
    );

class SeekerProfileController extends Notifier<SeekerProfileState> {
  @override
  SeekerProfileState build() {
    Future.microtask(load);
    return const SeekerProfileState();
  }

  Future<void> load() async {
    state = SeekerProfileState(
      status: SeekerProfileLoadStatus.loading,
      profile: state.profile,
    );
    try {
      final profile = await ref
          .read(seekerProfileRepositoryProvider)
          .getOverview();
      if (!ref.mounted) return;
      state = SeekerProfileState(
        status: SeekerProfileLoadStatus.success,
        profile: profile,
      );
    } on AppException catch (error) {
      if (!ref.mounted) return;
      state = SeekerProfileState(
        status: SeekerProfileLoadStatus.failure,
        profile: state.profile,
        errorMessage: error.message,
      );
    }
  }

  void profileUpdated(SeekerProfileOverview profile) {
    state = SeekerProfileState(
      status: SeekerProfileLoadStatus.success,
      profile: profile,
    );
  }
}
