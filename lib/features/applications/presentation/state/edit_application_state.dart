enum EditApplicationStatus { idle, saving, success, failure }

class EditApplicationState {
  const EditApplicationState({
    this.status = EditApplicationStatus.idle,
    this.consent = true,
    this.fullNameError,
    this.phoneError,
    this.emailError,
    this.introError,
    this.consentError,
    this.errorMessage,
  });

  final EditApplicationStatus status;
  final bool consent;
  final String? fullNameError;
  final String? phoneError;
  final String? emailError;
  final String? introError;
  final String? consentError;
  final String? errorMessage;

  bool get isSaving => status == EditApplicationStatus.saving;

  EditApplicationState copyWith({
    EditApplicationStatus? status,
    bool? consent,
    String? fullNameError,
    String? phoneError,
    String? emailError,
    String? introError,
    String? consentError,
    String? errorMessage,
    bool clearFieldErrors = false,
    bool clearConsentError = false,
    bool clearError = false,
  }) => EditApplicationState(
    status: status ?? this.status,
    consent: consent ?? this.consent,
    fullNameError: clearFieldErrors
        ? null
        : fullNameError ?? this.fullNameError,
    phoneError: clearFieldErrors ? null : phoneError ?? this.phoneError,
    emailError: clearFieldErrors ? null : emailError ?? this.emailError,
    introError: clearFieldErrors ? null : introError ?? this.introError,
    consentError: clearFieldErrors || clearConsentError
        ? null
        : consentError ?? this.consentError,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
