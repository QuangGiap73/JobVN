import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/seeker_profile.dart';
import '../state/educations_state.dart';
import 'seeker_profile_provider.dart';

final educationsControllerProvider =
    NotifierProvider.autoDispose<EducationsController, EducationsState>(
      EducationsController.new,
    );

class EducationsController extends Notifier<EducationsState> {
  @override
  EducationsState build() {
    Future.microtask(load);
    return const EducationsState();
  }

  Future<void> load() async {
    try {
      var profile = ref.read(seekerProfileControllerProvider).profile;
      profile ??= await ref.read(seekerProfileRepositoryProvider).getOverview();
      if (!ref.mounted) return;
      ref
          .read(seekerProfileControllerProvider.notifier)
          .profileUpdated(profile);
      state = EducationsState(
        educations: List.unmodifiable(profile.educations),
        status: EducationsStatus.idle,
      );
    } on AppException catch (error) {
      if (!ref.mounted) return;
      state = EducationsState(
        status: EducationsStatus.failure,
        errorMessage: error.message,
      );
    }
  }

  Future<bool> save({String? id, required SaveEducationInput input}) async {
    if (state.isBusy) return false;
    if (id == null && state.educations.length >= 5) {
      state = state.copyWith(
        status: EducationsStatus.failure,
        errorMessage: 'Bạn chỉ có thể thêm tối đa 5 học vấn.',
      );
      return false;
    }
    state = state.copyWith(status: EducationsStatus.saving, clearError: true);
    try {
      final repository = ref.read(seekerProfileRepositoryProvider);
      final saved = id == null
          ? await repository.addEducation(input)
          : await repository.updateEducation(id, input);
      if (!ref.mounted) return false;
      final items = id == null
          ? [...state.educations, saved]
          : state.educations
                .map((item) => item.id == id ? saved : item)
                .toList();
      _setEducations(items);
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: EducationsStatus.failure,
        errorMessage: error.message,
      );
      return false;
    }
  }

  Future<bool> delete(String id) async {
    if (state.isBusy) return false;
    state = state.copyWith(status: EducationsStatus.deleting, clearError: true);
    try {
      await ref.read(seekerProfileRepositoryProvider).deleteEducation(id);
      if (!ref.mounted) return false;
      _setEducations(state.educations.where((item) => item.id != id).toList());
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: EducationsStatus.failure,
        errorMessage: error.message,
      );
      return false;
    }
  }

  void _setEducations(List<Education> items) {
    final educations = List<Education>.unmodifiable(items);
    state = EducationsState(
      educations: educations,
      status: EducationsStatus.idle,
    );
    final profile = ref.read(seekerProfileControllerProvider).profile;
    if (profile != null) {
      ref
          .read(seekerProfileControllerProvider.notifier)
          .profileUpdated(profile.copyWith(educations: educations));
    }
  }
}
