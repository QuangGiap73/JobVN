import '../../domain/seeker_profile.dart';

enum ExperiencesStatus { loading, idle, saving, deleting, failure }

class ExperiencesState {
  const ExperiencesState({
    this.experiences = const [],
    this.status = ExperiencesStatus.loading,
    this.errorMessage,
  });

  final List<WorkExperience> experiences;
  final ExperiencesStatus status;
  final String? errorMessage;

  bool get isBusy =>
      status == ExperiencesStatus.saving ||
      status == ExperiencesStatus.deleting;

  ExperiencesState copyWith({
    List<WorkExperience>? experiences,
    ExperiencesStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) => ExperiencesState(
    experiences: experiences ?? this.experiences,
    status: status ?? this.status,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
