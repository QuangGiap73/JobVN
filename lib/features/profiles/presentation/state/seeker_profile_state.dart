import '../../domain/seeker_profile.dart';

enum SeekerProfileLoadStatus { loading, success, failure }

class SeekerProfileState {
  const SeekerProfileState({
    this.status = SeekerProfileLoadStatus.loading,
    this.profile,
    this.errorMessage,
  });

  final SeekerProfileLoadStatus status;
  final SeekerProfileOverview? profile;
  final String? errorMessage;
}
