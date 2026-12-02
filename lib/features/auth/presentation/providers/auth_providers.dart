import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/token_storage.dart';
import '../../data/auth_remote_data_source.dart';
import '../../data/auth_repository_impl.dart';
import '../../domain/auth_models.dart';
import '../../domain/auth_repository.dart';
import '../auth_validators.dart';
import '../state/auth_states.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());
final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(tokenStorage: ref.watch(tokenStorageProvider)),
);
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    AuthRemoteDataSource(ref.watch(apiClientProvider)),
    ref.watch(tokenStorageProvider),
  ),
);

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);
final loginControllerProvider =
    NotifierProvider.autoDispose<LoginController, LoginState>(
      LoginController.new,
    );
final registerControllerProvider =
    NotifierProvider<RegisterController, RegisterState>(RegisterController.new);
final verificationControllerProvider =
    NotifierProvider<VerificationController, VerificationState>(
      VerificationController.new,
    );
final forgotPasswordControllerProvider =
    NotifierProvider<ForgotPasswordController, ForgotPasswordState>(
      ForgotPasswordController.new,
    );

class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() {
    Future.microtask(restore);
    return const SessionState();
  }

  Future<void> restore() async {
    final account = await ref.read(authRepositoryProvider).restoreSession();
    state = SessionState(
      status: account == null
          ? SessionStatus.unauthenticated
          : SessionStatus.authenticated,
      account: account,
    );
  }

  void authenticated(Account account) => state = SessionState(
    status: SessionStatus.authenticated,
    account: account,
  );
  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const SessionState(status: SessionStatus.unauthenticated);
  }
}

class LoginController extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();
  void emailChanged(String value) =>
      state = state.copyWith(email: value, clearError: true);
  void passwordChanged(String value) =>
      state = state.copyWith(password: value, clearError: true);
  void togglePassword() =>
      state = state.copyWith(obscurePassword: !state.obscurePassword);
  Future<AuthResult?> submit() async {
    final error =
        AuthValidators.email(state.email) ??
        (state.password.isEmpty ? 'Vui lòng nhập mật khẩu.' : null);
    if (error != null) {
      state = state.copyWith(
        status: SubmissionStatus.failure,
        errorMessage: error,
      );
      return null;
    }
    state = state.copyWith(status: SubmissionStatus.loading, clearError: true);
    try {
      final result = await ref
          .read(authRepositoryProvider)
          .login(email: state.email.trim(), password: state.password);
      state = state.copyWith(
        status: SubmissionStatus.success,
        clearError: true,
      );
      if (result.user != null && result.status == AuthStatus.authenticated) {
        ref
            .read(sessionControllerProvider.notifier)
            .authenticated(result.user!);
      }
      return result;
    } on AppException catch (error) {
      state = state.copyWith(
        status: SubmissionStatus.failure,
        errorMessage: error.message,
      );
      return null;
    }
  }
}

class RegisterController extends Notifier<RegisterState> {
  @override
  RegisterState build() => const RegisterState();
  void roleChanged(AccountRole value) =>
      state = state.copyWith(role: value, clearError: true);
  void fullNameChanged(String value) =>
      state = state.copyWith(fullName: value, clearError: true);
  void emailChanged(String value) =>
      state = state.copyWith(email: value, clearError: true);
  void passwordChanged(String value) =>
      state = state.copyWith(password: value, clearError: true);
  void confirmationChanged(String value) =>
      state = state.copyWith(confirmPassword: value, clearError: true);
  void dateChanged(DateTime value) =>
      state = state.copyWith(dateOfBirth: value, clearError: true);
  void termsChanged(bool value) =>
      state = state.copyWith(acceptTerms: value, clearError: true);
  void togglePassword() =>
      state = state.copyWith(obscurePassword: !state.obscurePassword);
  void toggleConfirmation() =>
      state = state.copyWith(obscureConfirmation: !state.obscureConfirmation);
  Future<AuthResult?> submit() async {
    final error = state.role == null
        ? 'Vui lòng chọn loại tài khoản.'
        : AuthValidators.fullName(state.fullName) ??
              AuthValidators.dateOfBirth(state.dateOfBirth) ??
              AuthValidators.email(state.email) ??
              AuthValidators.password(state.password) ??
              (state.password != state.confirmPassword
                  ? 'Mật khẩu nhập lại chưa khớp.'
                  : null) ??
              (!state.acceptTerms
                  ? 'Bạn cần đồng ý Điều khoản và Chính sách quyền riêng tư.'
                  : null);
    if (error != null) {
      state = state.copyWith(
        status: SubmissionStatus.failure,
        errorMessage: error,
      );
      return null;
    }
    state = state.copyWith(status: SubmissionStatus.loading, clearError: true);
    try {
      final result = await ref
          .read(authRepositoryProvider)
          .register(
            RegistrationInput(
              role: state.role!,
              fullName: state.fullName.trim(),
              email: state.email.trim(),
              password: state.password,
              confirmPassword: state.confirmPassword,
              dateOfBirth: state.dateOfBirth!,
              acceptTerms: state.acceptTerms,
            ),
          );
      state = state.copyWith(
        status: SubmissionStatus.success,
        clearError: true,
      );
      return result;
    } on AppException catch (error) {
      state = state.copyWith(
        status: SubmissionStatus.failure,
        errorMessage: error.message,
      );
      return null;
    }
  }
}

class VerificationController extends Notifier<VerificationState> {
  @override
  VerificationState build() => const VerificationState();
  void configure({
    required String email,
    String? token,
    required bool otpSent,
  }) {
    state = VerificationState(
      email: email,
      verificationToken: token,
      otpSent: otpSent,
      secondsUntilResend: otpSent ? 60 : 0,
    );
    if (otpSent) _countDown();
  }

  void codeChanged(String value) => state = state.copyWith(
    code: value
        .replaceAll(RegExp(r'\D'), '')
        .substring(0, value.replaceAll(RegExp(r'\D'), '').length.clamp(0, 6)),
    clearError: true,
  );
  Future<void> _countDown() async {
    while (state.secondsUntilResend > 0) {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!ref.mounted) return;
      state = state.copyWith(secondsUntilResend: state.secondsUntilResend - 1);
    }
  }

  Future<AuthResult?> verify() async {
    if (state.code.length != 6) {
      state = state.copyWith(
        status: SubmissionStatus.failure,
        errorMessage: 'Vui lòng nhập đủ mã OTP 6 số.',
      );
      return null;
    }
    state = state.copyWith(status: SubmissionStatus.loading, clearError: true);
    try {
      final result = await ref
          .read(authRepositoryProvider)
          .verifyEmail(
            email: state.email,
            code: state.code,
            verificationToken: state.verificationToken,
          );
      state = state.copyWith(
        status: SubmissionStatus.success,
        clearError: true,
      );
      if (result.user != null && result.status == AuthStatus.authenticated) {
        ref
            .read(sessionControllerProvider.notifier)
            .authenticated(result.user!);
      }
      return result;
    } on AppException catch (error) {
      state = state.copyWith(
        status: SubmissionStatus.failure,
        errorMessage: error.message,
      );
      return null;
    }
  }

  Future<void> resend() async {
    if (!state.canResend) return;
    state = state.copyWith(status: SubmissionStatus.loading, clearError: true);
    try {
      await ref.read(authRepositoryProvider).resendVerification(state.email);
      state = state.copyWith(
        status: SubmissionStatus.idle,
        otpSent: true,
        secondsUntilResend: 60,
      );
      _countDown();
    } on AppException catch (error) {
      state = state.copyWith(
        status: SubmissionStatus.failure,
        errorMessage: error.message,
      );
    }
  }
}

class ForgotPasswordController extends Notifier<ForgotPasswordState> {
  @override
  ForgotPasswordState build() => const ForgotPasswordState();

  void emailChanged(String value) =>
      state = state.copyWith(email: value, clearError: true);

  void codeChanged(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    state = state.copyWith(
      code: digits.substring(0, digits.length.clamp(0, 6)),
      clearError: true,
    );
  }

  void newPasswordChanged(String value) =>
      state = state.copyWith(newPassword: value, clearError: true);

  void confirmationChanged(String value) =>
      state = state.copyWith(confirmPassword: value, clearError: true);

  void togglePassword() =>
      state = state.copyWith(obscurePassword: !state.obscurePassword);

  void toggleConfirmation() =>
      state = state.copyWith(obscureConfirmation: !state.obscureConfirmation);

  Future<bool> requestOtp() async {
    final validation = AuthValidators.email(state.email);
    if (validation != null) {
      state = state.copyWith(
        status: SubmissionStatus.failure,
        errorMessage: validation,
      );
      return false;
    }
    state = state.copyWith(status: SubmissionStatus.loading, clearError: true);
    try {
      await ref
          .read(authRepositoryProvider)
          .requestPasswordReset(state.email.trim());
      state = state.copyWith(
        status: SubmissionStatus.success,
        secondsUntilResend: 180,
        clearError: true,
      );
      _countDown();
      return true;
    } on AppException catch (error) {
      state = state.copyWith(
        status: SubmissionStatus.failure,
        errorMessage: error.message,
      );
      return false;
    }
  }

  bool validateCode() {
    if (state.code.length == 6) return true;
    state = state.copyWith(
      status: SubmissionStatus.failure,
      errorMessage: 'Vui lòng nhập đủ mã OTP 6 số.',
    );
    return false;
  }

  Future<bool> resetPassword() async {
    final validation = AuthValidators.password(state.newPassword);
    final error =
        validation ??
        (state.newPassword != state.confirmPassword
            ? 'Mật khẩu nhập lại chưa khớp.'
            : null);
    if (error != null) {
      state = state.copyWith(
        status: SubmissionStatus.failure,
        errorMessage: error,
      );
      return false;
    }
    state = state.copyWith(status: SubmissionStatus.loading, clearError: true);
    try {
      await ref
          .read(authRepositoryProvider)
          .resetPassword(
            email: state.email.trim(),
            code: state.code,
            newPassword: state.newPassword,
            confirmPassword: state.confirmPassword,
          );
      state = state.copyWith(
        status: SubmissionStatus.success,
        clearError: true,
      );
      return true;
    } on AppException catch (error) {
      state = state.copyWith(
        status: SubmissionStatus.failure,
        errorMessage: error.message,
      );
      return false;
    }
  }

  Future<void> resend() async {
    if (!state.canResend) return;
    await requestOtp();
  }

  Future<void> _countDown() async {
    while (state.secondsUntilResend > 0) {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!ref.mounted) return;
      state = state.copyWith(secondsUntilResend: state.secondsUntilResend - 1);
    }
  }
}
