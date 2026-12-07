import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_providers.dart';
import '../providers/setup_password_provider.dart';
import '../widgets/auth_widgets.dart';

class SetupPasswordPage extends ConsumerStatefulWidget {
  const SetupPasswordPage({super.key});

  @override
  ConsumerState<SetupPasswordPage> createState() => _SetupPasswordPageState();
}

class _SetupPasswordPageState extends ConsumerState<SetupPasswordPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(setupPasswordControllerProvider.notifier).requestOtp();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(setupPasswordControllerProvider);
    final notifier = ref.read(setupPasswordControllerProvider.notifier);
    final email = ref.watch(sessionControllerProvider).account?.email ?? '';

    return AuthScaffold(
      contentTopPadding: 36,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthFlowHeader(
            title: 'Thiết lập mật khẩu',
            onBack: () => context.pop(),
          ),
          const SizedBox(height: 6),
          Text(
            email.isEmpty
                ? 'Nhập mã OTP được gửi tới email của bạn và tạo mật khẩu.'
                : 'Mã OTP đã được gửi tới $email. Nhập mã để tạo mật khẩu đăng nhập.',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              height: 1.25,
              color: Color(0xFF555555),
            ),
          ),
          const SizedBox(height: 20),
          FormError(state.errorMessage),
          const FieldLabel('Mã OTP', required: true),
          OtpCodeField(value: state.code, onChanged: notifier.codeChanged),
          const SizedBox(height: 12),
          const FieldLabel('Mật khẩu mới', required: true),
          TextFormField(
            key: const Key('setup_password_new'),
            style: authInputTextStyle,
            obscureText: state.obscurePassword,
            onChanged: notifier.newPasswordChanged,
            decoration: InputDecoration(
              hintText: 'Nhập mật khẩu mới',
              suffixIcon: IconButton(
                onPressed: notifier.togglePassword,
                icon: Icon(
                  state.obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const FieldLabel('Xác nhận mật khẩu', required: true),
          TextFormField(
            key: const Key('setup_password_confirmation'),
            style: authInputTextStyle,
            obscureText: state.obscureConfirmation,
            onChanged: notifier.confirmationChanged,
            decoration: InputDecoration(
              hintText: 'Nhập lại mật khẩu mới',
              suffixIcon: IconButton(
                onPressed: notifier.toggleConfirmation,
                icon: Icon(
                  state.obscureConfirmation
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Thiết lập mật khẩu',
            loading: state.isSubmitting,
            onPressed: () => _submit(context),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: state.isSendingOtp ? null : notifier.requestOtp,
            child: Text(
              state.isSendingOtp ? 'Đang gửi mã...' : 'Gửi lại mã OTP',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(BuildContext context) async {
    final success = await ref
        .read(setupPasswordControllerProvider.notifier)
        .submit();
    if (!success || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Thiết lập mật khẩu thành công.')),
    );
    context.pop();
  }
}
