enum SetupPasswordStatus {
  idle,
  sendingOtp,
  otpSent,
  submitting,
  success,
  failure,
}

class SetupPasswordState {
  const SetupPasswordState({
    this.code = '',
    this.newPassword = '',
    this.confirmPassword = '',
    this.obscurePassword = true,
    this.obscureConfirmation = true,
    this.status = SetupPasswordStatus.idle,
    this.errorMessage,
  });

  final String code;
  final String newPassword;
  final String confirmPassword;
  final bool obscurePassword;
  final bool obscureConfirmation;
  final SetupPasswordStatus status;
  final String? errorMessage;

  bool get isSendingOtp => status == SetupPasswordStatus.sendingOtp;
  bool get isSubmitting => status == SetupPasswordStatus.submitting;

  SetupPasswordState copyWith({
    String? code,
    String? newPassword,
    String? confirmPassword,
    bool? obscurePassword,
    bool? obscureConfirmation,
    SetupPasswordStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) => SetupPasswordState(
    code: code ?? this.code,
    newPassword: newPassword ?? this.newPassword,
    confirmPassword: confirmPassword ?? this.confirmPassword,
    obscurePassword: obscurePassword ?? this.obscurePassword,
    obscureConfirmation: obscureConfirmation ?? this.obscureConfirmation,
    status: status ?? this.status,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
