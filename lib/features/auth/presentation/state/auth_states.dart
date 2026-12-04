import '../../domain/auth_models.dart';

enum SubmissionStatus { idle, loading, success, failure }

enum SessionStatus { checking, unauthenticated, authenticated }

class SessionState {
  const SessionState({this.status = SessionStatus.checking, this.account});
  final SessionStatus status;
  final Account? account;
}

class LoginState {
  const LoginState({
    this.email = '',
    this.password = '',
    this.obscurePassword = true,
    this.status = SubmissionStatus.idle,
    this.errorMessage,
  });
  final String email;
  final String password;
  final bool obscurePassword;
  final SubmissionStatus status;
  final String? errorMessage;
  bool get isLoading => status == SubmissionStatus.loading;
  LoginState copyWith({
    String? email,
    String? password,
    bool? obscurePassword,
    SubmissionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) => LoginState(
    email: email ?? this.email,
    password: password ?? this.password,
    obscurePassword: obscurePassword ?? this.obscurePassword,
    status: status ?? this.status,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}

class GoogleAuthState {
  const GoogleAuthState({
    this.status = SubmissionStatus.idle,
    this.errorMessage,
  });

  final SubmissionStatus status;
  final String? errorMessage;
  bool get isLoading => status == SubmissionStatus.loading;

  GoogleAuthState copyWith({
    SubmissionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) => GoogleAuthState(
    status: status ?? this.status,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}

class RegisterState {
  const RegisterState({
    this.role,
    this.fullName = '',
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.dateOfBirth,
    this.acceptTerms = false,
    this.obscurePassword = true,
    this.obscureConfirmation = true,
    this.status = SubmissionStatus.idle,
    this.errorMessage,
    this.googleIdToken,
  });
  final AccountRole? role;
  final String fullName;
  final String email;
  final String password;
  final String confirmPassword;
  final DateTime? dateOfBirth;
  final bool acceptTerms;
  final bool obscurePassword;
  final bool obscureConfirmation;
  final SubmissionStatus status;
  final String? errorMessage;
  final String? googleIdToken;
  bool get isLoading => status == SubmissionStatus.loading;
  bool get isGoogleSignup => googleIdToken != null;
  RegisterState copyWith({
    AccountRole? role,
    String? fullName,
    String? email,
    String? password,
    String? confirmPassword,
    DateTime? dateOfBirth,
    bool? acceptTerms,
    bool? obscurePassword,
    bool? obscureConfirmation,
    SubmissionStatus? status,
    String? errorMessage,
    bool clearError = false,
    String? googleIdToken,
  }) => RegisterState(
    role: role ?? this.role,
    fullName: fullName ?? this.fullName,
    email: email ?? this.email,
    password: password ?? this.password,
    confirmPassword: confirmPassword ?? this.confirmPassword,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    acceptTerms: acceptTerms ?? this.acceptTerms,
    obscurePassword: obscurePassword ?? this.obscurePassword,
    obscureConfirmation: obscureConfirmation ?? this.obscureConfirmation,
    status: status ?? this.status,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    googleIdToken: googleIdToken ?? this.googleIdToken,
  );
}

class VerificationState {
  const VerificationState({
    this.email = '',
    this.code = '',
    this.verificationToken,
    this.otpSent = true,
    this.secondsUntilResend = 60,
    this.status = SubmissionStatus.idle,
    this.errorMessage,
  });
  final String email;
  final String code;
  final String? verificationToken;
  final bool otpSent;
  final int secondsUntilResend;
  final SubmissionStatus status;
  final String? errorMessage;
  bool get canResend =>
      secondsUntilResend == 0 && status != SubmissionStatus.loading;
  bool get isLoading => status == SubmissionStatus.loading;
  VerificationState copyWith({
    String? email,
    String? code,
    String? verificationToken,
    bool? otpSent,
    int? secondsUntilResend,
    SubmissionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) => VerificationState(
    email: email ?? this.email,
    code: code ?? this.code,
    verificationToken: verificationToken ?? this.verificationToken,
    otpSent: otpSent ?? this.otpSent,
    secondsUntilResend: secondsUntilResend ?? this.secondsUntilResend,
    status: status ?? this.status,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}

class ForgotPasswordState {
  const ForgotPasswordState({
    this.email = '',
    this.code = '',
    this.newPassword = '',
    this.confirmPassword = '',
    this.secondsUntilResend = 0,
    this.obscurePassword = true,
    this.obscureConfirmation = true,
    this.status = SubmissionStatus.idle,
    this.errorMessage,
  });

  final String email;
  final String code;
  final String newPassword;
  final String confirmPassword;
  final int secondsUntilResend;
  final bool obscurePassword;
  final bool obscureConfirmation;
  final SubmissionStatus status;
  final String? errorMessage;

  bool get isLoading => status == SubmissionStatus.loading;
  bool get canResend => secondsUntilResend == 0 && !isLoading;

  ForgotPasswordState copyWith({
    String? email,
    String? code,
    String? newPassword,
    String? confirmPassword,
    int? secondsUntilResend,
    bool? obscurePassword,
    bool? obscureConfirmation,
    SubmissionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) => ForgotPasswordState(
    email: email ?? this.email,
    code: code ?? this.code,
    newPassword: newPassword ?? this.newPassword,
    confirmPassword: confirmPassword ?? this.confirmPassword,
    secondsUntilResend: secondsUntilResend ?? this.secondsUntilResend,
    obscurePassword: obscurePassword ?? this.obscurePassword,
    obscureConfirmation: obscureConfirmation ?? this.obscureConfirmation,
    status: status ?? this.status,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );
}
