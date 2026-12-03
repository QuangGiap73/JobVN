import 'dart:typed_data';

enum ApplyJobStatus { idle, uploadingCv, submitting, success, failure }

enum CvSourceMode { uploadFromDevice, existingCv }

class ApplyJobState {
  const ApplyJobState({
    required this.submissionKey,
    this.status = ApplyJobStatus.idle,
    this.cvSourceMode = CvSourceMode.uploadFromDevice,
    this.pickedFileName,
    this.pickedFileContentType,
    this.pickedFileSizeBytes,
    this.pickedFileBytes,
    this.uploadedCvId,
    this.selectedExistingCvId,
    this.uploadProgress = 0,
    this.consent = false,
    this.fullNameError,
    this.phoneError,
    this.emailError,
    this.introError,
    this.consentError,
    this.errorMessage,
    this.submittedApplicationId,
  });

  final String submissionKey;
  final ApplyJobStatus status;
  final CvSourceMode cvSourceMode;
  final String? pickedFileName;
  final String? pickedFileContentType;
  final int? pickedFileSizeBytes;
  final Uint8List? pickedFileBytes;
  final String? uploadedCvId;
  final String? selectedExistingCvId;
  final double uploadProgress;
  final bool consent;
  final String? fullNameError;
  final String? phoneError;
  final String? emailError;
  final String? introError;
  final String? consentError;
  final String? errorMessage;
  final String? submittedApplicationId;

  bool get isBusy =>
      status == ApplyJobStatus.uploadingCv ||
      status == ApplyJobStatus.submitting;

  ApplyJobState copyWith({
    String? submissionKey,
    ApplyJobStatus? status,
    CvSourceMode? cvSourceMode,
    String? pickedFileName,
    String? pickedFileContentType,
    int? pickedFileSizeBytes,
    Uint8List? pickedFileBytes,
    String? uploadedCvId,
    String? selectedExistingCvId,
    double? uploadProgress,
    bool? consent,
    String? fullNameError,
    String? phoneError,
    String? emailError,
    String? introError,
    String? consentError,
    String? errorMessage,
    String? submittedApplicationId,
    bool clearPickedFile = false,
    bool clearUploadedCvId = false,
    bool clearSelectedExistingCvId = false,
    bool clearFieldErrors = false,
    bool clearConsentError = false,
    bool clearError = false,
  }) => ApplyJobState(
    submissionKey: submissionKey ?? this.submissionKey,
    status: status ?? this.status,
    cvSourceMode: cvSourceMode ?? this.cvSourceMode,
    pickedFileName: clearPickedFile
        ? null
        : pickedFileName ?? this.pickedFileName,
    pickedFileContentType: clearPickedFile
        ? null
        : pickedFileContentType ?? this.pickedFileContentType,
    pickedFileSizeBytes: clearPickedFile
        ? null
        : pickedFileSizeBytes ?? this.pickedFileSizeBytes,
    pickedFileBytes: clearPickedFile
        ? null
        : pickedFileBytes ?? this.pickedFileBytes,
    uploadedCvId: clearUploadedCvId ? null : uploadedCvId ?? this.uploadedCvId,
    selectedExistingCvId: clearSelectedExistingCvId
        ? null
        : selectedExistingCvId ?? this.selectedExistingCvId,
    uploadProgress: uploadProgress ?? this.uploadProgress,
    consent: consent ?? this.consent,
    fullNameError: clearFieldErrors
        ? null
        : fullNameError ?? this.fullNameError,
    phoneError: clearFieldErrors ? null : phoneError ?? this.phoneError,
    emailError: clearFieldErrors ? null : emailError ?? this.emailError,
    introError: clearFieldErrors ? null : introError ?? this.introError,
    consentError: (clearFieldErrors || clearConsentError)
        ? null
        : consentError ?? this.consentError,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    submittedApplicationId:
        submittedApplicationId ?? this.submittedApplicationId,
  );
}
