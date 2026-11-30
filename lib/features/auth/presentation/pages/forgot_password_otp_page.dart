import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';

class ForgotPasswordOtpPage extends ConsumerWidget {
  const ForgotPasswordOtpPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(forgotPasswordControllerProvider);
    final controller = ref.read(forgotPasswordControllerProvider.notifier);
    final minutes = state.secondsUntilResend ~/ 60;
    final seconds = state.secondsUntilResend % 60;
    final time = '$minutes:${seconds.toString().padLeft(2, '0')}';
    return AuthScaffold(
      contentTopPadding: 36,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthFlowHeader(title: 'Xác minh email', onBack: () => context.pop()),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              text:
                  'Chúng tôi đã gửi cho bạn mã xác minh tới địa chỉ email của bạn ',
              children: [
                TextSpan(
                  text: state.email,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const TextSpan(text: '. Vui lòng kiểm tra hộp thư.'),
              ],
            ),
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w400,
              height: 1.25,
              color: Color(0xFF555555),
            ),
          ),
          const SizedBox(height: 22),
          FormError(state.errorMessage),
          OtpCodeField(value: state.code, onChanged: controller.codeChanged),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'Xác minh',
            loading: state.isLoading,
            onPressed: () {
              if (controller.validateCode()) {
                context.push('/forgot-password/reset');
              }
            },
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Text(
                'Chưa nhận được mã? ',
                style: TextStyle(fontFamily: 'Inter', fontSize: 14),
              ),
              GestureDetector(
                onTap: state.canResend ? controller.resend : null,
                child: Text(
                  'Gửi lại',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: state.canResend
                        ? const Color(0xFF6155F5)
                        : const Color(0xFF929292),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                time,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  color: Color(0xFF6155F5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          BackToLoginLink(onTap: () => context.go('/login')),
        ],
      ),
    );
  }
}
