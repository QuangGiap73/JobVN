import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/auth_models.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';

class VerifyEmailPage extends ConsumerWidget {
  const VerifyEmailPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(verificationControllerProvider);
    final controller = ref.read(verificationControllerProvider.notifier);
    return AuthScaffold(
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthHeader(
            'Xác minh email',
            'Nhập mã OTP 6 số đã được gửi đến email của bạn.',
          ),
          const SizedBox(height: 10),
          FormError(state.errorMessage),
          Text(
            state.email,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 26),
          TextFormField(
            key: const Key('verification_code'),
            autofocus: true,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 26,
              letterSpacing: 12,
              fontWeight: FontWeight.w700,
            ),
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: controller.codeChanged,
            decoration: const InputDecoration(
              counterText: '',
              hintText: '------',
            ),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'Xác minh',
            loading: state.isLoading,
            onPressed: () => _verify(context, ref),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: state.canResend ? controller.resend : null,
            child: Text(
              state.canResend
                  ? 'Gửi lại mã'
                  : 'Gửi lại mã sau ${state.secondsUntilResend}s',
            ),
          ),
          if (!state.otpSent)
            const Text(
              'Mã chưa được gửi thành công. Hãy chọn “Gửi lại mã”.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFFB3261E)),
            ),
        ],
      ),
    );
  }

  Future<void> _verify(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(verificationControllerProvider.notifier)
        .verify();
    if (!context.mounted || result == null) return;
    if (result.status == AuthStatus.authenticated) {
      context.go(
        result.user?.role == AccountRole.jobSeeker
            ? '/onboarding/career-stage'
            : '/home',
      );
    }
    if (result.status == AuthStatus.loginRequired) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email đã được xác minh. Vui lòng đăng nhập.'),
        ),
      );
      context.go('/login');
    }
  }
}
