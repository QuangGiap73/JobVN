import '../../domain/seeker_profile.dart';

enum EducationsStatus { loading, idle, saving, deleting, failure }

class EducationsState {
  const EducationsState({
    this.educations = const [],
    this.status = EducationsStatus.loading,
    this.errorMessage,
  });

  final List<Education> educations;
  final EducationsStatus status;
  final String? errorMessage;

  bool get isBusy =>
      status == EducationsStatus.saving || status == EducationsStatus.deleting;

  EducationsState copyWith({
    List<Education>? educations,
    EducationsStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) => EducationsState(
    educations: educations ?? this.educations,
    status: status ?? this.status,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
