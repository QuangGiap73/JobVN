import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/seeker_profile.dart';
import '../state/experiences_state.dart';
import 'seeker_profile_provider.dart';

final experiencesControllerProvider =
    NotifierProvider.autoDispose<ExperiencesController, ExperiencesState>(
      ExperiencesController.new,
    );

class ExperiencesController extends Notifier<ExperiencesState> {
  @override
  ExperiencesState build() {
    Future.microtask(load);
    return const ExperiencesState();
  }

  Future<void> load() async {
    try {
      var profile = ref.read(seekerProfileControllerProvider).profile;
      profile ??= await ref.read(seekerProfileRepositoryProvider).getOverview();
      if (!ref.mounted) return;
      ref
          .read(seekerProfileControllerProvider.notifier)
          .profileUpdated(profile);
      state = ExperiencesState(
        experiences: List.unmodifiable(profile.experiences),
        status: ExperiencesStatus.idle,
      );
    } on AppException catch (error) {
      if (!ref.mounted) return;
      state = ExperiencesState(
        status: ExperiencesStatus.failure,
        errorMessage: error.message,
      );
    }
  }

  Future<bool> save({String? id, required SaveExperienceInput input}) async {
    if (state.isBusy) return false;
    if (id == null && state.experiences.length >= 10) {
      state = state.copyWith(
        status: ExperiencesStatus.failure,
        errorMessage: 'Bạn chỉ có thể thêm tối đa 10 kinh nghiệm.',
      );
      return false;
    }
    state = state.copyWith(status: ExperiencesStatus.saving, clearError: true);
    try {
      final repository = ref.read(seekerProfileRepositoryProvider);
      final saved = id == null
          ? await repository.addExperience(input)
          : await repository.updateExperience(id, input);
      if (!ref.mounted) return false;
      final items = id == null
          ? [...state.experiences, saved]
          : state.experiences
                .map((item) => item.id == id ? saved : item)
                .toList();
      _setExperiences(items);
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: ExperiencesStatus.failure,
        errorMessage: error.message,
      );
      return false;
    }
  }

  Future<bool> delete(String id) async {
    if (state.isBusy) return false;
    state = state.copyWith(
      status: ExperiencesStatus.deleting,
      clearError: true,
    );
    try {
      await ref.read(seekerProfileRepositoryProvider).deleteExperience(id);
      if (!ref.mounted) return false;
      _setExperiences(
        state.experiences.where((item) => item.id != id).toList(),
      );
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: ExperiencesStatus.failure,
        errorMessage: error.message,
      );
      return false;
    }
  }

  void _setExperiences(List<WorkExperience> items) {
    final experiences = List<WorkExperience>.unmodifiable(items);
    state = ExperiencesState(
      experiences: experiences,
      status: ExperiencesStatus.idle,
    );
    final profile = ref.read(seekerProfileControllerProvider).profile;
    if (profile != null) {
      ref
          .read(seekerProfileControllerProvider.notifier)
          .profileUpdated(profile.copyWith(experiences: experiences));
    }
  }
}
