import 'auth_models.dart';

abstract interface class AuthRepository {
  Future<AuthResult> login({required String email, required String password});
  Future<AuthResult> register(RegistrationInput input);
  Future<AuthResult> loginWithGoogle(String idToken);
  Future<AuthResult> registerWithGoogle(GoogleRegistrationInput input);
  Future<AuthResult> verifyEmail({
    required String email,
    required String code,
    String? verificationToken,
  });
  Future<void> resendVerification(String email);
  Future<void> requestPasswordReset(String email);
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
    required String confirmPassword,
  });
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  });
  Future<void> requestPasswordSetup();
  Future<void> setupPassword({
    required String code,
    required String newPassword,
    required String confirmPassword,
  });
  Future<Account?> restoreSession();
  Future<void> logout();
}
