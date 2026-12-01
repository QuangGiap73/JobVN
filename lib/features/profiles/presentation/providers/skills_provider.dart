import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/seeker_profile.dart';
import '../state/skills_state.dart';
import 'seeker_profile_provider.dart';

const suggestedSkills = <String>[
  'Tin học văn phòng',
  'Bán hàng',
  'Ngoại ngữ',
  'Giao tiếp',
  'Quản lý',
];

final skillsControllerProvider =
    NotifierProvider.autoDispose<SkillsController, SkillsState>(
      SkillsController.new,
    );

class SkillsController extends Notifier<SkillsState> {
  @override
  SkillsState build() {
    Future.microtask(load);
    return const SkillsState();
  }

  Future<void> load() async {
    try {
      var profile = ref.read(seekerProfileControllerProvider).profile;
      profile ??= await ref.read(seekerProfileRepositoryProvider).getOverview();
      if (!ref.mounted) return;
      ref
          .read(seekerProfileControllerProvider.notifier)
          .profileUpdated(profile);
      final skills = List<String>.unmodifiable(profile.skills);
      state = SkillsState(
        originalSkills: skills,
        skills: skills,
        status: SkillsStatus.idle,
      );
    } on AppException catch (error) {
      if (!ref.mounted) return;
      state = SkillsState(
        status: SkillsStatus.failure,
        errorMessage: error.message,
      );
    }
  }

  String? addSkill(String value) {
    final skill = value.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (skill.isEmpty) return 'Vui lòng nhập tên kỹ năng.';
    if (skill.length > 50) return 'Mỗi kỹ năng tối đa 50 ký tự.';
    if (state.skills.length >= 20) {
      return 'Bạn chỉ có thể thêm tối đa 20 kỹ năng.';
    }
    final exists = state.skills.any(
      (item) => item.toLowerCase() == skill.toLowerCase(),
    );
    if (exists) return 'Kỹ năng này đã có trong danh sách.';
    state = state.copyWith(
      skills: List.unmodifiable([...state.skills, skill]),
      status: SkillsStatus.idle,
      clearError: true,
    );
    return null;
  }

  void removeSkill(String skill) {
    state = state.copyWith(
      skills: List.unmodifiable(state.skills.where((item) => item != skill)),
      status: SkillsStatus.idle,
      clearError: true,
    );
  }

  Future<bool> save() async {
    if (state.isSaving) return false;
    state = state.copyWith(status: SkillsStatus.saving, clearError: true);
    try {
      final profile = await ref
          .read(seekerProfileRepositoryProvider)
          .updateSkills(SkillsUpdate(state.skills));
      if (!ref.mounted) return false;
      ref
          .read(seekerProfileControllerProvider.notifier)
          .profileUpdated(profile);
      final saved = List<String>.unmodifiable(profile.skills);
      state = SkillsState(
        originalSkills: saved,
        skills: saved,
        status: SkillsStatus.success,
      );
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: SkillsStatus.failure,
        errorMessage: error.message,
      );
      return false;
    }
  }
}
