import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/auth_models.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(loginControllerProvider);
    final googleState = ref.watch(googleAuthControllerProvider);
    final controller = ref.read(loginControllerProvider.notifier);
    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthHeader(
            'Chào mừng quay trở lại!',
            'Đăng nhập để tiếp tục hành trình của bạn',
          ),
          const SizedBox(height: 20),
          FormError(googleState.errorMessage ?? state.errorMessage),
          const FieldLabel('Email', required: true),
          TextFormField(
            style: authInputTextStyle,
            key: const Key('login_email'),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            onChanged: controller.emailChanged,
            decoration: const InputDecoration(hintText: 'abc@gmail.com'),
          ),
          const SizedBox(height: 16),
          const FieldLabel('Mật khẩu', required: true),
          TextFormField(
            style: authInputTextStyle,
            key: const Key('login_password'),
            obscureText: state.obscurePassword,
            onChanged: controller.passwordChanged,
            onFieldSubmitted: (_) => _submit(context, ref),
            decoration: InputDecoration(
              hintText: 'Nhập mật khẩu',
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
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 10),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                alignment: Alignment.centerLeft,
              ),
              onPressed: () => context.push('/forgot-password'),
              child: const Text('Quên mật khẩu?'),
            ),
          ),
          PrimaryButton(
            label: 'Tiếp tục',
            loading: state.isLoading,
            onPressed: () => _submit(context, ref),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: AuthDivider(),
          ),
          GoogleButton(
            loading: googleState.isLoading,
            onPressed: () => _submitGoogle(context, ref),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.start,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Bạn chưa phải là thành viên ABC? ',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1,
                  letterSpacing: 0,
                  color: Color(0x991A1A1A),
                ),
              ),
              GestureDetector(
                onTap: () {
                  ref
                      .read(registerControllerProvider.notifier)
                      .startEmailRegistration(AccountRole.jobSeeker);
                  context.push('/register');
                },
                child: const SkipInkLinkText('Đăng ký'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    final result = await ref.read(loginControllerProvider.notifier).submit();
    if (!context.mounted || result == null) return;
    if (result.status == AuthStatus.authenticated) {
      context.go(
        result.user?.role == AccountRole.jobSeeker
            ? '/onboarding/career-stage'
            : '/home',
      );
    }
    if (result.status == AuthStatus.emailVerificationRequired) {
      ref
          .read(verificationControllerProvider.notifier)
          .configure(
            email: ref.read(loginControllerProvider).email.trim(),
            token: result.verificationToken,
            otpSent: result.otpSent,
          );
      context.push('/verify-email');
    }
  }

  Future<void> _submitGoogle(BuildContext context, WidgetRef ref) async {
    final attempt = await ref
        .read(googleAuthControllerProvider.notifier)
        .submit();
    if (!context.mounted || attempt == null) return;
    final result = attempt.result;
    if (result.status == AuthStatus.authenticated) {
      context.go(
        result.user?.role == AccountRole.jobSeeker
            ? '/onboarding/career-stage'
            : '/home',
      );
      return;
    }
    if (result.status == AuthStatus.googleSignupRequired &&
        result.googleProfile != null) {
      ref
          .read(registerControllerProvider.notifier)
          .configureGoogleSignup(
            idToken: attempt.idToken,
            profile: result.googleProfile!,
          );
      context.push('/register');
    }
  }
}
