enum AccountRole {
  jobSeeker('JOB_SEEKER'),
  employer('EMPLOYER'),
  admin('ADMIN');

  const AccountRole(this.apiValue);
  final String apiValue;
  static AccountRole fromApi(String value) => AccountRole.values.firstWhere(
    (role) => role.apiValue == value,
    orElse: () => AccountRole.jobSeeker,
  );
}

enum AuthStatus {
  authenticated,
  emailVerificationRequired,
  loginRequired,
  googleSignupRequired;

  static AuthStatus fromApi(String value) => switch (value) {
    'AUTHENTICATED' => AuthStatus.authenticated,
    'EMAIL_VERIFICATION_REQUIRED' => AuthStatus.emailVerificationRequired,
    'GOOGLE_SIGNUP_REQUIRED' => AuthStatus.googleSignupRequired,
    _ => AuthStatus.loginRequired,
  };
}

class Account {
  const Account({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.emailVerified,
    required this.hasPassword,
    required this.googleLinked,
  });
  final String id;
  final String email;
  final String fullName;
  final AccountRole role;
  final bool emailVerified;
  final bool hasPassword;
  final bool googleLinked;
}

class AuthResult {
  const AuthResult({
    required this.status,
    this.user,
    this.accessToken,
    this.refreshToken,
    this.verificationToken,
    this.otpSent = false,
  });
  final AuthStatus status;
  final Account? user;
  final String? accessToken;
  final String? refreshToken;
  final String? verificationToken;
  final bool otpSent;
}

class RegistrationInput {
  const RegistrationInput({
    required this.role,
    required this.fullName,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.dateOfBirth,
    required this.acceptTerms,
  });
  final AccountRole role;
  final String fullName;
  final String email;
  final String password;
  final String confirmPassword;
  final DateTime dateOfBirth;
  final bool acceptTerms;
}
