import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../auth/presentation/auth_validators.dart';
import '../../domain/application_detail.dart';
import '../../domain/application_detail_repository.dart';
import '../state/edit_application_state.dart';
import 'application_detail_provider.dart';
import 'my_applications_provider.dart';

final editApplicationControllerProvider = NotifierProvider.autoDispose
    .family<EditApplicationController, EditApplicationState, String>(
      EditApplicationController.new,
    );

class EditApplicationController extends Notifier<EditApplicationState> {
  EditApplicationController(this.applicationId);
  final String applicationId;

  @override
  EditApplicationState build() => const EditApplicationState();

  void setConsent(bool value) {
    if (state.isSaving) return;
    state = state.copyWith(
      consent: value,
      clearConsentError: true,
      clearError: true,
    );
  }

  void clearErrors() {
    if (state.fullNameError == null &&
        state.phoneError == null &&
        state.emailError == null &&
        state.introError == null) {
      return;
    }
    state = state.copyWith(
      status: EditApplicationStatus.idle,
      clearFieldErrors: true,
      clearError: true,
    );
  }

  Future<bool> save({
    required ApplicationDetail detail,
    required String fullName,
    required String phone,
    required String contactEmail,
    required String intro,
  }) async {
    if (state.isSaving) return false;

    final name = fullName.trim();
    final phoneValue = phone.trim();
    final email = contactEmail.trim();
    final introValue = intro.trim();
    final fullNameError = AuthValidators.fullName(name);
    final phoneError = _validatePhone(phoneValue);
    final emailError = AuthValidators.email(email);
    final introError = introValue.length > 1000
        ? 'Lời giới thiệu tối đa 1000 ký tự.'
        : null;
    final consentError = state.consent
        ? null
        : 'Bạn cần đồng ý chia sẻ dữ liệu với nhà tuyển dụng.';

    if (fullNameError != null ||
        phoneError != null ||
        emailError != null ||
        introError != null ||
        consentError != null) {
      state = state.copyWith(
        status: EditApplicationStatus.failure,
        fullNameError: fullNameError,
        phoneError: phoneError,
        emailError: emailError,
        introError: introError,
        consentError: consentError,
        errorMessage: 'Vui lòng kiểm tra lại thông tin đã nhập.',
      );
      return false;
    }

    state = state.copyWith(
      status: EditApplicationStatus.saving,
      clearFieldErrors: true,
      clearError: true,
    );
    try {
      await ref
          .read(applicationDetailRepositoryProvider)
          .update(
            applicationId,
            UpdateApplicationInput(
              fullName: name,
              phone: phoneValue,
              contactEmail: email,
              skills: detail.snapshot.skills,
              experiences: detail.snapshot.experiences,
              educations: detail.snapshot.educations,
              availability: detail.snapshot.availability,
              intro: introValue.isEmpty ? null : introValue,
              consent: state.consent,
              contentVersion: detail.contentVersion,
            ),
          );
      if (!ref.mounted) return false;
      ref.invalidate(applicationDetailProvider(applicationId));
      ref.invalidate(myApplicationsControllerProvider);
      state = state.copyWith(
        status: EditApplicationStatus.success,
        clearError: true,
      );
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: EditApplicationStatus.failure,
        errorMessage: error.statusCode == 409
            ? 'Đơn đã thay đổi hoặc đã được nhà tuyển dụng xem. Vui lòng tải lại.'
            : error.message,
      );
      return false;
    }
  }

  static String? _validatePhone(String value) {
    if (value.isEmpty) return 'Vui lòng nhập số điện thoại.';
    final normalized = value.replaceAll(RegExp(r'[\s\-\.\(\)]'), '');
    if (!RegExp(r'^\+?\d{8,15}$').hasMatch(normalized)) {
      return 'Số điện thoại không đúng định dạng.';
    }
    return null;
  }
}
