enum CareerStage { student, graduated, experienced }

class CareerStageState {
  const CareerStageState({
    this.currentStep = 0,
    this.selectedStage,
    this.selectedIndustry,
    this.selectedGoal,
    this.selectedPositions = const {},
    this.selectedLocations = const {},
    this.industryQuery = '',
    this.positionQuery = '',
    this.locationQuery = '',
  });

  final int currentStep;
  final CareerStage? selectedStage;
  final String? selectedIndustry;
  final String? selectedGoal;
  final Set<String> selectedPositions;
  final Set<String> selectedLocations;
  final String industryQuery;
  final String positionQuery;
  final String locationQuery;

  CareerStageState copyWith({
    int? currentStep,
    CareerStage? selectedStage,
    String? selectedIndustry,
    String? selectedGoal,
    Set<String>? selectedPositions,
    Set<String>? selectedLocations,
    String? industryQuery,
    String? positionQuery,
    String? locationQuery,
  }) => CareerStageState(
    currentStep: currentStep ?? this.currentStep,
    selectedStage: selectedStage ?? this.selectedStage,
    selectedIndustry: selectedIndustry ?? this.selectedIndustry,
    selectedGoal: selectedGoal ?? this.selectedGoal,
    selectedPositions: selectedPositions ?? this.selectedPositions,
    selectedLocations: selectedLocations ?? this.selectedLocations,
    industryQuery: industryQuery ?? this.industryQuery,
    positionQuery: positionQuery ?? this.positionQuery,
    locationQuery: locationQuery ?? this.locationQuery,
  );
}
