enum ChangePasswordStatus { idle, submitting, success, failure }

class ChangePasswordState {
  const ChangePasswordState({
    this.currentPassword = '',
    this.newPassword = '',
    this.confirmPassword = '',
    this.obscureCurrent = true,
    this.obscureNew = true,
    this.obscureConfirmation = true,
    this.status = ChangePasswordStatus.idle,
    this.errorMessage,
  });

  final String currentPassword;
  final String newPassword;
  final String confirmPassword;
  final bool obscureCurrent;
  final bool obscureNew;
  final bool obscureConfirmation;
  final ChangePasswordStatus status;
  final String? errorMessage;

  bool get isSubmitting => status == ChangePasswordStatus.submitting;

  ChangePasswordState copyWith({
    String? currentPassword,
    String? newPassword,
    String? confirmPassword,
    bool? obscureCurrent,
    bool? obscureNew,
    bool? obscureConfirmation,
    ChangePasswordStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) => ChangePasswordState(
    currentPassword: currentPassword ?? this.currentPassword,
    newPassword: newPassword ?? this.newPassword,
    confirmPassword: confirmPassword ?? this.confirmPassword,
    obscureCurrent: obscureCurrent ?? this.obscureCurrent,
    obscureNew: obscureNew ?? this.obscureNew,
    obscureConfirmation: obscureConfirmation ?? this.obscureConfirmation,
    status: status ?? this.status,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
