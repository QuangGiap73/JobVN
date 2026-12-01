import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/seeker_profile.dart';
import '../state/basic_information_state.dart';
import 'seeker_profile_provider.dart';

final basicInformationControllerProvider =
    NotifierProvider.autoDispose<
      BasicInformationController,
      BasicInformationState
    >(BasicInformationController.new);

class BasicInformationController extends Notifier<BasicInformationState> {
  @override
  BasicInformationState build() {
    final profile = ref.read(seekerProfileControllerProvider).profile;
    return BasicInformationState(
      fullName: profile?.fullName ?? '',
      area: profile?.area ?? '',
      address: profile?.address ?? '',
      profileLink: profile?.profileLink ?? '',
    );
  }

  void fullNameChanged(String value) =>
      state = state.copyWith(fullName: value, clearError: true);
  void areaChanged(String value) =>
      state = state.copyWith(area: value, clearError: true);
  void addressChanged(String value) =>
      state = state.copyWith(address: value, clearError: true);
  void profileLinkChanged(String value) =>
      state = state.copyWith(profileLink: value, clearError: true);

  Future<bool> submit() async {
    final fullName = state.fullName.trim();
    final link = state.profileLink.trim();
    if (fullName.isEmpty) return _fail('Vui lòng nhập họ và tên.');
    if (fullName.length > 100) return _fail('Họ và tên tối đa 100 ký tự.');
    if (state.area.trim().length > 100) {
      return _fail('Vị trí tối đa 100 ký tự.');
    }
    if (state.address.trim().length > 255) {
      return _fail('Địa chỉ tối đa 255 ký tự.');
    }
    final uri = Uri.tryParse(link);
    if (link.isNotEmpty &&
        (uri == null ||
            !uri.hasScheme ||
            (uri.scheme != 'http' && uri.scheme != 'https') ||
            uri.host.isEmpty)) {
      return _fail('Link profile phải bắt đầu bằng http:// hoặc https://.');
    }

    state = state.copyWith(
      status: BasicInformationStatus.submitting,
      clearError: true,
    );
    try {
      final profile = await ref
          .read(seekerProfileRepositoryProvider)
          .updateBasicProfile(
            BasicProfileUpdate(
              fullName: fullName,
              area: _nullable(state.area),
              address: _nullable(state.address),
              profileLink: _nullable(state.profileLink),
            ),
          );
      if (!ref.mounted) return false;
      ref
          .read(seekerProfileControllerProvider.notifier)
          .profileUpdated(profile);
      state = state.copyWith(status: BasicInformationStatus.success);
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      return _fail(error.message);
    }
  }

  bool _fail(String message) {
    state = state.copyWith(
      status: BasicInformationStatus.failure,
      errorMessage: message,
    );
    return false;
  }

  String? _nullable(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }
}
