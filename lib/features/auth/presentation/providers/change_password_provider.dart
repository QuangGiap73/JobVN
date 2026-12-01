import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../auth_validators.dart';
import '../state/change_password_state.dart';
import 'auth_providers.dart';

final changePasswordControllerProvider =
    NotifierProvider.autoDispose<ChangePasswordController, ChangePasswordState>(
      ChangePasswordController.new,
    );

class ChangePasswordController extends Notifier<ChangePasswordState> {
  @override
  ChangePasswordState build() => const ChangePasswordState();

  void currentPasswordChanged(String value) =>
      state = state.copyWith(currentPassword: value, clearError: true);
  void newPasswordChanged(String value) =>
      state = state.copyWith(newPassword: value, clearError: true);
  void confirmationChanged(String value) =>
      state = state.copyWith(confirmPassword: value, clearError: true);

  void toggleCurrent() =>
      state = state.copyWith(obscureCurrent: !state.obscureCurrent);
  void toggleNew() => state = state.copyWith(obscureNew: !state.obscureNew);
  void toggleConfirmation() =>
      state = state.copyWith(obscureConfirmation: !state.obscureConfirmation);

  Future<bool> submit() async {
    final error = state.currentPassword.isEmpty
        ? 'Vui lòng nhập mật khẩu hiện tại.'
        : AuthValidators.password(state.newPassword) ??
              (state.newPassword == state.currentPassword
                  ? 'Mật khẩu mới phải khác mật khẩu hiện tại.'
                  : null) ??
              (state.newPassword != state.confirmPassword
                  ? 'Mật khẩu xác nhận chưa khớp.'
                  : null);
    if (error != null) return _fail(error);

    state = state.copyWith(
      status: ChangePasswordStatus.submitting,
      clearError: true,
    );
    try {
      await ref
          .read(authRepositoryProvider)
          .changePassword(
            currentPassword: state.currentPassword,
            newPassword: state.newPassword,
            confirmPassword: state.confirmPassword,
          );
      if (!ref.mounted) return false;
      state = state.copyWith(
        status: ChangePasswordStatus.success,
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
      status: ChangePasswordStatus.failure,
      errorMessage: message,
    );
    return false;
  }
}
