enum SkillsStatus { loading, idle, saving, success, failure }

class SkillsState {
  const SkillsState({
    this.originalSkills = const [],
    this.skills = const [],
    this.status = SkillsStatus.loading,
    this.errorMessage,
  });

  final List<String> originalSkills;
  final List<String> skills;
  final SkillsStatus status;
  final String? errorMessage;

  bool get isSaving => status == SkillsStatus.saving;
  bool get hasChanges => !_sameList(originalSkills, skills);

  SkillsState copyWith({
    List<String>? originalSkills,
    List<String>? skills,
    SkillsStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) => SkillsState(
    originalSkills: originalSkills ?? this.originalSkills,
    skills: skills ?? this.skills,
    status: status ?? this.status,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  static bool _sameList(List<String> first, List<String> second) {
    if (first.length != second.length) return false;
    for (var index = 0; index < first.length; index++) {
      if (first[index] != second[index]) return false;
    }
    return true;
  }
}
