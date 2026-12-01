import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';

class ForgotPasswordPage extends ConsumerWidget {
  const ForgotPasswordPage({super.key});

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
            title: 'Quên mật khẩu?',
            onBack: () => context.go('/login'),
          ),
          const SizedBox(height: 6),
          const Text(
            'Nhập email của bạn để nhận hướng dẫn đặt lại mật khẩu',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w400,
              height: 1.2,
              color: Color(0xFF555555),
            ),
          ),
          const SizedBox(height: 18),
          FormError(state.errorMessage),
          const FieldLabel('Email', required: true),
          TextFormField(
            style: authInputTextStyle,
            key: const Key('forgot_password_email'),
            initialValue: state.email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            onChanged: controller.emailChanged,
            onFieldSubmitted: (_) => _submit(context, ref),
            decoration: const InputDecoration(hintText: 'abc@gmail.com'),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'Đặt lại mật khẩu',
            loading: state.isLoading,
            onPressed: () => _submit(context, ref),
          ),
          const SizedBox(height: 18),
          BackToLoginLink(onTap: () => context.go('/login')),
        ],
      ),
    );
  }

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    final success = await ref
        .read(forgotPasswordControllerProvider.notifier)
        .requestOtp();
    if (success && context.mounted) context.push('/forgot-password/verify');
  }
}
