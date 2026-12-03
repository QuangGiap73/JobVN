import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../auth/presentation/auth_validators.dart';
import '../../../jobs/presentation/providers/job_detail_provider.dart';
import '../../../profiles/presentation/providers/cv_provider.dart';
import '../../domain/application_form.dart';
import '../state/apply_job_state.dart';
import 'application_provider.dart';
import 'my_applications_provider.dart';

final applyJobControllerProvider = NotifierProvider.autoDispose
    .family<ApplyJobController, ApplyJobState, String>(ApplyJobController.new);

class ApplyJobController extends Notifier<ApplyJobState> {
  ApplyJobController(this.jobId);
  final String jobId;

  @override
  ApplyJobState build() => ApplyJobState(submissionKey: _newSubmissionKey());

  void setCvSourceMode(CvSourceMode mode) {
    if (state.isBusy || state.cvSourceMode == mode) return;
    state = state.copyWith(cvSourceMode: mode, clearError: true);
  }

  void setPickedFile({
    required String name,
    required String contentType,
    required int sizeBytes,
    required Uint8List bytes,
  }) {
    state = state.copyWith(
      cvSourceMode: CvSourceMode.uploadFromDevice,
      pickedFileName: name,
      pickedFileContentType: contentType,
      pickedFileSizeBytes: sizeBytes,
      pickedFileBytes: bytes,
      uploadProgress: 0,
      clearUploadedCvId: true,
      clearError: true,
    );
  }

  void clearPickedFile() {
    state = state.copyWith(
      clearPickedFile: true,
      clearUploadedCvId: true,
      uploadProgress: 0,
      clearError: true,
    );
  }

  void selectExistingCv(String cvId) {
    state = state.copyWith(
      cvSourceMode: CvSourceMode.existingCv,
      selectedExistingCvId: cvId,
      clearError: true,
    );
  }

  void setConsent(bool value) {
    state = state.copyWith(
      consent: value,
      clearConsentError: true,
      clearError: true,
    );
  }

  void clearFieldError({
    bool fullName = false,
    bool phone = false,
    bool email = false,
    bool intro = false,
  }) {
    if ((fullName && state.fullNameError == null) &&
        (phone && state.phoneError == null) &&
        (email && state.emailError == null) &&
        (intro && state.introError == null)) {
      return;
    }
    state = ApplyJobState(
      submissionKey: state.submissionKey,
      status: state.status == ApplyJobStatus.failure
          ? ApplyJobStatus.idle
          : state.status,
      cvSourceMode: state.cvSourceMode,
      pickedFileName: state.pickedFileName,
      pickedFileContentType: state.pickedFileContentType,
      pickedFileSizeBytes: state.pickedFileSizeBytes,
      pickedFileBytes: state.pickedFileBytes,
      uploadedCvId: state.uploadedCvId,
      selectedExistingCvId: state.selectedExistingCvId,
      uploadProgress: state.uploadProgress,
      consent: state.consent,
      fullNameError: fullName ? null : state.fullNameError,
      phoneError: phone ? null : state.phoneError,
      emailError: email ? null : state.emailError,
      introError: intro ? null : state.introError,
      consentError: state.consentError,
    );
  }

  Future<bool> submit({
    required ApplicationFormData form,
    required String fullName,
    required String phone,
    required String contactEmail,
    required String intro,
  }) async {
    if (state.isBusy) return false;

    final trimmedName = fullName.trim();
    final trimmedPhone = phone.trim();
    final trimmedEmail = contactEmail.trim();
    final trimmedIntro = intro.trim();

    final fullNameError = AuthValidators.fullName(trimmedName);
    final phoneError = _validatePhone(trimmedPhone);
    final emailError = AuthValidators.email(trimmedEmail);
    final introError = trimmedIntro.length > form.maxIntroLength
        ? 'Thư giới thiệu tối đa ${form.maxIntroLength} ký tự.'
        : null;
    final consentError = state.consent
        ? null
        : 'Vui lòng đồng ý với thỏa thuận sử dụng dữ liệu cá nhân.';

    if (fullNameError != null ||
        phoneError != null ||
        emailError != null ||
        introError != null ||
        consentError != null) {
      state = state.copyWith(
        status: ApplyJobStatus.failure,
        fullNameError: fullNameError,
        phoneError: phoneError,
        emailError: emailError,
        introError: introError,
        consentError: consentError,
        errorMessage:
            consentError ?? 'Vui lòng kiểm tra lại thông tin đã nhập.',
      );
      return false;
    }

    try {
      var cvId = state.cvSourceMode == CvSourceMode.existingCv
          ? state.selectedExistingCvId
          : state.uploadedCvId;

      if (state.cvSourceMode == CvSourceMode.uploadFromDevice &&
          cvId == null &&
          state.pickedFileBytes != null &&
          state.pickedFileContentType != null &&
          state.pickedFileName != null) {
        state = state.copyWith(
          status: ApplyJobStatus.uploadingCv,
          uploadProgress: 0,
          clearFieldErrors: true,
          clearError: true,
        );
        final cvName = _defaultCvName(state.pickedFileName!);
        final uploaded = await ref
            .read(cvRepositoryProvider)
            .upload(
              name: cvName,
              contentType: state.pickedFileContentType!,
              bytes: state.pickedFileBytes!,
              onProgress: (progress) {
                if (!ref.mounted) return;
                state = state.copyWith(uploadProgress: progress.clamp(0, 1));
              },
            );
        if (!ref.mounted) return false;
        cvId = uploaded.id;
        state = state.copyWith(uploadedCvId: cvId, uploadProgress: 1);
        ref.invalidate(cvControllerProvider);
      }

      state = state.copyWith(
        status: ApplyJobStatus.submitting,
        clearFieldErrors: true,
        clearError: true,
      );

      final applicationId = await ref
          .read(applicationRepositoryProvider)
          .submit(
            SubmitApplicationInput(
              fullName: trimmedName,
              phone: trimmedPhone,
              contactEmail: trimmedEmail,
              skills: form.prefill.skills,
              experiences: form.prefill.experiences,
              educations: form.prefill.educations,
              availability: form.prefill.availability,
              intro: trimmedIntro.isEmpty ? null : trimmedIntro,
              cvId: cvId,
              consent: state.consent,
              jobId: form.job.id.isNotEmpty ? form.job.id : jobId,
              jobRevisionId: form.jobRevisionId,
              submissionKey: state.submissionKey,
              previousApplicationId: form.previousApplicationId,
            ),
          );
      if (!ref.mounted) return false;

      ref.invalidate(jobDetailProvider(jobId));
      ref.invalidate(applicationFormProvider(jobId));
      ref.invalidate(myApplicationsControllerProvider);
      state = state.copyWith(
        status: ApplyJobStatus.success,
        submittedApplicationId: applicationId,
        clearError: true,
      );
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: ApplyJobStatus.failure,
        errorMessage: error.message,
      );
      return false;
    }
  }

  static String? _validatePhone(String value) {
    if (value.isEmpty) return 'Vui lòng nhập số điện thoại.';
    final digitsOnly = value.replaceAll(RegExp(r'[\s\-\.\(\)]'), '');
    if (!RegExp(r'^\+?\d{8,15}$').hasMatch(digitsOnly)) {
      return 'Số điện thoại không đúng định dạng.';
    }
    return null;
  }

  static String _defaultCvName(String fileName) {
    final cleaned = fileName.replaceFirst(RegExp(r'\.[^.]+$'), '').trim();
    if (cleaned.isEmpty) return 'CV ứng tuyển';
    return cleaned.length > 100 ? cleaned.substring(0, 100) : cleaned;
  }

  static String _newSubmissionKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));

    // RFC 4122 UUID v4. Backend validates submissionKey as a UUID.
    bytes[6] = (bytes[6] & 0x0F) | 0x40;
    bytes[8] = (bytes[8] & 0x3F) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-'
        '${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }
}
