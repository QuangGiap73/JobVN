import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';

class ResetPasswordPage extends ConsumerWidget {
  const ResetPasswordPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(forgotPasswordControllerProvider);
    final controller = ref.read(forgotPasswordControllerProvider.notifier);
    return AuthScaffold(
      contentTopPadding: 36,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthFlowHeader(
            title: 'Đặt lại mật khẩu',
            onBack: () => context.pop(),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tạo mật khẩu mới để tiếp tục sử dụng tài khoản của bạn.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              height: 1.2,
              color: Color(0xFF555555),
            ),
          ),
          const SizedBox(height: 20),
          FormError(state.errorMessage),
          const FieldLabel('Mật khẩu mới', required: true),
          TextFormField(
            style: authInputTextStyle,
            obscureText: state.obscurePassword,
            onChanged: controller.newPasswordChanged,
            decoration: InputDecoration(
              hintText: 'Nhập mật khẩu mới',
              suffixIcon: IconButton(
                onPressed: controller.togglePassword,
                icon: Icon(
                  state.obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 16.67,
                  color: const Color(0x991A1A1A),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const FieldLabel('Xác nhận mật khẩu mới', required: true),
          TextFormField(
            style: authInputTextStyle,
            obscureText: state.obscureConfirmation,
            onChanged: controller.confirmationChanged,
            decoration: InputDecoration(
              hintText: 'Nhập lại mật khẩu mới',
              suffixIcon: IconButton(
                onPressed: controller.toggleConfirmation,
                icon: Icon(
                  state.obscureConfirmation
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 16.67,
                  color: const Color(0x991A1A1A),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'Đặt lại mật khẩu',
            loading: state.isLoading,
            onPressed: () => _submit(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    final success = await ref
        .read(forgotPasswordControllerProvider.notifier)
        .resetPassword();
    if (!success || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đặt lại mật khẩu thành công.')),
    );
    context.go('/login');
  }
}
