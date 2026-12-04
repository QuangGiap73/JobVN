import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/auth_models.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';

class RegisterPage extends ConsumerWidget {
  const RegisterPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registerControllerProvider);
    final googleState = ref.watch(googleAuthControllerProvider);
    final controller = ref.read(registerControllerProvider.notifier);
    if (state.role == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/select-role');
      });
    }
    return AuthScaffold(
      contentTopPadding: 36,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthHeader(
            'Đăng ký',
            'Tạo tài khoản để bắt đầu sử dụng ứng dụng',
          ),
          const SizedBox(height: 20),
          FormError(googleState.errorMessage ?? state.errorMessage),
          const FieldLabel('Họ và tên', required: true),
          TextFormField(
            style: authInputTextStyle,
            key: ValueKey('register_name_${state.googleIdToken ?? 'email'}'),
            initialValue: state.fullName,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onChanged: controller.fullNameChanged,
            decoration: const InputDecoration(hintText: 'Nhập họ và tên'),
          ),
          const SizedBox(height: 14),
          const FieldLabel('Ngày sinh', required: true),
          InkWell(
            onTap: () => _pickDate(context, controller),
            child: InputDecorator(
              decoration: const InputDecoration(),
              child: Text(
                state.dateOfBirth == null
                    ? 'DD/MM/YYYY'
                    : _displayDate(state.dateOfBirth!),
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 17 / 14,
                  letterSpacing: 0,
                  color: state.dateOfBirth == null
                      ? const Color(0x801A1A1A)
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const FieldLabel('Email', required: true),
          TextFormField(
            style: authInputTextStyle,
            key: ValueKey('register_email_${state.googleIdToken ?? 'email'}'),
            initialValue: state.email,
            readOnly: state.isGoogleSignup,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            onChanged: controller.emailChanged,
            decoration: const InputDecoration(hintText: 'abc@gmail.com'),
          ),
          if (!state.isGoogleSignup) ...[
            const SizedBox(height: 14),
            const FieldLabel('Mật khẩu', required: true),
            const Text(
              'Tối thiểu 8 ký tự, tối đa 64 ký tự; có ít nhất 1 chữ hoa, 1 chữ thường, 1 chữ số và 1 ký tự đặc biệt.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w400,
                height: 1.25,
                color: Color(0xFF676771),
              ),
            ),
            const SizedBox(height: 7),
            TextFormField(
              style: authInputTextStyle,
              key: const Key('register_password'),
              obscureText: state.obscurePassword,
              onChanged: controller.passwordChanged,
              decoration: InputDecoration(
                hintText: 'Tạo mật khẩu',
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
            const SizedBox(height: 10),
            TextFormField(
              style: authInputTextStyle,
              key: const Key('register_confirmation'),
              obscureText: state.obscureConfirmation,
              onChanged: controller.confirmationChanged,
              decoration: InputDecoration(
                hintText: 'Nhập lại mật khẩu',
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
          ],
          const SizedBox(height: 12),
          _TermsAgreement(
            checked: state.acceptTerms,
            enabled: !state.isLoading,
            onChanged: controller.termsChanged,
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: state.isGoogleSignup
                ? 'Hoàn tất đăng ký'
                : 'Tham gia miễn phí',
            loading: state.isLoading,
            onPressed: () => _submit(context, ref),
          ),
          if (!state.isGoogleSignup) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: AuthDivider(),
            ),
            GoogleButton(
              loading: googleState.isLoading,
              onPressed: () => _submitGoogle(context, ref),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.start,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Đã có tài khoản? ',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 1,
                  color: Color(0x991A1A1A),
                ),
              ),
              GestureDetector(
                onTap: () => context.go('/login'),
                child: const SkipInkLinkText('Đăng nhập'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate(
    BuildContext context,
    RegisterController controller,
  ) async {
    final now = DateTime.now();
    final value = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year - 18, now.month, now.day),
      helpText: 'Chọn ngày sinh',
    );
    if (value != null) controller.dateChanged(value);
  }

  String _displayDate(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    final result = await ref.read(registerControllerProvider.notifier).submit();
    if (!context.mounted || result == null) return;
    if (result.status == AuthStatus.emailVerificationRequired) {
      ref
          .read(verificationControllerProvider.notifier)
          .configure(
            email: ref.read(registerControllerProvider).email.trim(),
            token: result.verificationToken,
            otpSent: result.otpSent,
          );
      context.push('/verify-email');
    } else if (result.status == AuthStatus.authenticated) {
      context.go('/home');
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
    }
  }
}

class _TermsAgreement extends StatelessWidget {
  const _TermsAgreement({
    required this.checked,
    required this.enabled,
    required this.onChanged,
  });

  final bool checked;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: checked,
    enabled: enabled,
    label: 'Đồng ý Điều khoản sử dụng và Chính sách về quyền riêng tư',
    child: InkWell(
      onTap: enabled ? () => onChanged(!checked) : null,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 18,
              height: 38,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: checked
                        ? const Color(0xFF6155F5)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(
                      color: checked
                          ? const Color(0xFF6155F5)
                          : const Color(0x991A1A1A),
                      width: 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: checked
                      ? const Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: SizedBox(
                height: 38,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      text: 'Tôi chấp nhận ',
                      children: [
                        TextSpan(
                          text: 'Điều khoản sử dụng',
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                            decorationColor: Color(0x991A1A1A),
                            decorationStyle: TextDecorationStyle.solid,
                            decorationThickness: 1,
                          ),
                        ),
                        TextSpan(text: ' và '),
                        TextSpan(
                          text: 'Chính sách',
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                            decorationColor: Color(0x991A1A1A),
                            decorationStyle: TextDecorationStyle.solid,
                            decorationThickness: 1,
                          ),
                        ),
                        TextSpan(text: '\n'),
                        TextSpan(
                          text: 'về quyền riêng tư.',
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                            decorationColor: Color(0x991A1A1A),
                            decorationStyle: TextDecorationStyle.solid,
                            decorationThickness: 1,
                          ),
                        ),
                      ],
                    ),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      height: 17 / 14,
                      letterSpacing: 0,
                      color: Color(0x991A1A1A),
                      decorationColor: Color(0x991A1A1A),
                      decorationThickness: .8,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
