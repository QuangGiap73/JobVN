import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../auth_validators.dart';
import '../state/setup_password_state.dart';
import 'auth_providers.dart';

final setupPasswordControllerProvider =
    NotifierProvider.autoDispose<SetupPasswordController, SetupPasswordState>(
      SetupPasswordController.new,
    );

class SetupPasswordController extends Notifier<SetupPasswordState> {
  @override
  SetupPasswordState build() => const SetupPasswordState();

  void codeChanged(String value) =>
      state = state.copyWith(code: value, clearError: true);
  void newPasswordChanged(String value) =>
      state = state.copyWith(newPassword: value, clearError: true);
  void confirmationChanged(String value) =>
      state = state.copyWith(confirmPassword: value, clearError: true);
  void togglePassword() =>
      state = state.copyWith(obscurePassword: !state.obscurePassword);
  void toggleConfirmation() =>
      state = state.copyWith(obscureConfirmation: !state.obscureConfirmation);

  Future<bool> requestOtp() async {
    if (state.isSendingOtp) return false;
    state = state.copyWith(
      status: SetupPasswordStatus.sendingOtp,
      clearError: true,
    );
    try {
      await ref.read(authRepositoryProvider).requestPasswordSetup();
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: SetupPasswordStatus.otpSent,
        clearError: true,
      );
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      return _fail(error.message);
    }
  }

  Future<bool> submit() async {
    final error = !RegExp(r'^\d{6}$').hasMatch(state.code.trim())
        ? 'Vui lòng nhập mã OTP gồm 6 chữ số.'
        : AuthValidators.password(state.newPassword) ??
              (state.newPassword != state.confirmPassword
                  ? 'Mật khẩu xác nhận chưa khớp.'
                  : null);
    if (error != null) return _fail(error);

    state = state.copyWith(
      status: SetupPasswordStatus.submitting,
      clearError: true,
    );
    try {
      await ref
          .read(authRepositoryProvider)
          .setupPassword(
            code: state.code.trim(),
            newPassword: state.newPassword,
            confirmPassword: state.confirmPassword,
          );
      if (!ref.mounted) return false;
      await ref.read(sessionControllerProvider.notifier).restore();
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: SetupPasswordStatus.success,
        clearError: true,
      );
      return true;
    } on AppException catch (error) {
      if (!ref.mounted) return false;
      return _fail(error.message);
    }
  }

  bool _fail(String message) {
    state = state.copyWith(
      status: SetupPasswordStatus.failure,
      errorMessage: message,
    );
    return false;
  }
}
