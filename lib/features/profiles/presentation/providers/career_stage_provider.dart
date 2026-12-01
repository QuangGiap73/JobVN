import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/career_stage_state.dart';

final careerStageControllerProvider =
    NotifierProvider.autoDispose<CareerStageController, CareerStageState>(
      CareerStageController.new,
    );

class CareerStageController extends Notifier<CareerStageState> {
  @override
  CareerStageState build() => const CareerStageState();

  void select(CareerStage stage) {
    state = state.copyWith(selectedStage: stage);
  }

  void selectIndustry(String value) {
    state = state.copyWith(selectedIndustry: value);
  }

  void selectGoal(String value) {
    state = state.copyWith(selectedGoal: value);
  }

  void togglePosition(String value) {
    final values = {...state.selectedPositions};
    values.contains(value) ? values.remove(value) : values.add(value);
    state = state.copyWith(selectedPositions: values);
  }

  void toggleLocation(String value) {
    final values = {...state.selectedLocations};
    values.contains(value) ? values.remove(value) : values.add(value);
    state = state.copyWith(selectedLocations: values);
  }

  void industryQueryChanged(String value) {
    state = state.copyWith(industryQuery: value);
  }

  void positionQueryChanged(String value) {
    state = state.copyWith(positionQuery: value);
  }

  void locationQueryChanged(String value) {
    state = state.copyWith(locationQuery: value);
  }

  void next() {
    if (state.currentStep < 4) {
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  void previous() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }
}
